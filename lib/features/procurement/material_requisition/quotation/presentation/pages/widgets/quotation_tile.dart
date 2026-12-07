import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/quotation/data/model/quotation.model.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/utils/input_validator.dart';
import 'package:k3h_erp_app/widgets/expansion_tile/custom_expansion_tile.dart';
import 'package:k3h_erp_app/widgets/text_field/custom_text_field.dart';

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
  late final _igst = _c(widget.line.ugst);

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
        c.value = const TextEditingValue(
          text: '0',
          selection: TextSelection.collapsed(offset: 1),
        );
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
      TextEditingController(text: v.toString());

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
      keyboardType: TextInputType.numberWithOptions(decimal: true),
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
            '${(pct).addCommas()}%',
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
                '${l.computeTaxAmount.toIndianCurrency()} (${(l.computeTaxPercent).addCommas()}%)',
                style: AppTextStyle.ts12SB(color: AppColor.rustOrange),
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
            'Tax: ${l.computeTaxAmount.toIndianCurrency()} (${(l.computeTaxPercent).addCommas()}% combined)',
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
        color: AppColor.lightGreenBg2,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(9)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Total Amt',
            style: AppTextStyle.ts14M(color: AppColor.darkGreen50),
          ),
          Text(
            l.computeGrandTotal.toIndianCurrency(),
            style: AppTextStyle.ts14SB(color: AppColor.darkGreen50),
          ),
        ],
      ),
    );
  }
}
