import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k3h_erp_app/core/models/file_picker.model.dart';
import 'package:k3h_erp_app/core/route_authorization.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/quotation/data/model/quotation.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/quotation/presentation/cubit/quotation_cubit.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/quotation/presentation/cubit/quotation_state.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/utils/input_validator.dart';
import 'package:k3h_erp_app/widgets/app_bar/custom_app_bar_with_back_button.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_button.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_icon_button.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';
import 'package:k3h_erp_app/widgets/custom_multi_file_picker.dart';
import 'package:k3h_erp_app/widgets/expansion_tile/custom_expansion_tile.dart';
import 'package:k3h_erp_app/widgets/text_field/custom_text_field.dart';

const Color _navy = Color(0xFF0F2747);
const Color _orange = Color(0xFFF08A24);
const Color _teal = Color(0xFF0E9F8E);
const Color _mint = Color(0xFFEAF8F1);

const _decimalKeyboard = TextInputType.numberWithOptions(decimal: true);

String _pct(double v) => v.toStringAsFixed(v % 1 == 0 ? 0 : 2);

// SESSION CHANGES ON EVERY MODE CHANGE SO TILES AND PICKERS GET FRESH CONTROLLERS
class _Mode {
  final bool editing;
  final int session;
  const _Mode(this.editing, this.session);
}

// _mode REBUILDS THE LIST. _revision REBUILDS ONLY THE COMPUTED NUMBERS (NOT THE FIELDS)
class QuotationDetailScreen extends StatefulWidget {
  final int vendorId;
  final int materialRequisitionId;
  final String uniqueKey;
  final int projectId;

  const QuotationDetailScreen({
    super.key,
    required this.vendorId,
    required this.materialRequisitionId,
    required this.uniqueKey,
    required this.projectId,
  });

  @override
  State<QuotationDetailScreen> createState() => _QuotationDetailScreenState();
}

class _QuotationDetailScreenState extends State<QuotationDetailScreen> {
  late final QuotationCubit _cubit;
  final _deliveryCtrl = TextEditingController();
  final _paymentCtrl = TextEditingController();
  final MultiFilePickerModel _quotationFile = MultiFilePickerModel(
    fileBytesList: [],
    fileNameList: [],
    deletedFileList: "",
  );

  final ValueNotifier<_Mode> _mode = ValueNotifier(const _Mode(false, 0));
  final ValueNotifier<int> _revision = ValueNotifier(0);
  final Set<String> _expanded = {};

