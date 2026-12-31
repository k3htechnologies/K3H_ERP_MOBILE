import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:k3h_erp_app/core/cubit/utils_cubit.dart';
import 'package:k3h_erp_app/core/encryption_manager.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/grn/data/model/grn.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/data/model/invoice.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/presentation/cubit/invoice_cubit.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/presentation/cubit/material_requisition_cubit.dart';
import 'package:k3h_erp_app/routes/app_routes.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/dialog_helper.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/widgets/approve_reject_widget.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_button.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_icon_button.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';
import 'package:k3h_erp_app/widgets/expansion_tile/custom_expansion_tile.dart';
import 'package:k3h_erp_app/widgets/status/status.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';

class ChallanCard extends StatefulWidget {
  final GRNModel grn;
  final int projectId;
  final int materialRequisitionId;

  final Widget? action;
  final bool isAddInvoice;
  final Future<void> Function() onChanged;
  final Future<void> Function(InvoiceModel invoice)? onEditInvoice;

  const ChallanCard({
    super.key,
    required this.grn,
    required this.projectId,
    required this.materialRequisitionId,
    required this.onChanged,
    this.onEditInvoice,
    this.isAddInvoice = false,
    this.action,
  });

  @override
  State<ChallanCard> createState() => _ChallanCardState();
}

class _ChallanCardState extends State<ChallanCard> {
  late final UtilsCubit _utilsCubit;
  late final InvoiceCubit _invoiceCubit;

  final ValueNotifier<bool?> _expansionState = ValueNotifier(null);

  GRNModel get grn => widget.grn;
  int get projectId => widget.projectId;
  int get materialRequisitionId => widget.materialRequisitionId;
  Widget? get action => widget.action;

  TextStyle get _titleStyle => AppTextStyle.ts12R(color: AppColor.grey);

  @override
  void initState() {
    super.initState();
    _utilsCubit = context.read<UtilsCubit>();
    _invoiceCubit = context.read<InvoiceCubit>();
  }

