import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:k3h_erp_app/core/route_authorization.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/grn/data/model/grn.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/data/model/invoice_summary.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/presentation/cubit/invoice_cubit.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/presentation/cubit/material_requisition_cubit.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/dialog_helper.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/widgets/app_bar/custom_app_bar_with_back_button.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_button.dart';
import 'package:k3h_erp_app/widgets/custom_click_to_contact_widget.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';
import 'package:k3h_erp_app/widgets/expansion_tile/custom_expansion_tile.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';

class ViewInvoiceScreen extends StatefulWidget {
  final InvoiceSummaryModel invoiceSummaryModel;
  const ViewInvoiceScreen({super.key, required this.invoiceSummaryModel});

  @override
  State<ViewInvoiceScreen> createState() => _ViewInvoiceScreenState();
}

class _ViewInvoiceScreenState extends State<ViewInvoiceScreen> {
  late final InvoiceCubit _invoiceCubit;

  @override
  void initState() {
    super.initState();
    _invoiceCubit = context.read<InvoiceCubit>();
    _loadGrnList();
  }

  Future<void> _loadGrnList() async {
    final overview =
        context
            .read<MaterialRequisitionCubit>()
            .state
            .materialRequisitionOverview;
    await _invoiceCubit.getGrnList(
      context: context,
      materialRequisitionId: widget.invoiceSummaryModel.materialRequisitionId,
      projectId: overview?.projectId ?? 0,
      uniquekey: overview?.uniquekey ?? "",
    );
  }

  /// Same button conditions as the web Invoice table.
  Widget? _buildGrnAction(GRNModel grn, {required bool isMrClosed}) {
    // COMPLETED / CLOSED: only View Payment
    if (isMrClosed) return _viewPaymentButton(grn);

    if (grn.isInvoiceCreated == false) {
      final isPoPaid = widget.invoiceSummaryModel.poPendingAmount <= 0;

      return CustomButton(
        isDisable: isPoPaid,
        onPressed: () {
          if (isPoPaid) return;
          // TODO: navigate to Add Invoice using the GRN id
        },
        backgroundColor: AppColor.primary,
        text: "Add Invoice",
      );
    }

    if (grn.isInvoiceCreated == true) {
      if (grn.isInvoicePaymentCompleted == true) return _viewPaymentButton(grn);

      if (grn.isInvoicePaymentCompleted == false &&
          grn.approvalStatus.toUpperCase() == "APPROVED") {
        return CustomButton(
          onPressed: () {
            // TODO: navigate to Invoice Payment
          },
          backgroundColor: const Color(0xFF00A400),
          text: "Make Payment",
        );
      }
    }

    return null;
  }

  Widget _viewPaymentButton(GRNModel grn) {
    return CustomButton(
      onPressed: () {
        // TODO: navigate to Invoice Payment
      },
      backgroundColor: AppColor.primary,
      text: "View Payment",
    );
  }

