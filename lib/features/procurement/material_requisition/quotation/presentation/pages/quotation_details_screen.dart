import 'dart:convert';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k3h_erp_app/core/models/file_picker.model.dart';
import 'package:k3h_erp_app/core/route_authorization.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/presentation/cubit/material_requisition_cubit.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/quotation/data/model/quotation.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/quotation/presentation/cubit/quotation_cubit.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/quotation/presentation/cubit/quotation_state.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/quotation/presentation/pages/widgets/quotation_tile.dart';
import 'package:k3h_erp_app/routes/app_routes.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/dialog_helper.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/utils/input_validator.dart';
import 'package:k3h_erp_app/widgets/app_bar/custom_app_bar_with_back_button.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_button.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_icon_button.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';
import 'package:k3h_erp_app/widgets/custom_multi_file_picker.dart';
import 'package:k3h_erp_app/widgets/text_field/custom_text_field.dart';

class QuotationDetailScreen extends StatefulWidget {
  final int vendorId;
  final int materialRequisitionId;
  final String uniquekey;
  final int projectId;
  const QuotationDetailScreen({
    super.key,
    required this.vendorId,
    required this.materialRequisitionId,
    required this.uniquekey,
    required this.projectId,
  });
  @override
  State<QuotationDetailScreen> createState() => _QuotationDetailScreenState();
}

class _QuotationDetailScreenState extends State<QuotationDetailScreen> {
  late final QuotationCubit _cubit;
  late AuthorizationModel _routeAuthorizationModel;
  final _deliveryCtrl = TextEditingController();
  final _paymentCtrl = TextEditingController();
  final MultiFilePickerModel _quotationFile = MultiFilePickerModel(
    fileBytesList: [],
    fileNameList: [],
    deletedFileList: "",
  );
  final ValueNotifier<bool> _editMode = ValueNotifier(false);
  final ValueNotifier<int> _revision = ValueNotifier(0);
  final Set<String> _expanded = {};
  String? _snapshot;
  @override
  void initState() {
    super.initState();
    _cubit = context.read<QuotationCubit>();
    _routeAuthorizationModel =
        Authorization.routeAuthorizationMap[AppRoutes.getQuotation] ??
        AuthorizationModel();
  }

  @override
  void dispose() {
    if (_editMode.value) _restoreSnapshot();
    _editMode.dispose();
    _revision.dispose();
    _deliveryCtrl.dispose();
    _paymentCtrl.dispose();
    super.dispose();
  }

  bool get _isEditDisabled {
    final overview =
        context
            .read<MaterialRequisitionCubit>()
            .state
            .materialRequisitionOverview;
    final status =
        overview?.materialRequisitionStatus.trim().toUpperCase() ?? '';
    final approval = overview?.approvalStatus.trim().toUpperCase() ?? '';
    final isPendingMaterialRequisitionDetail =
        (overview?.materialRequisitionDetailData ?? []).any(
          (item) => item.approvalStatus.trim().toUpperCase() == 'PENDING',
        );
    return !_routeAuthorizationModel.isAction ||
        !isPendingMaterialRequisitionDetail ||
        status == 'CLOSED' ||
        status == 'COMPLETED' ||
        approval != 'APPROVED';
  }

  bool _isClearDisabled(MaterialRequisitionQuotationTermsModel terms) {
    final overview =
        context
            .read<MaterialRequisitionCubit>()
            .state
            .materialRequisitionOverview;
    final approval = overview?.approvalStatus.trim().toUpperCase() ?? '';
    final hasGrandTotal = terms.grandTotal > 0;

    return !_routeAuthorizationModel.isAction ||
        _isEditDisabled ||
        terms.materialRequisitionQuotationTermsId <= 0 ||
        !hasGrandTotal ||
        approval != 'APPROVED';
  }

  VendorQuotationModel? _vendorOf(QuotationState s) => s.vendorQuotationList
      .firstWhereOrNull((v) => v.vendorId == widget.vendorId);
  MaterialRequisitionQuotationTermsModel? _termsOf(QuotationState s) =>
      _vendorOf(s)?.materialRequisitionQuotationTermsData.firstOrNull;
  MaterialRequisitionQuotationTermsModel? _currentTerms() =>
      _termsOf(_cubit.state);
  Widget _live(
    Widget Function(MaterialRequisitionQuotationTermsModel terms) build,
  ) {
    return ListenableBuilder(
      listenable: _revision,
      builder: (context, _) {
        final t = _currentTerms();
        return t == null ? const SizedBox.shrink() : build(t);
      },
    );
  }