  @override
  void didUpdateWidget(covariant ChallanCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.grn.isInvoiceCreated != true) _expansionState.value = null;
  }

  @override
  void dispose() {
    _expansionState.dispose();
    super.dispose();
  }

  void _loadInvoices() {
    _invoiceCubit.getInvoiceList(
      context: context,
      projectId: projectId,
      materialRequisitionId: materialRequisitionId,
      materialRequisitionGRNId: grn.materialRequisitionGrnId,
      forceRefresh: true,
    );
  }

  String _invoiceTitle(InvoiceModel invoice) =>
      "${invoice.invoiceNumber} > ${invoice.invoiceAmount.toIndianCurrency()}";

  Future<void> _editInvoice(InvoiceModel invoice) async {
    await widget.onEditInvoice?.call(invoice);
    if (mounted) _loadInvoices();
  }

  Future<void> _submitInvoiceApproval(
    InvoiceModel invoice, {
    required bool isApproved,
    required String remark,
  }) async {
    final isSuccess = await _utilsCubit.updateModulesWorkflowApproval(
      context: context,
      moduleName: 'INVOICE APPROVAL',
      id: materialRequisitionId,
      subId: invoice.materialRequisitionInvoiceId,
      projectId: projectId,
      isApproved: isApproved,
      remark: remark.trim(),
    );
    if (mounted && isSuccess) await widget.onChanged();
  }

  Future<void> _openApprovalHistory(InvoiceModel invoice) async {
    final history = await _utilsCubit.getApprovalLogHistory(
      context: context,
      moduleName: 'INVOICE APPROVAL',
      id: materialRequisitionId,
      subId: invoice.materialRequisitionInvoiceId,
      projectId: projectId,
    );
    if (!mounted) return;

    String encryptForRoute(String value) =>
        Uri.encodeComponent(EncryptionManager.encryptData(value));

    goRouter.pushNamed(
      AppRoutes.approvalLogHistory,
      queryParameters: {
        "subTitle": encryptForRoute(_invoiceTitle(invoice)),
        "title": encryptForRoute("Invoice Log History"),
        "approvalList": encryptForRoute(
          jsonEncode(history.map((log) => log.toJson()).toList()),
        ),
      },
    );
  }

  Future<void> _confirmAndDeleteInvoice({
    required InvoiceModel invoice,
    required int invoiceIndex,
  }) async {
    final isConfirmed = await DialogHelper.deleteDialog(
      context,
      'You are about to delete an Invoice?',
      'Deleting this Invoice will permanently remove all associated data.',
    );
    if (!isConfirmed || !mounted) return;

    final isSuccess = await _invoiceCubit.deleteInvoice(
      context: context,
      materialRequisitionGRNId: grn.materialRequisitionGrnId,
      index: invoiceIndex,
      projectId: projectId,
      materialRequisitionInvoiceId: invoice.materialRequisitionInvoiceId,
      uniquekey: invoice.uniquekey,
      materialRequisitionId: materialRequisitionId,
    );

    if (mounted && isSuccess == true) await widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final cardDecoration = BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFE5EAF2)),
    );
    if (widget.isAddInvoice) {
      return ValueListenableBuilder<bool?>(
        valueListenable: _expansionState,
        builder:
            (context, expansionState, _) => CustomExpandableCard(
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.all(14),
              bodyPadding: EdgeInsets.zero,
              decoration: cardDecoration,
              onExpansionChanged:
                  (isExpanded) => _expansionState.value = isExpanded,
              header: _buildChallanHeader(context),
              headerBottom:
                  expansionState == true
                      ? null
                      : Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: _buildMaterialList(),
                      ),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildChallanSummary(context),
                  const SizedBox(height: 12),
                  _buildMaterialList(),
                ],
              ),
            ),
      );
    }
    if (grn.isInvoiceCreated != true) {
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: cardDecoration,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildChallanHeader(context),
            _buildChallanSummary(context),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ValueListenableBuilder<bool?>(
        valueListenable: _expansionState,
        builder: (context, expansionState, _) {
          final isOpen = expansionState == true;
          final hasBeenOpened = expansionState != null;

          return CustomExpandableCard(
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.all(14),
            bodyPadding: EdgeInsets.zero,
            decoration: cardDecoration,
            onExpansionChanged: (isExpanded) {
              _expansionState.value = isExpanded;
              if (isExpanded) _loadInvoices();
            },
            header: _buildChallanHeader(context),
            headerBottom: isOpen ? null : _buildChallanSummary(context),
            body:
                !hasBeenOpened
                    ? const SizedBox.shrink()
                    : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 12),
                        _buildMaterialList(),
                        const SizedBox(height: 16),
                        _buildInvoiceList(),
                        if (isOpen && action != null) ...[
                          const SizedBox(height: 12),
                          action!,
                        ],
                      ],
                    ),
          );
        },
      ),
    );
  }

  Widget _buildChallanHeader(BuildContext context) {
    return Row(
      spacing: 10,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildColumnTitleValue(
          title: "Challan Number",
          titleTextStyle: _titleStyle,
          value: grn.challanNumber,
          customValueWidget: Row(
            children: [
              Flexible(
                child: Text(grn.challanNumber, style: AppTextStyle.ts14SB()),
              ),
              if (grn.remarks.isNotEmpty)
                InkWell(
                  onTap:
                      () => DialogHelper.showNoteDialog(
                        context,
                        note: grn.remarks,
                        title: "Remark",
                      ),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Icon(
                      Icons.info_outline,
                      size: 16,
                      color: AppColor.primary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        buildColumnTitleValue(
          title: "Challan",
          titleTextStyle: _titleStyle,
          value: grn.uploadChallanUrl,
          customValueWidget: CustomButton.documentOutline(
            isDisable: grn.uploadChallanUrl.isEmpty,
            onPressed:
                () => showFilePreviewDialog(
                  context,
                  grn.uploadChallanUrl.split(","),
                  title: "Challan",
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildChallanSummary(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(height: 24, color: AppColor.dividerColor),
        Row(
          spacing: 10,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildColumnTitleValue(
              title: "Proof Of Document",
              titleTextStyle: _titleStyle,
              value: grn.proofOfDocumentUrl,
              customValueWidget: CustomButton.documentOutline(
                isDisable: grn.proofOfDocumentUrl.isEmpty,
                onPressed:
                    () => showFilePreviewDialog(
                      context,
                      grn.proofOfDocumentUrl.split(","),
                      title: "Proof Of Document",
                    ),
              ),
            ),
            _buildField("Vehicle Number", grn.vehicleNumber),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          spacing: 10,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildField(
              "Last Modified Date",
              formatDate(grn.modifiedDate ?? grn.createdDate),
            ),
            _buildField(
              "Last Modified By",
              grn.modifiedBy.isEmpty ? grn.createdBy : grn.modifiedBy,
            ),
          ],
        ),
        if (grn.approvalStatus.isNotEmpty) ...[
          const SizedBox(height: 12),
          buildColumnTitleValue(
            title: "Approval Status",
            titleTextStyle: _titleStyle,
            value: grn.approvalStatus,
            customValueWidget: approvalStatusWidget(grn.approvalStatus),
            removeExpanded: true,
          ),
        ],
        if (action != null) ...[const SizedBox(height: 12), action!],
      ],
    );
  }

  Widget _buildMaterialList() {
    final materials = grn.materialRequisitionDetailGrnData;

    if (materials.isEmpty) {
      return _buildInfoBox(
        children: [Text("No material details", style: _titleStyle)],
      );
    }

    String formatQuantity(double quantity, String uomCode) {
      final number =
          quantity % 1 == 0 ? quantity.toInt().toString() : quantity.toString();
      return "$number $uomCode".trim();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        for (final material in materials)
          _buildInfoBox(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 90,
                    child: Text("Material", style: _titleStyle),
                  ),
                  Text(" : ", style: _titleStyle),
                  Expanded(
                    child: Text(
                      material.materialName,
                      style: AppTextStyle.ts14SB(),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  SizedBox(
                    width: 90,
                    child: Text("Sub Material", style: _titleStyle),
                  ),
                  Text(" : ", style: _titleStyle),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.lightBlue.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        material.subMaterialName,
                        style: AppTextStyle.ts12SB(color: AppColor.primary),
                      ),
                    ),
                  ),
                ],
              ),
              Divider(height: 1, color: AppColor.dividerColor),
              Row(
                spacing: 10,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildField(
                    "Required Date",
                    formatDateTimeAsDDMMMYYYY(material.requiredDate),
                  ),
                  _buildField(
                    "Quantity",
                    formatQuantity(material.materialQuantity, material.uomCode),
                  ),
                  _buildField(
                    "Received Qty",
                    formatQuantity(
                      material.totalReceivedMaterialQuantity,
                      material.uomCode,
                    ),
                  ),
                ],
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildInvoiceList() {
    final grnId = grn.materialRequisitionGrnId;

    return BlocBuilder<InvoiceCubit, InvoiceState>(
      builder: (context, state) {
        final invoices = state.invoicesByGrn[grnId];

        if (invoices == null) {
          if (!state.loadingGrnIds.contains(grnId)) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _loadInvoices();
            });
          }
          return const Center(child: CircularProgressIndicator());
        }

        if (invoices.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: noDataWidget(iconSize: 120, message: "No invoice found"),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var index = 0; index < invoices.length; index++)
              _buildInvoiceDetails(context, invoices[index], index),
          ],
        );
      },
    );
  }

  Widget _buildInvoiceDetails(
    BuildContext context,
    InvoiceModel invoice,
    int invoiceIndex,
  ) {
    final totalAdjustment =
        invoice.debitNoteAmount +
        invoice.creditNoteAmount +
        invoice.retentionAmount;
    final payableAmount = invoice.invoiceAmount - totalAdjustment;
    final outstandingAmount =
        payableAmount -
        invoice.invoiceAmountPaidTillDate -
        invoice.invoiceTdsPaidTillDate;

    // TODO: also check the "Add Invoice" menu permission, as web does.
    final canEditOrDelete =
        !invoice.approvalStatus.toUpperCase().contains("APPROVED");

    final hasDebitNote =
        invoice.debitNoteAmount > 0 || invoice.debitNoteUrl.trim().isNotEmpty;
    final hasCreditNote =
        invoice.creditNoteAmount > 0 || invoice.creditNoteUrl.trim().isNotEmpty;
    final hasRetention = invoice.retentionAmount > 0;

    final invoiceDocuments = {
      "Invoice": invoice.uploadInvoiceUrl,
      "Proforma Invoice": invoice.performaInvoiceUrl,
      "Measurement Report": invoice.measurementReportUrl,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Invoice Details", style: AppTextStyle.ts12SB()),
            Row(
              spacing: 10,
              children: [
                CustomIconButton.edit(
                  isDisabled: !canEditOrDelete,
                  onPressed: () => _editInvoice(invoice),
                ),
                CustomIconButton.delete(
                  isDisabled: !canEditOrDelete,
                  onPressed:
                      () => _confirmAndDeleteInvoice(
                        invoice: invoice,
                        invoiceIndex: invoiceIndex,
                      ),
                ),
              ],
            ),
          ],
        ),

        _buildInfoBox(
          children: [
            Row(
              spacing: 10,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildField("Invoice Number", invoice.invoiceNumber),
                _buildField(
                  "Invoice Amount",
                  invoice.invoiceAmount.toIndianCurrency(),
                ),
              ],
            ),
            Row(
              spacing: 10,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildField(
                  "Total Adjustment",
                  totalAdjustment.toIndianCurrency(),
                ),
                _buildField("Payable Amount", payableAmount.toIndianCurrency()),
              ],
            ),
            Row(
              spacing: 10,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildField(
                  "Amount Paid Till Date",
                  invoice.invoiceAmountPaidTillDate.toIndianCurrency(),
                  valueColor: Colors.green,
                ),
                _buildField(
                  "TDS Paid Till Date",
                  invoice.invoiceTdsPaidTillDate.toIndianCurrency(),
                  valueColor: Colors.green,
                ),
              ],
            ),
            Row(
              spacing: 10,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildField(
                  "Outstanding Amount",
                  outstandingAmount.toIndianCurrency(),
                  valueColor: Colors.red,
                ),
                _buildField(
                  "Invoice Date",
                  formatDateTimeAsDDMMMYYYY(invoice.invoiceDate),
                ),
              ],
            ),
            Row(
              spacing: 10,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildField(
                  "Due Date",
                  formatDateTimeAsDDMMMYYYY(invoice.invoiceDueDate),
                ),
                buildColumnTitleValue(
                  title: "Remark",
                  titleTextStyle: _titleStyle,
                  value: invoice.remarks.isEmpty ? "-" : invoice.remarks,
                  customValueWidget:
                      invoice.remarks.isEmpty
                          ? null
                          : Align(
                            alignment: Alignment.centerLeft,
                            child: InkWell(
                              onTap:
                                  () => DialogHelper.showNoteDialog(
                                    context,
                                    note: invoice.remarks,
                                    title: "Remark",
                                  ),
                              child: Icon(
                                Icons.info_outline,
                                size: 16,
                                color: AppColor.primary,
                              ),
                            ),
                          ),
                ),
              ],
            ),
          ],
        ),

        ApproveRejectWidget(
          isMaster: true,
          actionTitle: invoice.approvalStatus,
          showApproval:
              invoice.isApproval &&
              context
                      .read<MaterialRequisitionCubit>()
                      .state
                      .materialRequisitionOverview
                      ?.materialRequisitionStatus
                      .toUpperCase() !=
                  'CLOSED',
          popupTitle: _invoiceTitle(invoice),
          onApprove:
              (remark) => _submitInvoiceApproval(
                invoice,
                isApproved: true,
                remark: remark,
              ),
          onReject:
              (remark) => _submitInvoiceApproval(
                invoice,
                isApproved: false,
                remark: remark,
              ),
          onThirdTap: () => _openApprovalHistory(invoice),
        ),

        _buildInfoBox(
          children: [
            Text(
              "DOCUMENT'S DETAILS",
              style: AppTextStyle.ts12SB(color: AppColor.grey),
            ),
            for (final document in invoiceDocuments.entries)
              Row(
                children: [
                  SizedBox(
                    width: 150.w,
                    child: Text(document.key, style: _titleStyle),
                  ),
                  Text(":", style: _titleStyle),
                  const Spacer(),
                  CustomButton.documentOutline(
                    isDisable: document.value.isEmpty,
                    onPressed:
                        () => showFilePreviewDialog(
                          context,
                          document.value.split(","),
                          title: document.key,
                        ),
                  ),
                ],
              ),
          ],
        ),

        if (hasDebitNote || hasCreditNote || hasRetention)
          _buildInfoBox(
            children: [
              Text(
                "INVOICE ADJUSTMENT DETAILS",
                style: AppTextStyle.ts12SB(color: AppColor.grey),
              ),
              if (hasDebitNote) ...[
                Row(
                  spacing: 10,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildField("Debit Note Number", invoice.debitNoteNumber),
                    _buildField(
                      "Debit Note Date",
                      formatDateTimeAsDDMMMYYYY(invoice.debitNoteDate),
                    ),
                  ],
                ),
                Row(
                  spacing: 10,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildField(
                      "Debit Note Amount",
                      invoice.debitNoteAmount.toIndianCurrency(),
                    ),
                    buildColumnTitleValue(
                      title: "Debit Note Doc",
                      titleTextStyle: _titleStyle,
                      value: invoice.debitNoteUrl.isEmpty ? "-" : "View",
                      customValueWidget:
                          invoice.debitNoteUrl.isEmpty
                              ? null
                              : buildDocumentRow(
                                context: context,
                                docNumber: "View",
                                url: invoice.debitNoteUrl,
                                title: "Debit Note Doc",
                                docNumberClickable: true,
                              ),
                    ),
                  ],
                ),
              ],
              if (hasCreditNote) ...[
                Row(
                  spacing: 10,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildField("Credit Note Number", invoice.creditNoteNumber),
                    _buildField(
                      "Credit Note Date",
                      formatDateTimeAsDDMMMYYYY(invoice.creditNoteDate),
                    ),
                  ],
                ),
                Row(
                  spacing: 10,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildField(
                      "Credit Note Amount",
                      invoice.creditNoteAmount.toIndianCurrency(),
                    ),
                    buildColumnTitleValue(
                      title: "Credit Note Doc",
                      titleTextStyle: _titleStyle,
                      value: invoice.creditNoteUrl.isEmpty ? "-" : "View",
                      customValueWidget:
                          invoice.creditNoteUrl.isEmpty
                              ? null
                              : buildDocumentRow(
                                context: context,
                                docNumber: "View",
                                url: invoice.creditNoteUrl,
                                title: "Credit Note Doc",
                                docNumberClickable: true,
                              ),
                    ),
                  ],
                ),
              ],
              if (hasRetention)
                Row(
                  spacing: 10,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildField(
                      "Retention Amount",
                      invoice.retentionAmount.toIndianCurrency(),
                    ),
                    const Spacer(),
                  ],
                ),
            ],
          ),

        _buildInfoBox(
          children: [
            Row(
              spacing: 10,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildField("Created By", invoice.createdBy),
                _buildField("Created Date", formatDate(invoice.createdDate)),
              ],
            ),
            if (invoice.modifiedDate != null)
              Row(
                spacing: 10,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildField("Modified By", invoice.modifiedBy),
                  _buildField(
                    "Modified Date",
                    formatDate(invoice.modifiedDate!),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoBox({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColor.lightBlue.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5EAF2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: children,
      ),
    );
  }

  Widget _buildField(String title, String value, {Color? valueColor}) {
    return buildColumnTitleValue(
      title: title,
      titleTextStyle: _titleStyle,
      value: value,
      valueTextStyle: AppTextStyle.ts14M(color: valueColor),
    );
  }
}
