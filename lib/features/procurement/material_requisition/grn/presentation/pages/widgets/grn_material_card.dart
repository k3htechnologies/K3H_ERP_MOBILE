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

  /// Optional action buttons (edit / delete) shown next to the material name.
  final Widget? actions;

  const GrnMaterialCard({super.key, required this.material, this.actions});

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

  @override
  Widget build(BuildContext context) {
    final m = material;
    final ordered = m.materialQuantity;
    // Cumulative across the requisition. For this GRN only,
    // use m.totalReceivedMaterialQuantity.
    final received = m.totalReceivedMaterialQuantity;
    final double pending = received < ordered ? ordered - received : 0;
    final progress =
        ordered > 0 ? (received / ordered).clamp(0.0, 1.0).toDouble() : 0.0;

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
        SizedBox(height: 8.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Received Quantity",
              style: AppTextStyle.ts12M(color: AppColor.grey),
            ),
            Text.rich(
              TextSpan(
                text: "${_qty(received)} ${m.uomCode}",
                style: AppTextStyle.ts14SB(color: AppColor.primary),
                children: [
                  TextSpan(
                    text: " / ${_qty(ordered)}",
                    style: AppTextStyle.ts14R(color: AppColor.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        LinearProgressIndicator(
          value: progress,
          minHeight: 6.h,
          color: AppColor.primary,
          backgroundColor: AppColor.dividerColor,
          borderRadius: BorderRadius.circular(6.r),
        ),
        SizedBox(height: 4.h),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            "${_qty(pending)} ${m.uomCode} pending",
            style: AppTextStyle.ts10M(color: AppColor.grey),
          ),
        ),
      ],
    );
  }
}