  // JSON COPY TAKEN WHEN EDIT STARTS. CANCEL RESTORES FROM IT
  String? _snapshot;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<QuotationCubit>();
  }

  @override
  void dispose() {
    if (_mode.value.editing) _restoreSnapshot();
    _mode.dispose();
    _revision.dispose();
    _deliveryCtrl.dispose();
    _paymentCtrl.dispose();
    super.dispose();
  }

  VendorQuotationModel? _vendorOf(QuotationState s) => s.vendorQuotationList
      .firstWhereOrNull((v) => v.vendorId == widget.vendorId);

  MaterialRequisitionQuotationTermsModel? _termsOf(QuotationState s) =>
      _vendorOf(s)?.materialRequisitionQuotationTermsData.firstOrNull;

  // CANCEL REPLACES THE MODEL, SO ALWAYS READ THE CURRENT ONE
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

  // DEFER THE BUMP IF A FIELD CALLBACK FIRES MID-FRAME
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

  void _setMode({required bool editing}) =>
      _mode.value = _Mode(editing, _mode.value.session + 1);

  void _startEdit(MaterialRequisitionQuotationTermsModel terms) {
    _snapshot = jsonEncode(terms.toJson());

    _deliveryCtrl.text =
        terms.expectedDeliveryInDays == 0
            ? ''
            : terms.expectedDeliveryInDays.toString();
    _paymentCtrl.text =
        terms.expectedPaymentInDays == 0
            ? ''
            : terms.expectedPaymentInDays.toString();

    _quotationFile.fileNameList =
        terms.quotationUrl.trim().isEmpty ? [] : terms.quotationUrl.split(',');
    _quotationFile.fileBytesList = [];
    _quotationFile.deletedFileList = "";

    _setMode(editing: true);
  }

  void _cancelEdit() {
    _restoreSnapshot();
    _snapshot = null;
    _setMode(editing: false);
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
      uniqueKey: terms.uniquekey,
      projectId: widget.projectId,
      vendorId: _vendorOf(_cubit.state)?.vendorId ?? 0,
    );
    if (ok && mounted) {
      _snapshot = null;
      _setMode(editing: false);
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
                  listenable: _mode,
                  builder: (context, _) {
                    final mode = _mode.value;
                    final terms = _currentTerms() ?? firstTerms;
                    return ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      children: [
                        _live((t) => _headerCard(vendor, t, mode)),
                        _live(
                          (t) => _sectionHeader(
                            'Materials',
                            AppColor.primary,
                            t.materialsTotal.toIndianCurrency(),
                          ),
                        ),
                        for (final line in terms.materialLines)
                          _lineTile(line, mode, igstEditable),
                        if (terms.serviceLines.isNotEmpty) ...[
                          _live(
                            (t) => _sectionHeader(
                              'Services',
                              AppColor.purple700,
                              t.servicesTotal.toIndianCurrency(),
                            ),
                          ),
                          for (final line in terms.serviceLines)
                            _lineTile(line, mode, igstEditable),
                        ],
                        _sectionHeader('Other Details', AppColor.grey, '-'),
                        _otherDetails(terms, mode),
                        if (mode.editing)
                          _live((t) => _totalSummary(t, pinned: false)),
                      ],
                    );
                  },
                ),
              ),
              ValueListenableBuilder<_Mode>(
                valueListenable: _mode,
                builder: (context, mode, _) {
                  if (!mode.editing) return _live((t) => _totalSummary(t));
                  return SafeArea(
                    minimum: const EdgeInsets.all(16),
                    child: Row(
                      spacing: 10,
                      children: [
                        Expanded(
                          child: CustomButton(
                            backgroundColor: AppColor.grey30,
                            text: "Cancel",
                            textColor: AppColor.grey,
                            onPressed: state.isSaving ? () {} : _cancelEdit,
                          ),
                        ),
                        Expanded(
                          child: CustomButton(
                            text: "Save",
                            onPressed: state.isSaving ? () {} : _onSave,
                          ),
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
    _Mode mode,
    bool igstEditable,
  ) {
    // QUOTATION ID IS 0 FOR UNSAVED LINES, SO ADD DETAIL ID AND POSITION TO MAKE THE KEY UNIQUE
    final pos =
        _currentTerms()?.materialRequisitionQuotationData.indexOf(line) ?? -1;
    final id =
        '${line.materialRequisitionDetailId}_${line.materialRequisitionQuotationId}_$pos';
    return QuotationLineTile(
      key: ValueKey('tile_${id}_${mode.session}'),
      line: line,
      editable: mode.editing,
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
    _Mode mode,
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
                      spacing: 6,
                      children: [
                        Flexible(
                          child: Text(
                            vendor.vendorName,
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
                          child: const Icon(
                            Icons.copy,
                            size: 14,
                            color: AppColor.primary,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      vendor.companyName,
                      style: AppTextStyle.ts12M(color: AppColor.grey),
                    ),
                  ],
                ),
              ),
              if (!mode.editing)
                CustomIconButton.edit(onPressed: () => _startEdit(terms)),
            ],
          ),
          if (!mode.editing)
            buildRowTitleValue(
              title: 'Quotation',
              value: terms.quotationUrl,
              fixesWidth: 80,
              titleTextStyle: AppTextStyle.ts12M(color: AppColor.grey),
              customValueWidget: CustomIconButton(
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
          _statBox([
            ('GST Number', vendor.gstNumber, null),
            (
              'Grand Total',
              terms.grandTotal.toIndianCurrency(),
              AppColor.primary,
            ),
          ]),
          _statBox([
            ('Base Amount', terms.baseTotal.toIndianCurrency(), null),
            ('Total Tax', terms.taxTotal.toIndianCurrency(), _orange),
          ]),
        ],
      ),
    );
  }

  Widget _statBox(List<(String, String, Color?)> items) {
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

  Widget _daysField(
    String label,
    TextEditingController controller,
    ValueChanged<int> onChanged,
  ) {
    return CustomTextField(
      textController: controller,
      title: label,
      hint: 'Enter Days',
      isRequired: true,
      keyboardType: TextInputType.number,
      inputFormatterList: InputValidator.digit(5),
      onChangeFunction: (s) => onChanged(int.tryParse(s) ?? 0),
    );
  }

  Widget _otherDetails(
    MaterialRequisitionQuotationTermsModel terms,
    _Mode mode,
  ) {
    if (!mode.editing) {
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
            _mint,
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
          _daysField('Expected Delivery (Days)', _deliveryCtrl, (v) {
            final t = _currentTerms();
            if (t != null) t.expectedDeliveryInDays = v;
          }),
          _daysField('Expected Payment (Days)', _paymentCtrl, (v) {
            final t = _currentTerms();
            if (t != null) t.expectedPaymentInDays = v;
          }),
          CustomMultiFilePicker(
            key: ValueKey('picker_${mode.session}'),
            title: "Quotation",
            filePickType: FilePickType.image,
            isRequired: true,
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

  // pinned = TRUE: BOTTOM BAR (VIEW MODE). FALSE: INSIDE THE LIST (EDIT MODE)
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
            color: _navy,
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
                  subtitle: '${_pct(rate)}% combined (CGST+SGST+IGST)',
                  valueColor: _orange,
                ),
                divider,
                row(
                  'Grand Total',
                  terms.grandTotal.toIndianCurrency(),
                  valueColor: _teal,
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

// TILE OWNS ITS TEXT CONTROLLERS AND NEVER CALLS setState
class QuotationLineTile extends StatefulWidget {
  final MaterialRequisitionQuotationModel line;
  final bool editable;
  final bool igstEditable;
  final Listenable revision;
  final VoidCallback onChanged;
  final bool initiallyExpanded;
  final ValueChanged<bool> onExpansionChanged;

  const QuotationLineTile({
    super.key,
    required this.line,
    required this.editable,
    required this.igstEditable,
    required this.revision,
    required this.onChanged,
    required this.initiallyExpanded,
    required this.onExpansionChanged,
  });

  @override
  State<QuotationLineTile> createState() => _QuotationLineTileState();
}

class _QuotationLineTileState extends State<QuotationLineTile> {
  late final _rate = _c(widget.line.materialPerUnit);
  late final _install = _c(widget.line.installation);
  late final _amount = _c(widget.line.amount);
  late final _sgst = _c(widget.line.sgst);
  late final _cgst = _c(widget.line.cgst);
  late final _igst = _c(widget.line.ugst); // IGST IS STORED IN ugst

  // GST IS EDITABLE ONLY AFTER THE BASE AMOUNT IS ENTERED
  late final ValueNotifier<bool> _gstEnabled = ValueNotifier(
    _computeGstEnabled(),
  );

  // STOPS SGST/CGST/IGST CLEARING AND MIRRORING FROM RE-TRIGGERING EACH OTHER
  bool _mirroring = false;

  bool _computeGstEnabled() {
    final l = widget.line;
    return l.isLogistics
        ? l.amount > 0
        : (l.materialPerUnit > 0 || l.installation > 0);
  }

  void _syncGstEnabled() {
    final on = _computeGstEnabled();
    if (on == _gstEnabled.value) return;
    if (!on) _clearGst();
    _gstEnabled.value = on;
  }

  void _wipe(List<TextEditingController> controllers) {
    _mirroring = true;
    try {
      for (final c in controllers) {
        c.value = TextEditingValue.empty;
      }
    } finally {
      _mirroring = false;
    }
  }

  void _clearGst() {
    final l = widget.line;
    l.sgst = 0;
    l.cgst = 0;
    l.ugst = 0;
    _wipe([_sgst, _cgst, _igst]);
  }

  // IGST AND CGST/SGST ARE MUTUALLY EXCLUSIVE
  void _clearIgst() {
    if (widget.line.ugst == 0) return;
    widget.line.ugst = 0;
    _wipe([_igst]);
  }

  void _clearSgstCgst() {
    final l = widget.line;
    if (l.sgst == 0 && l.cgst == 0) return;
    l.sgst = 0;
    l.cgst = 0;
    _wipe([_sgst, _cgst]);
  }

  void _mirror(TextEditingController from, TextEditingController to) {
    if (_mirroring) return;
    _mirroring = true;
    try {
      if (to.text != from.text) to.value = from.value;
    } finally {
      _mirroring = false;
    }
  }

  TextEditingController _c(double v) =>
      TextEditingController(text: v == 0 ? '' : v.toString());

  @override
  void dispose() {
    for (final c in [_rate, _install, _amount, _sgst, _cgst, _igst]) {
      c.dispose();
    }
    _gstEnabled.dispose();
    super.dispose();
  }

  Widget _live(Widget Function() build) => ListenableBuilder(
    listenable: widget.revision,
    builder: (context, _) => build(),
  );

  Widget _f(
    String label,
    TextEditingController c,
    void Function(double) set, {
    List<TextInputFormatter>? formatter,
    bool readOnly = false,
  }) {
    return CustomTextField(
      textController: c,
      title: label,
      hint: 'Enter $label',
      readOnly: readOnly,
      keyboardType: _decimalKeyboard,
      inputFormatterList:
          formatter ??
          InputValidator.digitWithDecimal(maxDigitsBeforeDecimal: 16),
      onChangeFunction: (s) {
        set(double.tryParse(s) ?? 0);
        _syncGstEnabled();
        widget.onChanged();
      },
    );
  }

  Widget _readOnly(String label, String value) => CustomTextField(
    textController: TextEditingController(text: value),
    title: label,
    hint: '0',
    readOnly: true,
  );

  Widget _labelValue(String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 4,
    children: [
      Text(label, style: AppTextStyle.ts12M(color: AppColor.grey)),
      Text(value, style: AppTextStyle.ts14M()),
    ],
  );

  Widget _taxChip(String name, double pct) => Expanded(
    child: Column(
      spacing: 4,
      children: [
        Text(name, style: AppTextStyle.ts10M(color: AppColor.grey)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
          decoration: BoxDecoration(
            color: AppColor.holdYellowColor.withValues(alpha: 0.15),
            border: Border.all(
              color: AppColor.rustOrange.withValues(alpha: 0.2),
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            '${_pct(pct)}%',
            style: AppTextStyle.ts12SB(color: AppColor.orange),
          ),
        ),
      ],
    ),
  );

  Widget _grid2(Widget a, Widget b) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [Expanded(child: a), Expanded(child: b)],
    ),
  );

  Widget _taxTitle() => Container(
    margin: const EdgeInsets.only(top: 4, bottom: 8),
    child: Text(
      'Tax Breakdown',
      style: AppTextStyle.ts12M(color: AppColor.grey),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = widget.line;
    final title =
        l.isLogistics
            ? l.materialName
            : l.materialRequisitionType == 'Direct'
            ? l.level4Name
            : l.subMaterialName;
    final qtyUnit =
        '${l.materialQuantity.toStringAsFixed(l.materialQuantity % 1 == 0 ? 0 : 2)} ${l.uomCode}';

    return CustomExpandableCard(
      initiallyExpanded: widget.initiallyExpanded,
      onExpansionChanged: widget.onExpansionChanged,
      margin: const EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.zero,
      headerPadding: const EdgeInsets.all(12),
      bodyPadding: EdgeInsets.zero,
      decoration: BoxDecoration(
        color: AppColor.white,
        border: Border.all(color: AppColor.grey2.withValues(alpha: 0.6)),
        borderRadius: BorderRadius.circular(10),
      ),
      header: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(title, style: AppTextStyle.ts14M())),
          _live(
            () => Text(
              l.computeGrandTotal.toIndianCurrency(),
              style: AppTextStyle.ts12SB(),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            width: double.infinity,
            child:
                widget.editable ? _editBody(l, qtyUnit) : _viewBody(l, qtyUnit),
          ),
          _live(() => _totalAmtFooter(l)),
        ],
      ),
    );
  }

  Widget _editBody(MaterialRequisitionQuotationModel l, String qtyUnit) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (l.isLogistics)
          _f('Amount', _amount, (v) => l.amount = v)
        else ...[
          _grid2(
            _readOnly('Quantity', qtyUnit),
            _f('Unit Price', _rate, (v) => l.materialPerUnit = v),
          ),
          _grid2(
            _live(
              () => _readOnly(
                'Base Amt',
                l.computeAmountInstallation.toIndianCurrency(),
              ),
            ),
            _f('Installation', _install, (v) => l.installation = v),
          ),
        ],
        _taxTitle(),
        ValueListenableBuilder<bool>(
          valueListenable: _gstEnabled,
          builder: (context, enabled, _) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _grid2(
                  _f(
                    'SGST (%)',
                    _sgst,
                    (v) {
                      l.sgst = v;
                      l.cgst = v;
                      _mirror(_sgst, _cgst);
                      if (v > 0) _clearIgst();
                    },
                    readOnly: !enabled,
                    formatter: InputValidator.percentage(),
                  ),
                  _f(
                    'CGST (%)',
                    _cgst,
                    (v) {
                      l.cgst = v;
                      l.sgst = v;
                      _mirror(_cgst, _sgst);
                      if (v > 0) _clearIgst();
                    },
                    readOnly: !enabled,
                    formatter: InputValidator.percentage(),
                  ),
                ),
                _f(
                  'IGST (%)',
                  _igst,
                  (v) {
                    l.ugst = v;
                    if (v > 0) _clearSgstCgst();
                  },
                  readOnly: !enabled || !widget.igstEditable,
                  formatter: InputValidator.percentage(),
                ),
              ],
            );
          },
        ),
        _live(
          () => Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Combined Tax',
                style: AppTextStyle.ts12M(color: AppColor.grey),
              ),
              Text(
                '${l.computeTaxAmount.toIndianCurrency()} (${_pct(l.computeTaxPercent)}%)',
                style: AppTextStyle.ts12SB(color: _orange),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _viewBody(MaterialRequisitionQuotationModel l, String qtyUnit) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Divider(color: AppColor.dividerColor, height: 1),
        if (l.isLogistics)
          _labelValue('Amount', l.amount.toIndianCurrency())
        else ...[
          _grid2(
            _labelValue('Quantity', qtyUnit),
            _labelValue('Unit Price', l.materialPerUnit.toIndianCurrency()),
          ),
          _grid2(
            _labelValue(
              'Base Amt',
              l.computeAmountInstallation.toIndianCurrency(),
            ),
            _labelValue('Installation', l.installation.toIndianCurrency()),
          ),
        ],
        Divider(color: AppColor.dividerColor, height: 1),
        _taxTitle(),
        Row(
          children: [
            _taxChip('CGST', l.cgst),
            _taxChip('SGST', l.sgst),
            _taxChip('IGST', l.ugst),
          ],
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: AppColor.rustOrange.withValues(alpha: 0.05),
            border: Border.all(
              color: AppColor.rustOrange.withValues(alpha: 0.2),
            ),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            'Tax: ${l.computeTaxAmount.toIndianCurrency()} (${_pct(l.computeTaxPercent)}% combined)',
            style: AppTextStyle.ts12M(color: AppColor.rustOrange),
          ),
        ),
      ],
    );
  }

  Widget _totalAmtFooter(MaterialRequisitionQuotationModel l) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: _mint,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(9)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Total Amt', style: AppTextStyle.ts14M(color: _teal)),
          Text(
            l.computeGrandTotal.toIndianCurrency(),
            style: AppTextStyle.ts14SB(color: _teal),
          ),
        ],
      ),
    );
  }
}
