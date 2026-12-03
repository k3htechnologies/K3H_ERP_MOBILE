import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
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
import 'package:k3h_erp_app/widgets/custom_multi_file_picker.dart';
import 'package:k3h_erp_app/widgets/expansion_tile/custom_expansion_tile.dart';
import 'package:k3h_erp_app/widgets/text_field/custom_text_field.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';

const Color _navy = Color(0xFF0F2747);
const Color _orange = Color(0xFFF08A24);
const Color _teal = Color(0xFF0E9F8E);
const Color _mint = Color(0xFFEAF8F1);

/// Screen mode in one object so a single notification rebuilds everything.
/// [session] is bumped on every mode change so tiles/pickers get fresh controllers.
class _Mode {
  final bool editing;
  final int session;
  const _Mode(this.editing, this.session);
}

/// Vendor quotation detail.
/// Default = read-only labels. "Edit" switches to text fields and shows
/// Cancel / Save at the bottom. Save -> back to labels. Cancel -> discard.
///
/// No setState: mode lives in [_mode], live totals refresh through [_revision].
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

  /// Bumped whenever a field changes, so totals everywhere recompute.
  final ValueNotifier<int> _revision = ValueNotifier(0);

  /// Which line tiles are open, so they stay open when the mode changes.
  final Set<int> _expanded = {};

  /// JSON copy of the terms taken when Edit starts. Fields are edited in place
  /// on the model, so Cancel restores from this.
  String? _snapshot;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<QuotationCubit>();
  }

  @override
  void dispose() {
    // Leaving the screen while editing = discard unsaved changes.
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

  void _onFieldChanged() => _revision.value++; // totals are getters

  void _setMode({required bool editing}) =>
      _mode.value = _Mode(editing, _mode.value.session + 1);

  // --------------------------------------------------------------------------
  // Edit / Cancel / Save
  // --------------------------------------------------------------------------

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

    // Show the already-uploaded quotation (if any) in the picker.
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

  /// Puts the pre-edit values back into the model (in place, no emit needed).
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

  Future<void> _onSave(MaterialRequisitionQuotationTermsModel terms) async {
    final ok = await _cubit.addUpdateSelectedVendorQuotation(
      context: context,
      terms: terms,
      file: _quotationFile,
      materialRequisitionId: widget.materialRequisitionId,
      uniqueKey: widget.uniqueKey,
      projectId: widget.projectId,
    );
    if (ok && mounted) {
      _snapshot = null; // saved: nothing to restore
      _setMode(editing: false); // card turns back into labels
    }
  }

  // --------------------------------------------------------------------------
  // Build
  // --------------------------------------------------------------------------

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
          final terms = _termsOf(state);
          if (vendor == null || terms == null) {
            return const Center(child: Text('No quotation found'));
          }

          return Column(
            children: [
              Expanded(
                // rebuilds on mode change and on every field change
                child: ListenableBuilder(
                  listenable: Listenable.merge([_mode, _revision]),
                  builder: (context, _) {
                    final mode = _mode.value;
                    return ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      children: [
                        _headerCard(vendor, terms, mode),
                        _sectionHeader(
                          'Materials',
                          AppColor.primary,
                          trailing: terms.materialsTotal.toIndianCurrency(),
                        ),
                        for (final line in terms.materialLines)
                          _lineTile(line, mode),
                        if (terms.serviceLines.isNotEmpty) ...[
                          _sectionHeader(
                            'Services',
                            AppColor.purple700,
                            trailing: terms.servicesTotal.toIndianCurrency(),
                          ),
                          for (final line in terms.serviceLines)
                            _lineTile(line, mode),
                        ],
                        _sectionHeader(
                          'Other Details',
                          AppColor.grey,
                          trailing: '-',
                        ),
                        _otherDetails(terms, mode),
                      ],
                    );
                  },
                ),
              ),
              // Cancel / Save only while editing
              ValueListenableBuilder<_Mode>(
                valueListenable: _mode,
                builder: (context, mode, _) {
                  if (!mode.editing) return _totalSummary(terms);
                  return SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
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
                              onPressed:
                                  state.isSaving ? () {} : () => _onSave(terms),
                            ),
                          ),
                        ],
                      ),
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

  Widget _lineTile(MaterialRequisitionQuotationModel line, _Mode mode) {
    final id = line.materialRequisitionQuotationId;
    return QuotationLineTile(
      key: ValueKey('${id}_${mode.session}'),
      line: line,
      editable: mode.editing,
      onChanged: _onFieldChanged,
      initiallyExpanded: _expanded.contains(id),
      onExpansionChanged: (open) {
        if (open) {
          _expanded.add(id);
        } else {
          _expanded.remove(id);
        }
      },
    );
  }

  // --------------------------------------------------------------------------
  // Header card: name + copy, "Quotation : eye", Edit, two grey stat boxes
  // --------------------------------------------------------------------------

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
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            vendor.vendorName,
                            style: AppTextStyle.ts14M(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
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
                    const SizedBox(height: 2),
                    Text(
                      vendor.companyName,
                      style: AppTextStyle.ts12M(color: AppColor.grey),
                    ),
                  ],
                ),
              ),
              Text(
                'Quotation :',
                style: AppTextStyle.ts12M(color: AppColor.grey),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap:
                    hasFile
                        ? () => showFilePreviewDialog(
                          context,
                          title: "Quotation Document",
                          terms.quotationUrl.split(','),
                        )
                        : null,
                child: Icon(
                  Icons.visibility_outlined,
                  size: 18,
                  color: hasFile ? AppColor.primary : AppColor.grey2,
                ),
              ),
              // Edit is hidden while editing (Cancel / Save take over)
              if (!mode.editing) ...[
                const SizedBox(width: 10),
                CustomButton(text: "Edit", onPressed: () => _startEdit(terms)),
              ],
            ],
          ),
          verticalSpacing(height: 10),
          _statBox([
            ('GST Number', vendor.gstNumber, null),
            (
              'Grand Total',
              terms.grandTotal.toIndianCurrency(),
              AppColor.primary,
            ),
          ]),
          verticalSpacing(height: 8),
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
                children: [
                  Text(title, style: AppTextStyle.ts12M(color: AppColor.grey)),
                  const SizedBox(height: 4),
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

  Widget _sectionHeader(String title, Color color, {String? trailing}) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(title, style: AppTextStyle.ts12SB(color: color)),
          const SizedBox(width: 8),
          Expanded(child: Divider(color: color.withValues(alpha: 0.25))),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            Text(trailing, style: AppTextStyle.ts12M(color: AppColor.grey)),
          ],
        ],
      ),
    );
  }

  // --------------------------------------------------------------------------
  // Other details: plain fields + picker (edit) / two coloured label rows (view)
  // --------------------------------------------------------------------------

  Widget _otherDetails(
    MaterialRequisitionQuotationTermsModel terms,
    _Mode mode,
  ) {
    Widget labelRow(String title, String value, Color bg) => Container(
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
          Text(value, style: AppTextStyle.ts14SB()),
        ],
      ),
    );

    if (!mode.editing) {
      return Column(
        children: [
          labelRow(
            'Expected Delivery (Days)',
            '${terms.expectedDeliveryInDays}',
            _mint,
          ),
          labelRow(
            'Expected Payment (Days)',
            '${terms.expectedPaymentInDays}',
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
          _NumField(
            label: 'Expected Delivery (Days)',
            hint: 'Enter Days',
            isRequired: true,
            controller: _deliveryCtrl,
            keyboardType: TextInputType.number,
            inputFormatter: InputValidator.digit(5),
            onChanged: (v) => terms.expectedDeliveryInDays = v.toInt(),
          ),
          _NumField(
            label: 'Expected Payment (Days)',
            hint: 'Enter Days',
            isRequired: true,
            controller: _paymentCtrl,
            keyboardType: TextInputType.number,
            inputFormatter: InputValidator.digit(5),
            onChanged: (v) => terms.expectedPaymentInDays = v.toInt(),
          ),
          CustomMultiFilePicker(
            key: ValueKey('picker_${mode.session}'),
            title: "Upload Quotation",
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

  // --------------------------------------------------------------------------
  // Total summary
  // --------------------------------------------------------------------------

  Widget _totalSummary(MaterialRequisitionQuotationTermsModel terms) {
    final rate =
        terms.baseTotal == 0 ? 0.0 : terms.taxTotal * 100 / terms.baseTotal;
    final rateText = rate.toStringAsFixed(rate % 1 == 0 ? 0 : 2);

    Widget row(
      String title,
      String value, {
      String? subtitle,
      Color? valueColor,
      bool bold = false,
    }) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          crossAxisAlignment:
              CrossAxisAlignment.end, // value sits on the last line
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style:
                        bold
                            ? AppTextStyle.ts14SB()
                            : AppTextStyle.ts14M(color: AppColor.grey),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTextStyle.ts12M(
                        color: AppColor.grey.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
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

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Container(
        decoration: commonCardDecoration(),
        clipBehavior: Clip.antiAlias, // rounds the navy header's top corners
        child: Column(
          children: [
            Container(
              width: double.infinity,
              color: _navy,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Text(
                'Total Summary',
                style: AppTextStyle.ts14M(color: AppColor.white),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  row('Base Amount', terms.baseTotal.toIndianCurrency()),
                  divider,
                  row(
                    'Total Tax',
                    terms.taxTotal.toIndianCurrency(),
                    subtitle: '$rateText% combined (CGST+SGST+UGST+IGST)',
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
      ),
    );
  }
}

// ============================================================================
// Line tile: CustomExpandableCard with fields (editable) or labels.
// Stateful only to own its text controllers; it never calls setState.
// The parent rebuilds it (via _revision) whenever a value changes.
// ============================================================================

class QuotationLineTile extends StatefulWidget {
  final MaterialRequisitionQuotationModel line;
  final bool editable;
  final VoidCallback onChanged;
  final bool initiallyExpanded;
  final ValueChanged<bool> onExpansionChanged;

  const QuotationLineTile({
    super.key,
    required this.line,
    required this.editable,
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
  late final _amount = _c(widget.line.amount); // logistics lines
  late final _sgst = _c(widget.line.sgst);
  late final _cgst = _c(widget.line.cgst);
  late final _ugst = _c(widget.line.ugst);
  late final _igst = _c(widget.line.tgst); // IGST is stored in tgst

  TextEditingController _c(double v) =>
      TextEditingController(text: v == 0 ? '' : v.toString());

  @override
  void dispose() {
    for (final c in [_rate, _install, _amount, _sgst, _cgst, _ugst, _igst]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _f(
    String label,
    String hint,
    TextEditingController c,
    void Function(double) set, {
    required TextInputType keyboardType,
    required List<TextInputFormatter>? inputFormatter,
  }) {
    return _NumField(
      label: label,
      hint: hint,
      controller: c,
      keyboardType: keyboardType,
      inputFormatter: inputFormatter,
      onChanged: (v) {
        set(v);
        widget.onChanged(); // parent bumps _revision -> everything recomputes
      },
    );
  }

  /// Read-only box that looks like a disabled field (edit mode).
  Widget _readOnly(String label, String value) => CustomTextField(
    textController: TextEditingController(text: value),
    title: label,
    readOnly: true,
  );

  /// Label above value (view mode).
  Widget _labelValue(String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: AppTextStyle.ts12M(color: AppColor.grey)),
      const SizedBox(height: 4),
      Text(value, style: AppTextStyle.ts14M()),
    ],
  );

  Widget _taxChip(String name, double pct) => Expanded(
    child: Column(
      children: [
        Text(name, style: AppTextStyle.ts10M(color: AppColor.grey)),
        const SizedBox(height: 4),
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
            '${pct.toStringAsFixed(pct % 1 == 0 ? 0 : 2)}%',
            style: AppTextStyle.ts12SB(color: AppColor.orange),
          ),
        ),
      ],
    ),
  );

  Widget _grid2(Widget a, Widget b) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: a),
        const SizedBox(width: 12),
        Expanded(child: b),
      ],
    ),
  );

  Widget _taxTitle() => Padding(
    padding: const EdgeInsets.only(top: 4, bottom: 8),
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
            : l.level1Name.isNotEmpty
            ? l.level1Name
            : l.materialName;
    final subtitle =
        l.isLogistics
            ? ''
            : l.materialRequisitionType == 'Direct'
            ? l.level4Name
            : l.subMaterialName;
    final qtyUnit =
        '${l.materialQuantity.toStringAsFixed(l.materialQuantity % 1 == 0 ? 0 : 2)} ${l.uomCode}';
    final combinedPct = l.computeTaxPercent.toStringAsFixed(
      l.computeTaxPercent % 1 == 0 ? 0 : 2,
    );

    return CustomExpandableCard(
      initiallyExpanded: widget.initiallyExpanded,
      onExpansionChanged: widget.onExpansionChanged,
      margin: const EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.zero,
      headerPadding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColor.white,
        border: Border.all(color: AppColor.grey2.withValues(alpha: 0.6)),
        borderRadius: BorderRadius.circular(10),
      ),
      header: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyle.ts14M()),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: AppTextStyle.ts12M(color: AppColor.grey),
                  ),
              ],
            ),
          ),
          Text(
            l.computeGrandTotal.toIndianCurrency(),
            style: AppTextStyle.ts12SB(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.editable) ...[
                  // ---- edit: Quantity | Unit Price, Base Amt | Installation ----
                  if (l.isLogistics)
                    _f(
                      'Amount',
                      'Enter Amount',
                      _amount,
                      (v) => l.amount = v,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatter: InputValidator.digitWithDecimal(
                        maxDigitsBeforeDecimal: 16,
                      ),
                    )
                  else ...[
                    _grid2(
                      _readOnly('Quantity', qtyUnit),
                      _f(
                        'Unit Price',
                        'Enter Unit Price',
                        _rate,
                        (v) => l.materialPerUnit = v,
                        keyboardType: TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatter: InputValidator.digitWithDecimal(
                          maxDigitsBeforeDecimal: 16,
                        ),
                      ),
                    ),
                    _grid2(
                      _readOnly(
                        'Base Amt',
                        l.computeAmountInstallation.toIndianCurrency(),
                      ),
                      _f(
                        'Installation',
                        'Enter Installation',
                        _install,
                        (v) => l.installation = v,
                        keyboardType: TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatter: InputValidator.digitWithDecimal(
                          maxDigitsBeforeDecimal: 16,
                        ),
                      ),
                    ),
                  ],
                  _taxTitle(),
                  _grid2(
                    _f(
                      'SGST (%)',
                      'Enter SGST',
                      _sgst,
                      (v) => l.sgst = v,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatter: InputValidator.percentage(),
                    ),
                    _f(
                      'CGST (%)',
                      'Enter CGST',
                      _cgst,
                      (v) => l.cgst = v,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatter: InputValidator.percentage(),
                    ),
                  ),
                  _grid2(
                    _f(
                      'UGST (%)',
                      'Enter UGST',
                      _ugst,
                      (v) => l.ugst = v,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatter: InputValidator.percentage(),
                    ),
                    _f(
                      'IGST (%)',
                      'Enter IGST',
                      _igst,
                      (v) => l.tgst = v,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatter: InputValidator.percentage(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Combined Tax',
                          style: AppTextStyle.ts12M(color: AppColor.grey),
                        ),
                        Text(
                          '${l.computeTaxAmount.toIndianCurrency()} ($combinedPct%)',
                          style: AppTextStyle.ts12SB(color: _orange),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  // ---- view: labels above values, tax chips, orange banner ----
                  Divider(color: AppColor.dividerColor, height: 1),
                  verticalSpacing(height: 8),
                  if (l.isLogistics)
                    _labelValue('Amount', l.amount.toIndianCurrency())
                  else ...[
                    _grid2(
                      _labelValue('Quantity', qtyUnit),
                      _labelValue(
                        'Unit Price',
                        l.materialPerUnit.toIndianCurrency(),
                      ),
                    ),
                    _grid2(
                      _labelValue(
                        'Base Amt',
                        l.computeAmountInstallation.toIndianCurrency(),
                      ),
                      _labelValue(
                        'Installation',
                        l.installation.toIndianCurrency(),
                      ),
                    ),
                  ],
                  verticalSpacing(height: 8),
                  Divider(color: AppColor.dividerColor, height: 1),
                  verticalSpacing(height: 8),
                  _taxTitle(),
                  verticalSpacing(height: 8),
                  Row(
                    children: [
                      _taxChip('CGST', l.cgst),
                      _taxChip('SGST', l.sgst),
                      _taxChip('UGST', l.ugst),
                      _taxChip('IGST', l.tgst),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColor.rustOrange.withValues(alpha: 0.05),
                      border: Border.all(
                        color: AppColor.rustOrange.withValues(alpha: 0.2),
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Tax: ${l.computeTaxAmount.toIndianCurrency()} ($combinedPct% combined)',
                      style: AppTextStyle.ts12M(color: AppColor.rustOrange),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          _totalAmtFooter(l),
        ],
      ),
    );
  }

  Widget _totalAmtFooter(MaterialRequisitionQuotationModel l) {
    return ClipRRect(
      // card radius (10) minus its 1px border, so the corners match
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(9)),
      child: Column(
        children: [
          Container(height: 1, color: _teal.withValues(alpha: 0.25)),
          Container(
            width: double.infinity,
            color: _mint,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// Numeric field built on the app's CustomTextField
// ============================================================================

class _NumField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final ValueChanged<double> onChanged;
  final bool isRequired;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatter;

  const _NumField({
    required this.label,
    required this.controller,
    required this.onChanged,
    String? hint,
    this.isRequired = false,
    required this.keyboardType,
    required this.inputFormatter,
  }) : hint = hint ?? 'Enter $label';

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      textController: controller,
      onChangeFunction: (s) => onChanged(double.tryParse(s) ?? 0),
      title: label,
      hint: hint,
      isRequired: isRequired,
      keyboardType: keyboardType,
      inputFormatterList: inputFormatter,
    );
  }
}
