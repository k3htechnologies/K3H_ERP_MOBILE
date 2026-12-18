import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/grn/data/model/grn.model.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';

String _qty(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);

class GrnMaterialCard extends StatelessWidget {
  final MaterialRequisitionDetailGrnDatum material;
  final Widget? actions;
  final double? cumulativeReceived;
  const GrnMaterialCard({
    super.key,
    required this.material,
    this.actions,
    this.cumulativeReceived,
  });
  BoxDecoration _box(Color color, {Color? border, double radius = 6}) =>
      BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius.r),
        border: border == null ? null : Border.all(color: border),
      );
  Widget _field(String label, String value) => buildColumnTitleValue(
    removeExpanded: true,
    titleTextStyle: AppTextStyle.ts12M(color: AppColor.grey),
    title: label,
    value: value,
  );
  Widget _chip(String text, Color color, {Color? border}) => Container(
    margin: EdgeInsets.only(top: 4.h),
    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
    decoration: _box(color, border: border),
    child: Text(text, style: AppTextStyle.ts12SB()),
  );
  Widget _progressBar(double before, double current, double ordered) {
    if (ordered <= 0) return const SizedBox.shrink();
    final b = (before / ordered).clamp(0.0, 1.0).toDouble();
    final c = (current / ordered).clamp(0.0, 1.0 - b).toDouble();
    final rest = (1.0 - b - c).clamp(0.0, 1.0).toDouble();
    int flex(double v) => (v * 1000).round();
    return ClipRRect(
      borderRadius: BorderRadius.circular(6.r),
      child: SizedBox(
        height: 6.h,
        child: Row(
          children: [
            if (flex(b) > 0)
              Expanded(
                flex: flex(b),
                child: Container(
                  color: AppColor.primary.withValues(alpha: 0.35),
                ),
              ),
            if (flex(c) > 0)
              Expanded(
                flex: flex(c),
                child: Container(color: AppColor.primary),
              ),
            if (flex(rest) > 0)
              Expanded(
                flex: flex(rest),
                child: Container(color: AppColor.dividerColor),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = material;
    final ordered = m.materialQuantity;
    final receivedInThisGrn = m.totalReceivedMaterialQuantity;
    final totalReceived =
        cumulativeReceived ?? m.totalReceivedQuantityByRequisition;
    final double pending =
        totalReceived < ordered ? ordered - totalReceived : 0;
    final before =
        (totalReceived - receivedInThisGrn).clamp(0.0, ordered).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Material",
                    style: AppTextStyle.ts12M(color: AppColor.grey),
                  ),
                  _chip(
                    m.materialName,
                    AppColor.white,
                    border: AppColor.dividerColor,
                  ),
                ],
              ),
            ),
            if (actions != null) ...[SizedBox(width: 8.w), actions!],
          ],
        ),
        SizedBox(height: 8.h),
        Text("Sub Material", style: AppTextStyle.ts12M(color: AppColor.grey)),
        _chip(m.subMaterialName, AppColor.lightBlue),
        SizedBox(height: 8.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _field("Required Date", formatDateTimeAsDDMMMYYYY(m.requiredDate)),
            _field("Ordered / Target", "${_qty(ordered)} ${m.uomCode}"),
          ],
        ),
        SizedBox(height: 10.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Received (this GRN)",
              style: AppTextStyle.ts12M(color: AppColor.grey),
            ),
            Text(
              "${_qty(receivedInThisGrn)} ${m.uomCode}",
              style: AppTextStyle.ts14SB(color: AppColor.primary),
            ),
          ],
        ),
        SizedBox(height: 6.h),
        _progressBar(before, receivedInThisGrn, ordered),
        SizedBox(height: 4.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Total till this GRN: ${_qty(totalReceived)} / ${_qty(ordered)}",
              style: AppTextStyle.ts10M(color: AppColor.grey),
            ),
            Text(
              pending == 0
                  ? "Completed"
                  : "${_qty(pending)} ${m.uomCode} pending",
              style: AppTextStyle.ts10M(color: AppColor.grey),
            ),
          ],
        ),
      ],
    );
  }
}
