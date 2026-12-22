import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k3h_erp_app/core/cubit/utils_cubit.dart';
import 'package:k3h_erp_app/core/encryption_manager.dart';
import 'package:k3h_erp_app/core/route_authorization.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/data/model/material_requisition.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/data/model/material_requisition_stages_summary_model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/presentation/cubit/material_requisition_cubit.dart';
import 'package:k3h_erp_app/routes/app_routes.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/widgets/app_bar/custom_app_bar_with_back_button.dart';
import 'package:k3h_erp_app/widgets/app_bar/custom_export_button.dart';
import 'package:k3h_erp_app/widgets/app_bar/search_widget.dart';

import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/widgets/expansion_tile/custom_expansion_tile.dart';
import 'package:k3h_erp_app/widgets/approve_reject_widget.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';
// Also import goRouter, AppRoutes and EncryptionManager, the same way
// your material requisition list screen does.

class MaterialRequisitionStagesSummaryScreen extends StatefulWidget {
  final MaterialRequisitionModel materialRequisitionModel;

  const MaterialRequisitionStagesSummaryScreen({
    super.key,
    required this.materialRequisitionModel,
  });

  @override
  State<MaterialRequisitionStagesSummaryScreen> createState() =>
      _MaterialRequisitionStagesSummaryScreenState();
}

