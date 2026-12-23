import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k3h_erp_app/core/cubit/utils_cubit.dart';
import 'package:k3h_erp_app/core/encryption_manager.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/data/model/material_requisition_stages_summary_model.dart';
import 'package:k3h_erp_app/routes/app_routes.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/widgets/approve_reject_widget.dart';
import 'package:k3h_erp_app/widgets/expansion_tile/custom_expansion_tile.dart';

class MaterialStageSummaryCard extends StatelessWidget {
  final MaterialRequisitionStagesSummaryModel item;
  final String projectName;

  const MaterialStageSummaryCard({
    super.key,
    required this.item,
    required this.projectName,
  });

  Future<void> _openApprovalLog(
    BuildContext context, {
    required String moduleName,
    required String title,
    required String subTitle,
    int? subId,
    int? subSubId,
  }) async {
    final logs = await context.read<UtilsCubit>().getApprovalLogHistory(
      context: context,
      moduleName: moduleName,
      id: item.materialRequisitionId,
      subId: subId,
      subSubId: subSubId,
      projectId: item.projectId,
    );
    if (!context.mounted) return;

    goRouter.pushNamed(
      AppRoutes.approvalLogHistory,
      queryParameters: {
        "title": title,
        "subTitle": subTitle,
        "approvalList": jsonEncode(logs.map((log) => log.toJson()).toList()),
      }.map(
        (key, value) => MapEntry(
          key,
          Uri.encodeComponent(EncryptionManager.encryptData(value)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDirect = item.materialRequisitionType.toUpperCase() == 'DIRECT';
    final uom = isDirect ? item.level4SubMaterialUomCode : item.uomCode;
    final materialTitle = isDirect ? item.level4Name : item.subMaterialName;
    final materialCategory =
        isDirect
            ? [
              item.level1Name,
              item.level2Name,
              item.level3Name,
            ].where((name) => name.isNotEmpty).join(" > ")
            : item.materialName.toUpperCase();
    final requiredDate = formatDateTimeAsDDMMMYYYY(item.requiredDate);
    final isVendorFinalized = item.finalizedVendorId != 0;
    final amount = item.materialAmount.toIndianCurrency();
    final receivedFraction =
        item.materialQuantity <= 0
            ? 0.0
            : (item.totalReceivedMaterialQuantity / item.materialQuantity)
                .clamp(0.0, 1.0)
                .toDouble();

    final stages = [
      _Stage(
        shortName: "REQS",
        title: "Requisition",
        status: item.requisitionStageStatus,
        rows: [
          ("Applied date : ", formatDate(item.requisitionAppliedDate), null),
          ("Approved date : ", formatDate(item.requisitionApprovedDate), null),
        ],
        footer: Padding(
          padding: const EdgeInsets.only(top: 6.0),
          child: ApproveRejectWidget(
            actionTitle: item.materialApprovalStatus,
            showApproval: false,
            popupTitle: "${item.systemGeneratedCode} > $projectName",
            onApprove: (_) async {},
            onReject: (_) async {},
            onThirdTap:
                () => _openApprovalLog(
                  context,
                  moduleName: 'MATERIAL REQUISITION APPROVAL',
                  title: "Material Requisition Log History",
                  subTitle: "${item.systemGeneratedCode} > $projectName",
                ),
          ),
        ),
      ),
      _Stage(
        shortName: "ENQ",
        title: "Enquiry",
        status: item.enquiryStageStatus,
        rows: [
          ("Enquiry float date : ", formatDate(item.enquiryFloatDate), null),
          ("Total vendors : ", "${item.totalEnquiryCount}", null),
        ],
      ),
      _Stage(
        shortName: "QUO",
        title: "Quotation",
        status: item.quotationStageStatus,
        rows: [
          ("First received : ", formatDate(item.quotationReceivedDate), null),
          (
            "Last received : ",
            formatDate(item.lastQuotationReceivedDate),
            null,
          ),
          ("Quotations : ", "${item.totalQuotationReceivedCount}", null),
        ],
      ),
      _Stage(
        shortName: "VEN",
        title: "Finalized vendor",
        status: item.finalizedVendorStageStatus,
        rows: [
          if (!isVendorFinalized)
            ("", "Vendor not finalized", AppColor.grey)
          else ...[
            ("", item.vendorCompanyName, null),
            ("", item.vendorName, AppColor.grey),
            ("", item.vendorSystemGeneratedCode, AppColor.primary),
            ("Amount : ", amount, null),
            (
              "Approved date : ",
              formatDate(item.finalizedVendorApprovedDate),
              null,
            ),
          ],
        ],
        footer:
            !isVendorFinalized
                ? null
                : Padding(
                  padding: const EdgeInsets.only(top: 6.0),
                  child: ApproveRejectWidget(
                    actionTitle: item.finalizedVendorApprovalStatus,
                    showApproval: false,
                    popupTitle: item.vendorName,
                    onApprove: (_) async {},
                    onReject: (_) async {},
                    onThirdTap:
                        () => _openApprovalLog(
                          context,
                          moduleName: 'FINALIZE VENDOR APPROVAL',
                          title: "Finalize Vendor Log History",
                          subTitle: "${item.vendorName} > $amount",
                          subId: item.materialRequisitionDetailId,
                          subSubId: item.finalizedVendorId,
                        ),
                  ),
                ),
      ),
      _Stage(
        shortName: "PO",
        title: "Purchase order",
        status: item.pOStageStatus,
        rows: [
          ("PO Number : ", item.pOSystemGeneratedCode, null),
          ("PO : ", item.pOSystemGeneratedCode.isEmpty ? "" : amount, null),
          (
            "Generated date : ",
            formatDate(item.purchaseOrderGeneratedDate),
            null,
          ),
        ],
      ),
      _Stage(
        shortName: "GRN",
        title: "GRN (Goods receipt)",
        status: item.gRNStageStatus,
        rows: [
          (
            "Received : ",
            "${item.totalReceivedMaterialQuantity.addCommas()} / "
                "${item.materialQuantity.addCommas()} $uom",
            null,
          ),
          (
            "Pending : ",
            "${item.pendingMaterialQuantity.addCommas()} $uom",
            null,
          ),
          ("Total GRN : ", "${item.totalGRNCount}", null),
          (
            "First received : ",
            formatDate(item.firstMaterialReceivedDate),
            null,
          ),
          ("Last received : ", formatDate(item.lastMaterialReceivedDate), null),
          (
            "Completed date : ",
            formatDate(item.materialReceivedCompletedDate),
            null,
          ),
        ],
        footer: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            LinearProgressIndicator(
              value: receivedFraction,
              minHeight: 6,
              color:
                  receivedFraction == 1
                      ? AppColor.darkGreen50
                      : AppColor.primary,
              backgroundColor: AppColor.dividerColor,
            ),
            Text(
              "${(receivedFraction * 100).round()}% received",
              style: AppTextStyle.ts12M(color: AppColor.rustOrange),
            ),
          ],
        ),
      ),
      _Stage(
        shortName: "INV",
        title: "Invoice",
        status: item.invoiceStageStatus,
        rows: [
          ("Total invoice : ", "${item.totalInvoiceCount}", null),
          ("Approved invoice : ", "${item.approvedInvoiceCount}", null),
          ("First invoice : ", formatDate(item.invoiceReceivedDate), null),
          ("Last invoice : ", formatDate(item.lastInvoiceReceivedDate), null),
        ],
      ),
    ];

    final completedCount = stages.where((stage) => stage.isCompleted).length;
    final currentIndex = stages.indexWhere((stage) => !stage.isCompleted);
    final isClosed = item.currentStage.trim().toUpperCase() == 'CLOSED';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: commonCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            materialCategory.isEmpty ? "-" : materialCategory,
            style: AppTextStyle.ts12M(color: AppColor.grey),
          ),
          const SizedBox(height: 4),
          Text(
            materialTitle.isEmpty ? "-" : materialTitle,
            style: AppTextStyle.ts14SB(),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final (label, value) in [
                ("Quantity", "${item.materialQuantity.addCommas()} $uom"),
                ("Required date", requiredDate),
              ])
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        label,
                        style: AppTextStyle.ts12R(color: AppColor.grey),
                      ),
                      Text(
                        value.isEmpty ? "-" : value,
                        style: AppTextStyle.ts12SB(),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            "Remarks: ${item.remark.trim().isEmpty || item.remark == "null" ? "-" : item.remark}",
            style: AppTextStyle.ts12R(color: AppColor.grey),
          ),
          const SizedBox(height: 12),

          Row(
            spacing: 4,
            children: [
              for (final (i, stage) in stages.indexed)
                Expanded(
                  child: Column(
                    spacing: 6,
                    children: [
                      Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: stage.markerColor(i == currentIndex),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      Text(
                        stage.shortName,
                        style: AppTextStyle.ts10M(color: AppColor.grey),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            "$completedCount of ${stages.length} stages completed",
            style: AppTextStyle.ts10R(color: AppColor.grey),
          ),

          if (item.currentStage.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color:
                    currentIndex == -1
                        ? AppColor.lightGreenBg2
                        : isClosed
                        ? AppColor.grey10
                        : AppColor.lightYellowBg2,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                item.currentStage,
                style: AppTextStyle.ts12M(
                  color:
                      currentIndex == -1
                          ? AppColor.darkGreen50
                          : isClosed
                          ? AppColor.grey
                          : AppColor.rustOrange,
                ),
              ),
            ),
          const Divider(height: 24, color: AppColor.dividerColor),

          IconTheme(
            data: const IconThemeData(color: AppColor.primary),
            child: CustomExpandableCard(
              margin: EdgeInsets.zero,
              padding: EdgeInsets.zero,
              decoration: const BoxDecoration(),
              header: Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(
                  "View all stages",
                  style: AppTextStyle.ts12M(color: AppColor.primary),
                ),
              ),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Stage timeline",
                        style: AppTextStyle.ts12M(color: AppColor.grey),
                      ),
                      Text(
                        "$completedCount / ${stages.length} complete",
                        style: AppTextStyle.ts12M(color: AppColor.darkGreen50),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  for (final (i, stage) in stages.indexed)
                    _StageTimelineTile(
                      stage: stage,
                      number: i + 1,
                      isCurrent: i == currentIndex,
                      isLast: i == stages.length - 1,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StageTimelineTile extends StatelessWidget {
  final _Stage stage;
  final int number;
  final bool isCurrent;
  final bool isLast;

  const _StageTimelineTile({
    required this.stage,
    required this.number,
    required this.isCurrent,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final textColor =
        stage.isCompleted
            ? AppColor.darkGreen50
            : isCurrent
            ? AppColor.rustOrange
            : AppColor.grey;
    final badgeColor =
        stage.isCompleted
            ? AppColor.lightGreenBg2
            : isCurrent
            ? AppColor.lightYellowBg2
            : AppColor.grey10;

    return Stack(
      children: [
        if (!isLast)
          const Positioned(
            left: 3.5,
            top: 12,
            bottom: 0,
            child: SizedBox(
              width: 1,
              child: ColoredBox(color: AppColor.dividerColor),
            ),
          ),
        Positioned(
          left: 0,
          top: 4,
          child: CircleAvatar(
            radius: 4,
            backgroundColor: stage.markerColor(isCurrent),
          ),
        ),
        Container(
          margin: const EdgeInsets.only(left: 18, bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(
              color: isCurrent ? AppColor.warning : AppColor.dividerColor,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              Row(
                spacing: 10,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child:
                        stage.isCompleted
                            ? Icon(Icons.check, size: 16, color: textColor)
                            : Text(
                              "0$number",
                              style: AppTextStyle.ts12M(color: textColor),
                            ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(stage.title, style: AppTextStyle.ts12SB()),
                        Text(
                          stage.statusLabel,
                          style: AppTextStyle.ts10M(color: textColor),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              for (final (label, value, color) in stage.rows)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (label.isNotEmpty)
                      Text(
                        label,
                        style: AppTextStyle.ts12R(color: AppColor.grey),
                      ),
                    Flexible(
                      child: Text(
                        value.trim().isEmpty || value == "null" ? "-" : value,
                        style:
                            label.isEmpty
                                ? AppTextStyle.ts12M(color: color)
                                : AppTextStyle.ts12SB(),
                      ),
                    ),
                  ],
                ),
              if (stage.footer != null) stage.footer!,
            ],
          ),
        ),
      ],
    );
  }
}

class _Stage {
  final String shortName;
  final String title;
  final String status;

  final List<(String, String, Color?)> rows;

  final Widget? footer;

  const _Stage({
    required this.shortName,
    required this.title,
    required this.status,
    required this.rows,
    this.footer,
  });

  String get _statusCode =>
      status.toUpperCase().replaceAll(RegExp(r'[^A-Z]'), '');

  bool get isCompleted =>
      _statusCode == 'COMPLETED' || _statusCode == 'APPROVED';

  String get statusLabel => switch (_statusCode) {
    'COMPLETED' => 'Completed',
    'APPROVED' => 'Approved',
    'INPROGRESS' => 'In Progress',
    _ => 'Pending',
  };

  Color markerColor(bool isCurrent) =>
      isCompleted
          ? AppColor.darkGreen50
          : isCurrent
          ? AppColor.warning
          : AppColor.dividerColor;
}
