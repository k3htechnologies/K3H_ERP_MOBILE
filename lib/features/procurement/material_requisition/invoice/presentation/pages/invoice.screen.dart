import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/presentation/cubit/invoice_cubit.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/data/model/material_requisition.model.dart';
import 'package:k3h_erp_app/routes/app_routes.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/widgets/custom_click_to_contact_widget.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';

class InvoiceScreen extends StatefulWidget {
  final VoidCallback onApproveSuccess;
  final MaterialRequisitionModel overview;

  const InvoiceScreen({
    super.key,
    required this.overview,
    required this.onApproveSuccess,
  });

  @override
  State<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends State<InvoiceScreen> {
  late InvoiceCubit _invoiceCubit;
  @override
  void initState() {
    _invoiceCubit = context.read<InvoiceCubit>();
    _invoiceCubit.getInvoiceSummaryList(
      context,
      widget.overview.materialRequisitionId,
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InvoiceCubit, InvoiceState>(
      builder: (context, state) {
        if ((state.isLoading ?? false) && state.invoiceSummaryList.isEmpty) {
          return Center(child: loader());
        }
        if (state.invoiceSummaryList.isEmpty) {
          return Center(child: noDataWidget(iconSize: 160));
        }

        return ListView.separated(
          itemCount: state.invoiceSummaryList.length,
          separatorBuilder: (context, index) => verticalSpacing(),
          itemBuilder: (context, index) {
            final vendor = state.invoiceSummaryList[index];
            final titleTextStyle = AppTextStyle.ts12R(color: AppColor.grey);
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColor.lightBlue.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFD6E4FA)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  GestureDetector(
                    onTap: () async {
                      await goRouter.pushNamed(
                        AppRoutes.viewInvoice,
                        extra: {"invoiceSummary": vendor},
                      );
                      await _invoiceCubit.clearGrnList();
                    },
                    child: Text(
                      vendor.finalVendorCompanyName,
                      style: AppTextStyle.ts14M(color: AppColor.primary),
                    ),
                  ),
                  const SizedBox(height: 4),
                  vendorNameTile(vendorName: vendor.finalVendor),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Divider(height: 1, color: AppColor.dividerColor),
                  ),

                  // Contact and GST
                  Row(
                    spacing: 10,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildColumnTitleValue(
                        title: "Mobile Number",
                        titleTextStyle: titleTextStyle,
                        value: vendor.finalVendorMobileNumber,
                        customValueWidget: CustomClickToContactText(
                          countryCode:
                              vendor.finalVendorMobileNumberCountryCode,
                          value: vendor.finalVendorMobileNumber,
                        ),
                      ),
                      buildColumnTitleValue(
                        title: "GST Number",
                        titleTextStyle: titleTextStyle,
                        value: vendor.finalVendorGstNumber,
                      ),
                    ],
                  ),
                  verticalSpacing(height: 10),
                  buildColumnTitleValue(
                    title: "Bank Name",
                    titleTextStyle: titleTextStyle,
                    value: vendor.finalVendorBankName,
                    removeExpanded: true,
                  ),
                  verticalSpacing(height: 10),
                  Row(
                    spacing: 10,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildColumnTitleValue(
                        title: "Account Number",
                        titleTextStyle: titleTextStyle,
                        value: vendor.finalVendorAccountNumber,
                      ),
                      buildColumnTitleValue(
                        title: "IFSC Code",
                        titleTextStyle: titleTextStyle,
                        value: vendor.finalVendorIfscCode,
                      ),
                    ],
                  ),
                  verticalSpacing(),
                  buildRowTitleValue(
                    title: "Cancelled Cheque",
                    titleTextStyle: titleTextStyle,
                    value: vendor.finalVendorCancelledChequeUrl,
                    customValueWidget: GestureDetector(
                      onTap: () {
                        if (vendor.finalVendorCancelledChequeUrl.isNotEmpty) {
                          showFilePreviewDialog(
                            title: "Cancelled Cheque",
                            context,
                            vendor.finalVendorCancelledChequeUrl.split(","),
                          );
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(top: 2.0, right: 10),
                        child: Icon(
                          Icons.remove_red_eye_outlined,
                          size: 18,
                          color:
                              vendor.finalVendorCancelledChequeUrl.isEmpty
                                  ? AppColor.grey
                                  : AppColor.primary,
                        ),
                      ),
                    ),
                  ),
                  Divider(height: 18, color: AppColor.dividerColor),

                  // PO details
                  Text(
                    "PO Details",
                    style: AppTextStyle.ts12SB(color: AppColor.grey),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 10,
                    children: [
                      buildColumnTitleValue(
                        title: "PO Code",
                        titleTextStyle: titleTextStyle,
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
                        titleTextStyle: titleTextStyle,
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
                        titleTextStyle: titleTextStyle,
                        value: vendor.poPaidAmount.toIndianCurrency(),
                        valueTextStyle: AppTextStyle.ts14SB(),
                      ),
                      buildColumnTitleValue(
                        title: "Outstanding (₹)",
                        titleTextStyle: AppTextStyle.ts12R(
                          color: AppColor.grey,
                        ),
                        valueTextStyle: AppTextStyle.ts14SB(),
                        value: vendor.poPendingAmount.toIndianCurrency(),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Divider(height: 1, color: AppColor.dividerColor),
                  ),

                  // Invoice details
                  Text(
                    "Invoice Details (₹)",
                    style: AppTextStyle.ts12SB(color: AppColor.grey),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 10,
                    children: [
                      buildColumnTitleValue(
                        title: "Total (₹)",
                        titleTextStyle: titleTextStyle,
                        value: vendor.totalInvoiceAmount.toIndianCurrency(),
                      ),
                      buildColumnTitleValue(
                        title: "Paid (₹)",
                        titleTextStyle: titleTextStyle,
                        value: vendor.totalAmountPaid.toIndianCurrency(),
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
                        titleTextStyle: titleTextStyle,
                        value: vendor.totalTdsAmountPaid.toIndianCurrency(),
                      ),
                      buildColumnTitleValue(
                        title: "Outstanding (₹)",
                        titleTextStyle: titleTextStyle,
                        value:
                            (vendor.totalInvoiceAmount - vendor.totalAmountPaid)
                                .toIndianCurrency(),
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
                        titleTextStyle: titleTextStyle,

                        value: vendor.totalCreditNoteAmount.toIndianCurrency(),
                      ),
                      buildColumnTitleValue(
                        title: "Debit Note (₹)",
                        titleTextStyle: titleTextStyle,

                        value: vendor.totalDebitNoteAmount.toIndianCurrency(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  buildColumnTitleValue(
                    title: "Retention (₹)",
                    removeExpanded: true,
                    titleTextStyle: titleTextStyle,
                    value: vendor.remainingInvoiceAmount.toIndianCurrency(),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