class _MaterialRequisitionStagesSummaryScreenState
    extends State<MaterialRequisitionStagesSummaryScreen> {
  late MaterialRequisitionCubit _materialRequisitionCubit;
  late TextEditingController _searchC;

  @override
  void initState() {
    super.initState();
    _materialRequisitionCubit = context.read<MaterialRequisitionCubit>();
    _searchC = TextEditingController();
    _materialRequisitionCubit.getMaterialRequisitionStagesSummaryList(
      context: context,
      materialRequisitionId:
          widget.materialRequisitionModel.materialRequisitionId,
      projectId: widget.materialRequisitionModel.projectId,
    );
  }

  @override
  void dispose() {
    _searchC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final requisition = widget.materialRequisitionModel;

    return Scaffold(
      appBar: CustomAppBarWithBackButton(
        screenTitle: "Material requisition",
        authorization: AuthorizationModel(),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            RichText(
              text: TextSpan(
                style: AppTextStyle.ts14M(color: AppColor.black),
                children: [
                  TextSpan(text: requisition.systemGeneratedCode),
                  const TextSpan(text: "  >  "),
                  TextSpan(
                    text: requisition.projectName,
                    style: AppTextStyle.ts14M(color: AppColor.grey),
                  ),
                ],
              ),
            ),
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: SearchWidget(
                    hintText: "Search By Material / Sub Material",
                    textController: _searchC,
                    onSubmit: (v) {
                      _materialRequisitionCubit.searchSummary(
                        context: context,
                        searchText: v,
                        materialRequisitionId:
                            requisition.materialRequisitionId,
                        projectId: requisition.projectId,
                      );
                    },
                  ),
                ),
                CustomExportButton(onExport: (v) {}),
              ],
            ),
            Expanded(
              child: BlocBuilder<
                MaterialRequisitionCubit,
                MaterialRequisitionState
              >(
                builder: (context, state) {
                  final items = state.materialRequisitionStagesSummaryList;
                  if ((state.isLoading ?? false) && items.isEmpty) {
                    return Center(child: loader());
                  }
                  if (items.isEmpty) {
                    return Center(
                      child: noDataWidget(
                        message: "No Material Requisition Stages Found",
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: items.length,
                    itemBuilder:
                        (context, index) => MaterialStageSummaryCard(
                          key: ValueKey(
                            items[index].materialRequisitionDetailId,
                          ),
                          item: items[index],
                          projectName: requisition.projectName,
                        ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _qty(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);

String _normalize(String status) =>
    status.toUpperCase().replaceAll(RegExp(r'[^A-Z]'), '');

bool _done(String status) =>
    const ['COMPLETED', 'APPROVED'].contains(_normalize(status));

String _statusLabel(String status) => switch (_normalize(status)) {
  'COMPLETED' => 'Completed',
  'APPROVED' => 'Approved',
  'INPROGRESS' => 'In Progress',
  _ => 'Pending',
};

class _Stage {
  final String short;
  final String title;
  final String status;
  // An empty label means a value-only line.
  final List<(String, String, Color?)> details;

  const _Stage(this.short, this.title, this.status, this.details);
}

class MaterialStageSummaryCard extends StatelessWidget {
  final MaterialRequisitionStagesSummaryModel item;

  final String projectName;

  const MaterialStageSummaryCard({
    super.key,
    required this.item,
    required this.projectName,
  });

  bool get _isDirect => item.materialRequisitionType.toUpperCase() == 'DIRECT';

  String get _uom => _isDirect ? item.level4SubMaterialUomCode : item.uomCode;

  Future<void> _openLog(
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
      // Check these two names in UtilsCubit.
      subId: subId,
      subSubId: subSubId,
      projectId: item.projectId,
    );
    if (!context.mounted) return;

    String encode(String value) =>
        Uri.encodeComponent(EncryptionManager.encryptData(value));

    goRouter.pushNamed(
      AppRoutes.approvalLogHistory,
      queryParameters: {
        "subTitle": encode(subTitle),
        "title": encode(title),
        "approvalList": encode(
          jsonEncode(logs.map((e) => e.toJson()).toList()),
        ),
      },
    );
  }

  List<_Stage> get _stages => [
    _Stage("REQS", "Requisition", item.requisitionStageStatus, [
      ("Applied date", formatDate(item.requisitionAppliedDate), null),
      ("Approved date", formatDate(item.requisitionApprovedDate), null),
    ]),
    _Stage("ENQ", "Enquiry", item.enquiryStageStatus, [
      ("Enquiry float date", formatDate(item.enquiryFloatDate), null),
      ("Total vendors", "${item.totalEnquiryCount}", null),
    ]),
    _Stage("QUO", "Quotation", item.quotationStageStatus, [
      ("First received", formatDate(item.quotationReceivedDate), null),
      ("Last received", formatDate(item.lastQuotationReceivedDate), null),
      ("Quotations", "${item.totalQuotationReceivedCount}", null),
    ]),
    _Stage("VEN", "Finalized vendor", item.finalizedVendorStageStatus, [
      if (item.finalizedVendorId == 0)
        ("", "Vendor not finalized", AppColor.grey)
      else ...[
        ("", item.vendorCompanyName, null),
        ("", item.vendorName, AppColor.grey),
        ("", item.vendorSystemGeneratedCode, AppColor.primary),
        ("Amount (₹)", _qty(item.materialAmount), null),
        ("Approved date", formatDate(item.finalizedVendorApprovedDate), null),
      ],
    ]),
    _Stage("PO", "Purchase order", item.pOStageStatus, [
      if (item.pOSystemGeneratedCode.isNotEmpty) ...[
        ("", item.pOSystemGeneratedCode, AppColor.primary),
        ("PO (₹)", _qty(item.materialAmount), null),
      ],
      ("Generated date", formatDate(item.purchaseOrderGeneratedDate), null),
    ]),
    _Stage("GRN", "GRN (Goods receipt)", item.gRNStageStatus, [
      (
        "Received",
        "${_qty(item.totalReceivedMaterialQuantity)} / "
            "${_qty(item.materialQuantity)} $_uom",
        null,
      ),
      ("Pending", "${_qty(item.pendingMaterialQuantity)} $_uom", null),
      ("Total GRN", "${item.totalGRNCount}", null),
      ("First received", formatDate(item.firstMaterialReceivedDate), null),
      ("Last received", formatDate(item.lastMaterialReceivedDate), null),
      if (item.materialReceivedCompletedDate != null)
        (
          "Completed date",
          formatDate(item.materialReceivedCompletedDate),
          null,
        ),
    ]),
    _Stage("INV", "Invoice", item.invoiceStageStatus, [
      ("Total invoice", "${item.totalInvoiceCount}", null),
      ("Approved invoice", "${item.approvedInvoiceCount}", null),
      ("First invoice", formatDate(item.invoiceReceivedDate), null),
      ("Last invoice", formatDate(item.lastInvoiceReceivedDate), null),
    ]),
  ];

  int get _receivedPercent =>
      item.materialQuantity <= 0
          ? 0
          : (item.totalReceivedMaterialQuantity / item.materialQuantity * 100)
              .clamp(0, 100)
              .round();

  @override
  Widget build(BuildContext context) {
    final stages = _stages;
    final completed = stages.where((s) => _done(s.status)).length;
    // -1 when every stage is completed.
    final current = stages.indexWhere((s) => !_done(s.status));

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: commonCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _isDirect ? "" : item.materialName.toUpperCase(),
            style: AppTextStyle.ts12M(color: AppColor.grey),
          ),
          const SizedBox(height: 8),
          Text(
            _isDirect ? item.level4Name : item.subMaterialName,
            style: AppTextStyle.ts14SB(),
          ),
          if (_isDirect)
            Text(
              [
                item.level1Name,
                item.level2Name,
                item.level3Name,
              ].where((e) => e.isNotEmpty).join(" > "),
              style: AppTextStyle.ts10R(color: AppColor.grey),
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final (label, value) in [
                ("Quantity", "${_qty(item.materialQuantity)} $_uom"),
                ("Required date", formatDateTimeAsDDMMMYYYY(item.requiredDate)),
              ])
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: AppTextStyle.ts12R(color: AppColor.grey),
                      ),
                      const SizedBox(height: 2),
                      Text(value, style: AppTextStyle.ts12SB()),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            "Remarks: ${item.remark.trim().isEmpty ? "-" : item.remark}",
            style: AppTextStyle.ts12R(color: AppColor.grey),
          ),
          const SizedBox(height: 12),
          Row(
            spacing: 4,
            children: [
              for (var i = 0; i < stages.length; i++)
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        height: 6,
                        color:
                            _done(stages[i].status)
                                ? AppColor.darkGreen50
                                : i == current
                                ? AppColor.warning
                                : AppColor.dividerColor,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        stages[i].short,
                        style: AppTextStyle.ts10M(color: AppColor.grey),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            "$completed of ${stages.length} stages completed",
            style: AppTextStyle.ts10R(color: AppColor.grey),
          ),
          if (item.currentStage.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color:
                    current == -1
                        ? AppColor.lightGreenBg2
                        : _normalize(item.currentStage) == 'CLOSED'
                        ? AppColor.grey10
                        : AppColor.lightYellowBg2,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                item.currentStage,
                style: AppTextStyle.ts12M(
                  color:
                      current == -1
                          ? AppColor.darkGreen50
                          : _normalize(item.currentStage) == 'CLOSED'
                          ? AppColor.grey
                          : AppColor.rustOrange,
                ),
              ),
            ),
          ],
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
                        "$completed / ${stages.length} complete",
                        style: AppTextStyle.ts12M(color: AppColor.darkGreen50),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  for (final (i, stage) in stages.indexed)
                    Stack(
                      children: [
                        // Connector line, stretched to the tile height.
                        if (i != stages.length - 1)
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
                            backgroundColor:
                                _done(stage.status)
                                    ? AppColor.darkGreen50
                                    : i == current
                                    ? AppColor.warning
                                    : AppColor.dividerColor,
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.only(left: 18, bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color:
                                  i == current
                                      ? AppColor.warning
                                      : AppColor.dividerColor,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                spacing: 10,
                                children: [
                                  Container(
                                    width: 28,
                                    height: 28,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color:
                                          _done(stage.status)
                                              ? AppColor.lightGreenBg2
                                              : i == current
                                              ? AppColor.lightYellowBg2
                                              : AppColor.grey10,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child:
                                        _done(stage.status)
                                            ? const Icon(
                                              Icons.check,
                                              size: 16,
                                              color: AppColor.darkGreen50,
                                            )
                                            : Text(
                                              "0${i + 1}",
                                              style: AppTextStyle.ts12M(
                                                color:
                                                    i == current
                                                        ? AppColor.rustOrange
                                                        : AppColor.grey,
                                              ),
                                            ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          stage.title,
                                          style: AppTextStyle.ts12SB(),
                                        ),
                                        Text(
                                          _statusLabel(stage.status),
                                          style: AppTextStyle.ts10M(
                                            color:
                                                _done(stage.status)
                                                    ? AppColor.darkGreen50
                                                    : i == current
                                                    ? AppColor.rustOrange
                                                    : AppColor.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              for (final (label, value, color) in stage.details)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      if (label.isNotEmpty)
                                        Text(
                                          label,
                                          style: AppTextStyle.ts12R(
                                            color: AppColor.grey,
                                          ),
                                        ),
                                      Flexible(
                                        child: Text(
                                          value,
                                          style:
                                              label.isEmpty
                                                  ? AppTextStyle.ts12M(
                                                    color: color,
                                                  )
                                                  : AppTextStyle.ts12SB(),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              if (stage.short == "REQS")
                                Padding(
                                  padding: const EdgeInsets.only(top: 10.0),
                                  child: ApproveRejectWidget(
                                    actionTitle: item.materialApprovalStatus,
                                    showApproval: false,
                                    popupTitle:
                                        "${item.systemGeneratedCode} > $projectName",
                                    onApprove: (_) async {},
                                    onReject: (_) async {},
                                    onThirdTap:
                                        () => _openLog(
                                          context,
                                          moduleName:
                                              'MATERIAL REQUISITION APPROVAL',
                                          title:
                                              "Material Requisition Log History",
                                          subTitle:
                                              "${item.systemGeneratedCode} > $projectName",
                                        ),
                                  ),
                                ),
                              if (stage.short == "VEN" &&
                                  item.finalizedVendorId != 0)
                                ApproveRejectWidget(
                                  actionTitle:
                                      item.finalizedVendorApprovalStatus,
                                  showApproval: false,
                                  popupTitle: item.vendorName,
                                  onApprove: (_) async {},
                                  onReject: (_) async {},
                                  onThirdTap:
                                      () => _openLog(
                                        context,
                                        moduleName: 'FINALIZE VENDOR APPROVAL',
                                        title: "Finalize Vendor Log History",
                                        subTitle:
                                            "${item.vendorName} > ₹${_qty(item.materialAmount)}",
                                        subId: item.materialRequisitionDetailId,
                                        subSubId: item.finalizedVendorId,
                                      ),
                                ),
                              if (stage.short == "GRN") ...[
                                const SizedBox(height: 8),
                                LinearProgressIndicator(
                                  value: _receivedPercent / 100,
                                  minHeight: 6,
                                  color:
                                      _receivedPercent == 100
                                          ? AppColor.darkGreen50
                                          : AppColor.primary,
                                  backgroundColor: AppColor.dividerColor,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "$_receivedPercent% received",
                                  style: AppTextStyle.ts12M(
                                    color: AppColor.rustOrange,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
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