  void _onFieldChanged() {
    if (!mounted) return;
    final phase = SchedulerBinding.instance.schedulerPhase;
    final inFrame =
        phase == SchedulerPhase.persistentCallbacks ||
        phase == SchedulerPhase.transientCallbacks ||
        phase == SchedulerPhase.midFrameMicrotasks;
    if (inFrame) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _revision.value++;
      });
    } else {
      _revision.value++;
    }
  }

  void _setEditing(bool value) => _editMode.value = value;
  void _startEdit(MaterialRequisitionQuotationTermsModel terms) {
    _snapshot = jsonEncode(terms.toJson());
    _deliveryCtrl.text = terms.expectedDeliveryInDays.toString();
    _paymentCtrl.text = terms.expectedPaymentInDays.toString();
    _quotationFile.fileNameList =
        terms.quotationUrl.trim().isEmpty ? [] : terms.quotationUrl.split(',');
    _quotationFile.fileBytesList = [];
    _quotationFile.deletedFileList = "";
    _setEditing(true);
  }

  void _cancelEdit() {
    _restoreSnapshot();
    _snapshot = null;
    _setEditing(false);
  }

  void _restoreSnapshot() {
    final snap = _snapshot;
    if (snap == null) return;
    final vendor = _vendorOf(_cubit.state);
    if (vendor == null ||
        vendor.materialRequisitionQuotationTermsData.isEmpty) {
      return;
    }
    vendor.materialRequisitionQuotationTermsData[0] =
        MaterialRequisitionQuotationTermsModel.fromJson(jsonDecode(snap));
  }

  Future<void> _onSave() async {
    final terms = _currentTerms();
    if (terms == null) return;
    if (terms.grandTotal <= 0) {
      showErrorMessage(
        context,
        "Error",
        "Please add a price for atleast one quotation item.",
      );
      return;
    }
    final ok = await _cubit.addUpdateSelectedVendorQuotation(
      context: context,
      terms: terms,
      file: _quotationFile,
      materialRequisitionId: widget.materialRequisitionId,
      uniquekey: terms.uniquekey,
      projectId: widget.projectId,
      vendorId: _vendorOf(_cubit.state)?.vendorId ?? 0,
    );
    if (ok && mounted) {
      _snapshot = null;
      _setEditing(false);
    }
  }

  Future<void> _showPopupToClearQuoatation({
    required BuildContext context,
    required int materialRequisitionQuotationTermsId,
    required String uniquekey,
    required int vendorId,
    required int projectId,
    required int materialRequisitionId,
    required String materialRequisitionUniqukey,
  }) async {
    var result = await DialogHelper.deleteDialog(
      context,
      'You are about to clear a Quotation ?',
      'Clearing this Quotation will permanently remove all associated data.',
      deleteButtonTxt: 'Clear',
    );
    if (result && context.mounted) {
      await _cubit.clearQuotation(
        context: context,
        materialRequisitionQuotationTermsId:
            materialRequisitionQuotationTermsId,
        uniquekey: uniquekey,
        vendorId: vendorId,
        projectId: projectId,
        materialRequisitionId: materialRequisitionId,
        materialRequisitionUniqukey: materialRequisitionUniqukey,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWithBackButton(
        screenTitle: "Quotation",
        authorization: AuthorizationModel(),
      ),
      body: BlocBuilder<QuotationCubit, QuotationState>(
        builder: (context, state) {
          final vendor = _vendorOf(state);
          final firstTerms = _termsOf(state);
          if (vendor == null || firstTerms == null) {
            return const Center(child: Text('No quotation found'));
          }
          // GST STARTING WITH 27 = MAHARASHTRA = IGST READ-ONLY
          final igstEditable = !vendor.gstNumber.trim().startsWith('27');
          return Column(
            children: [
              Expanded(
                child: ListenableBuilder(
                  listenable: _editMode,
                  builder: (context, _) {
                    final editing = _editMode.value;
                    final terms = _currentTerms() ?? firstTerms;
                    return ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      children: [
                        _live((t) => _headerCard(vendor, t, editing)),
                        _live(
                          (t) => _sectionHeader(
                            'Materials',
                            AppColor.primary,
                            t.materialsTotal.toIndianCurrency(),
                          ),
                        ),
                        for (final line in terms.materialLines)
                          _lineTile(line, editing, igstEditable),
                        if (terms.serviceLines.isNotEmpty) ...[
                          _live(
                            (t) => _sectionHeader(
                              'Services',
                              AppColor.purple700,
                              t.servicesTotal.toIndianCurrency(),
                            ),
                          ),
                          for (final line in terms.serviceLines)
                            _lineTile(
                              line,
                              editing,
                              igstEditable,
                              locked: terms.materialRequisitionQuotationData
                                  .any((e) => e.isFinalizedByOtherVendor),
                            ),
                        ],
                        _sectionHeader('Other Details', AppColor.grey, '-'),
                        _otherDetails(terms, editing),
                      ],
                    );
                  },
                ),
              ),
              ValueListenableBuilder<bool>(
                valueListenable: _editMode,
                builder: (context, editing, _) {
                  if (!editing) return _live((t) => _totalSummary(t));
                  return SafeArea(
                    minimum: const EdgeInsets.all(16),
                    child: Row(
                      spacing: 10,
                      children: [
                        Expanded(
                          child: CustomButton.cancel(onPressed: _cancelEdit),
                        ),
                        Expanded(
                          child: CustomButton(text: "Save", onPressed: _onSave),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _lineTile(
    MaterialRequisitionQuotationModel line,
    bool editing,
    bool igstEditable, {
    bool locked = false,
  }) {
    final pos =
        _currentTerms()?.materialRequisitionQuotationData.indexOf(line) ?? -1;
    final id =
        '${line.materialRequisitionDetailId}_${line.materialRequisitionQuotationId}_$pos';
    final editable = editing && !locked && !line.isFinalizedByOtherVendor;
    return QuotationLineTile(
      key: ValueKey('tile_${id}_$editable'),
      line: line,
      editable: editable,
      igstEditable: igstEditable,
      revision: _revision,
      onChanged: _onFieldChanged,
      initiallyExpanded: _expanded.contains(id),
      onExpansionChanged: (open) {
        open ? _expanded.add(id) : _expanded.remove(id);
      },
    );
  }

  Widget _headerCard(
    VendorQuotationModel vendor,
    MaterialRequisitionQuotationTermsModel terms,
    bool editing,
  ) {
    final hasFile = terms.quotationUrl.trim().isNotEmpty;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: commonCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 6,
                      children: [
                        Flexible(
                          child: Text(
                            vendor.companyName,
                            style: AppTextStyle.ts14M(),
                          ),
                        ),
                        InkWell(
                          onTap:
                              () => copy(
                                context: context,
                                snackBarTitle: 'Magic Link',
                                text: vendor.magicLinkUrl,
                              ),
                          child: Padding(
                            padding: const EdgeInsets.only(top: 5.0),
                            child: const Icon(
                              Icons.copy,
                              size: 14,
                              color: AppColor.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    vendorNameTile(companyName: vendor.vendorName),
                  ],
                ),
              ),
              if (!editing)
                CustomIconButton.edit(
                  isDisabled: _isEditDisabled,
                  onPressed: () => _startEdit(terms),
                ),
            ],
          ),
          if (!editing)
            buildRowTitleValue(
              title: 'Quotation',
              value: terms.quotationUrl,
              fixesWidth: 80,
              titleTextStyle: AppTextStyle.ts12M(color: AppColor.grey),
              customValueWidget: CustomIconButton(
                padding: EdgeInsets.only(top: 2, right: 10),
                backgroundColor: AppColor.white,
                onPressed:
                    hasFile
                        ? () => showFilePreviewDialog(
                          context,
                          title: "Quotation Document",
                          terms.quotationUrl.split(','),
                        )
                        : () {},
                icon: Icon(
                  Icons.visibility_outlined,
                  size: 18,
                  color: hasFile ? AppColor.primary : AppColor.grey2,
                ),
              ),
            ),
          statBox([
            ('GST Number', vendor.gstNumber, null),
            (
              'Grand Total',
              terms.grandTotal.toIndianCurrency(),
              AppColor.primary,
            ),
          ]),
          statBox([
            ('Base Amount', terms.baseTotal.toIndianCurrency(), null),
            (
              'Total Tax',
              terms.taxTotal.toIndianCurrency(),
              AppColor.rustOrange,
            ),
          ]),
          if (!editing)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CustomButton(
                  isDisable: _isClearDisabled(terms),
                  backgroundColor: AppColor.lightBlueBg2,
                  textColor: AppColor.primary,
                  text: 'Clear Quotation',
                  onPressed: () {
                    if (_isClearDisabled(terms)) return;
                    _showPopupToClearQuoatation(
                      context: context,
                      materialRequisitionQuotationTermsId:
                          terms.materialRequisitionQuotationTermsId,
                      uniquekey: terms.uniquekey,
                      vendorId: terms.vendorId,
                      projectId: widget.projectId,
                      materialRequisitionId: widget.materialRequisitionId,
                      materialRequisitionUniqukey:
                          context
                              .read<MaterialRequisitionCubit>()
                              .state
                              .materialRequisitionOverview
                              ?.uniquekey ??
                          '',
                    );
                  },
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, Color color, String trailing) {
    return Container(
      margin: const EdgeInsets.only(top: 16, bottom: 8),
      child: Row(
        spacing: 8,
        children: [
          Icon(Icons.circle, size: 8, color: color),
          Text(title, style: AppTextStyle.ts12SB(color: color)),
          Expanded(child: Divider(color: color.withValues(alpha: 0.25))),
          Text(trailing, style: AppTextStyle.ts12M(color: AppColor.grey)),
        ],
      ),
    );
  }

  Widget _otherDetails(
    MaterialRequisitionQuotationTermsModel terms,
    bool editing,
  ) {
    if (!editing) {
      Widget labelRow(String title, int days, Color bg) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: AppTextStyle.ts12M()),
            Text('$days', style: AppTextStyle.ts14SB()),
          ],
        ),
      );
      return Column(
        children: [
          labelRow(
            'Expected Delivery (Days)',
            terms.expectedDeliveryInDays,
            AppColor.lightGreenBg2,
          ),
          labelRow(
            'Expected Payment (Days)',
            terms.expectedPaymentInDays,
            AppColor.lightGrey,
          ),
        ],
      );
    }
    return Container(
      decoration: commonCardDecoration(),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTextField(
            textController: _deliveryCtrl,
            title: 'Expected Delivery (Days)',
            hint: 'Enter Days',
            keyboardType: TextInputType.number,
            inputFormatterList: InputValidator.digit(5),
            onChangeFunction: (s) {
              final t = _currentTerms();
              if (t != null) t.expectedDeliveryInDays = (int.tryParse(s) ?? 0);
            },
          ),
          CustomTextField(
            textController: _paymentCtrl,
            title: 'Expected Payment (Days)',
            hint: 'Enter Days',
            keyboardType: TextInputType.number,
            inputFormatterList: InputValidator.digit(5),
            onChangeFunction: (s) {
              final t = _currentTerms();
              if (t != null) t.expectedPaymentInDays = (int.tryParse(s) ?? 0);
            },
          ),
          CustomMultiFilePicker(
            key: ValueKey('picker_$editing'),
            title: "Quotation",
            filePickType: FilePickType.image,
            initialFileList: _quotationFile.fileNameList,
            initialFileBytes: _quotationFile.fileBytesList,
            onFilePickedCallback: (bytesList, fileNameList) {
              _quotationFile.fileNameList = fileNameList;
              _quotationFile.fileBytesList = bytesList;
            },
            onFileDeleteCallback: (fileBytesList, fileNameList, deleted) {
              _quotationFile.fileBytesList = fileBytesList;
              _quotationFile.fileNameList = fileNameList;
              _quotationFile.deletedFileList = deleted;
            },
          ),
        ],
      ),
    );
  }

  Widget _totalSummary(
    MaterialRequisitionQuotationTermsModel terms, {
    bool pinned = true,
  }) {
    final rate =
        terms.baseTotal == 0 ? 0.0 : terms.taxTotal * 100 / terms.baseTotal;
    Widget row(
      String title,
      String value, {
      String? subtitle,
      Color? valueColor,
      bool bold = false,
    }) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 8,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    title,
                    style:
                        bold
                            ? AppTextStyle.ts14SB()
                            : AppTextStyle.ts14M(color: AppColor.grey),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: AppTextStyle.ts12M(
                        color: AppColor.grey.withValues(alpha: 0.7),
                      ),
                    ),
                ],
              ),
            ),
            Text(
              value,
              style: AppTextStyle.ts14SB(color: valueColor ?? AppColor.black),
            ),
          ],
        ),
      );
    }

    final divider = Divider(
      height: 1,
      thickness: 0.5,
      color: AppColor.grey2.withValues(alpha: 0.8),
    );
    return Container(
      margin:
          pinned
              ? const EdgeInsets.symmetric(horizontal: 16, vertical: 12)
              : const EdgeInsets.only(top: 16),
      decoration: commonCardDecoration(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColor.darkBlue900.withValues(alpha: 0.9),
            padding: const EdgeInsets.all(16),
            child: Text(
              'Total Summary',
              style: AppTextStyle.ts14M(color: AppColor.white),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                row('Base Amount', terms.baseTotal.toIndianCurrency()),
                divider,
                row(
                  'Total Tax',
                  terms.taxTotal.toIndianCurrency(),
                  subtitle: '${(rate).addCommas()}% combined (CGST+SGST+IGST)',
                  valueColor: AppColor.rustOrange,
                ),
                divider,
                row(
                  'Grand Total',
                  terms.grandTotal.toIndianCurrency(),
                  valueColor: AppColor.darkGreen50,
                  bold: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget statBox(List<(String, String, Color?)> items) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: AppColor.lightGreyBackground,
      border: Border.all(color: AppColor.grey2, width: .5),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        for (final (title, value, color) in items)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(title, style: AppTextStyle.ts12M(color: AppColor.grey)),
                Text(
                  value,
                  style: AppTextStyle.ts14SB(color: color ?? AppColor.black),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