  @override
  Widget build(BuildContext context) {
    final vendor = widget.invoiceSummaryModel;
    final titleStyle = AppTextStyle.ts12R(color: AppColor.grey);

    final overview =
        context
            .watch<MaterialRequisitionCubit>()
            .state
            .materialRequisitionOverview;
    final isMrClosed = const [
      "COMPLETED",
      "CLOSED",
    ].contains(overview?.materialRequisitionStatus.toUpperCase());

    return Scaffold(
      appBar: CustomAppBarWithBackButton(
        screenTitle: "Invoice",
        authorization: AuthorizationModel(),
      ),
      body: RefreshIndicator(
        onRefresh: _loadGrnList,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            CustomExpandableCard(
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.all(14),
              bodyPadding: EdgeInsets.zero,
              decoration: BoxDecoration(
                color: AppColor.lightBlue.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFD6E4FA)),
              ),
              header: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vendor.finalVendorCompanyName,
                    style: AppTextStyle.ts14SB(color: AppColor.primary),
                  ),
                  const SizedBox(height: 4),
                  vendorNameTile(vendorName: vendor.finalVendor),
                ],
              ),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Divider(height: 25, color: AppColor.dividerColor),
                  Row(
                    spacing: 10,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildColumnTitleValue(
                        title: "Mobile Number",
                        titleTextStyle: titleStyle,
                        value: vendor.finalVendorMobileNumber,
                        customValueWidget: CustomClickToContactText(
                          countryCode:
                              vendor.finalVendorMobileNumberCountryCode,
                          value: vendor.finalVendorMobileNumber,
                        ),
                      ),
                      buildColumnTitleValue(
                        title: "GST Number",
                        titleTextStyle: titleStyle,
                        value:
                            vendor.finalVendorGstNumber.isEmpty
                                ? "-"
                                : vendor.finalVendorGstNumber,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  buildColumnTitleValue(
                    title: "Bank Name",
                    titleTextStyle: titleStyle,
                    value:
                        vendor.finalVendorBankName.isEmpty
                            ? "-"
                            : vendor.finalVendorBankName,
                    removeExpanded: true,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    spacing: 10,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildColumnTitleValue(
                        title: "Account Number",
                        titleTextStyle: titleStyle,
                        value:
                            vendor.finalVendorAccountNumber.isEmpty
                                ? "-"
                                : vendor.finalVendorAccountNumber,
                      ),
                      buildColumnTitleValue(
                        title: "IFSC Code",
                        titleTextStyle: titleStyle,
                        value:
                            vendor.finalVendorIfscCode.isEmpty
                                ? "-"
                                : vendor.finalVendorIfscCode,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  buildColumnTitleValue(
                    title: "Cancelled Cheque",
                    titleTextStyle: titleStyle,
                    value: vendor.finalVendorCancelledChequeUrl,
                    removeExpanded: true,
                    customValueWidget: CustomButton.documentOutline(
                      isDisable: vendor.finalVendorCancelledChequeUrl.isEmpty,
                      onPressed: () {
                        showFilePreviewDialog(
                          context,
                          vendor.finalVendorCancelledChequeUrl.split(","),
                          title: "Cancelled Cheque",
                        );
                      },
                    ),
                  ),
                  Divider(height: 25, color: AppColor.dividerColor),
                  Text(
                    "PO Details",
                    style: AppTextStyle.ts12SB(color: AppColor.grey),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    spacing: 10,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildColumnTitleValue(
                        title: "PO Code",
                        titleTextStyle: titleStyle,
                        value: vendor.poSystemGeneratedCode,
                        customValueWidget: buildDocumentRow(
                          context: context,
                          docNumber: vendor.poSystemGeneratedCode,
                          url: vendor.purchaseOrderUrl,
                          title: "PO Document",
                        ),
                      ),
                      buildColumnTitleValue(
                        title: "Total (₹)",
                        titleTextStyle: titleStyle,
                        value: vendor.poAmount.toIndianCurrency(),
                        valueTextStyle: AppTextStyle.ts14SB(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    spacing: 10,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildColumnTitleValue(
                        title: "Paid (₹)",
                        titleTextStyle: titleStyle,
                        value: vendor.poPaidAmount.toIndianCurrency(),
                        valueTextStyle: AppTextStyle.ts14SB(),
                      ),
                      buildColumnTitleValue(
                        title: "Outstanding (₹)",
                        titleTextStyle: titleStyle,
                        value: vendor.poPendingAmount.toIndianCurrency(),
                        valueTextStyle: AppTextStyle.ts14SB(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Divider(height: 25, color: AppColor.dividerColor),
                  Text(
                    "Invoice Details",
                    style: AppTextStyle.ts12SB(color: AppColor.grey),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    spacing: 10,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildColumnTitleValue(
                        title: "Total (₹)",
                        titleTextStyle: titleStyle,
                        value: vendor.totalInvoiceAmount.toIndianCurrency(),
                        valueTextStyle: AppTextStyle.ts14SB(),
                      ),
                      buildColumnTitleValue(
                        title: "Paid (₹)",
                        titleTextStyle: titleStyle,
                        value: vendor.totalAmountPaid.toIndianCurrency(),
                        valueTextStyle: AppTextStyle.ts14SB(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    spacing: 10,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildColumnTitleValue(
                        title: "TDS Paid (₹)",
                        titleTextStyle: titleStyle,
                        value: vendor.totalTdsAmountPaid.toIndianCurrency(),
                        valueTextStyle: AppTextStyle.ts14SB(),
                      ),
                      buildColumnTitleValue(
                        title: "Outstanding (₹)",
                        titleTextStyle: titleStyle,
                        value: vendor.remainingInvoiceAmount.toIndianCurrency(),
                        valueTextStyle: AppTextStyle.ts14SB(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    spacing: 10,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildColumnTitleValue(
                        title: "Credit Note (₹)",
                        titleTextStyle: titleStyle,
                        value: vendor.totalCreditNoteAmount.toIndianCurrency(),
                        valueTextStyle: AppTextStyle.ts14SB(),
                      ),
                      buildColumnTitleValue(
                        title: "Debit Note (₹)",
                        titleTextStyle: titleStyle,
                        value: vendor.totalDebitNoteAmount.toIndianCurrency(),
                        valueTextStyle: AppTextStyle.ts14SB(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  buildColumnTitleValue(
                    title: "Retention (₹)",
                    titleTextStyle: titleStyle,
                    value: vendor.totalRetentionAmount.toIndianCurrency(),
                    valueTextStyle: AppTextStyle.ts14SB(),
                    removeExpanded: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text("Challans", style: AppTextStyle.ts14SB()),
            const SizedBox(height: 12),
            BlocBuilder<InvoiceCubit, InvoiceState>(
              builder: (context, state) {
                if (state.isLoading ?? false) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                // Only this vendor's challans for this PO
                final challans =
                    state.grnList
                        .where(
                          (g) =>
                              g.vendorId == vendor.vendorId &&
                              (g.poSystemGeneratedCode.isEmpty ||
                                  g.poSystemGeneratedCode ==
                                      vendor.poSystemGeneratedCode),
                        )
                        .toList();

                if (challans.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: noDataWidget(
                        message: "No challans found for this vendor",
                      ),
                    ),
                  );
                }

                return Column(
                  children: [
                    for (final grn in challans)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE5EAF2)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              spacing: 10,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                buildColumnTitleValue(
                                  title: "Challan Number",
                                  titleTextStyle: titleStyle,
                                  value: grn.systemGeneratedCode,
                                  customValueWidget: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          grn.systemGeneratedCode,
                                          style: AppTextStyle.ts14SB(),
                                        ),
                                      ),
                                      const SizedBox(width: 2),
                                      if (grn.remarks.isNotEmpty)
                                        InkWell(
                                          onTap: () {
                                            DialogHelper.showNoteDialog(
                                              context,
                                              note: grn.remarks,
                                              title: "Remark",
                                            );
                                          },
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                              top: 4,
                                            ),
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
                                  titleTextStyle: titleStyle,
                                  value: grn.uploadChallanUrl,
                                  customValueWidget:
                                      CustomButton.documentOutline(
                                        isDisable: grn.uploadChallanUrl.isEmpty,
                                        onPressed: () {
                                          showFilePreviewDialog(
                                            context,
                                            grn.uploadChallanUrl.split(","),
                                            title: "Challan",
                                          );
                                        },
                                      ),
                                ),
                              ],
                            ),
                            Divider(height: 24, color: AppColor.dividerColor),
                            Row(
                              spacing: 10,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                buildColumnTitleValue(
                                  title: "Proof Of Document",
                                  titleTextStyle: titleStyle,
                                  value: grn.proofOfDocumentUrl,
                                  customValueWidget:
                                      CustomButton.documentOutline(
                                        isDisable:
                                            grn.proofOfDocumentUrl.isEmpty,
                                        onPressed: () {
                                          showFilePreviewDialog(
                                            context,
                                            grn.proofOfDocumentUrl.split(","),
                                            title: "Proof Of Document",
                                          );
                                        },
                                      ),
                                ),
                                buildColumnTitleValue(
                                  title: "Vehicle Number",
                                  titleTextStyle: titleStyle,
                                  value:
                                      grn.vehicleNumber.isEmpty
                                          ? "-"
                                          : grn.vehicleNumber,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              spacing: 10,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                buildColumnTitleValue(
                                  title: "Last Modified Date",
                                  titleTextStyle: titleStyle,
                                  value: DateFormat(
                                    'dd MMMM yyyy h:mm a',
                                  ).format(grn.modifiedDate ?? grn.createdDate),
                                ),
                                buildColumnTitleValue(
                                  title: "Last Modified By",
                                  titleTextStyle: titleStyle,
                                  value:
                                      grn.modifiedBy.isEmpty
                                          ? grn.createdBy
                                          : grn.modifiedBy,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (_buildGrnAction(grn, isMrClosed: isMrClosed)
                                case final action?)
                              action,
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
