import 'package:flutter/material.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/data/model/invoice_summary.model.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_button.dart';
import 'package:k3h_erp_app/widgets/custom_click_to_contact_widget.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';
import 'package:k3h_erp_app/widgets/expansion_tile/custom_expansion_tile.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';

/// Collapsible card with a vendor's contact, bank, PO and invoice details.
class VendorCard extends StatelessWidget {
  final InvoiceSummaryModel vendor;

  const VendorCard({super.key, required this.vendor});

  TextStyle get _titleStyle => AppTextStyle.ts12R(color: AppColor.grey);

  @override
  Widget build(BuildContext context) {
    return CustomExpandableCard(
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
        spacing: 12,
        children: [
          // Contact and bank details
          Divider(height: 1, color: AppColor.dividerColor),
          Row(
            spacing: 10,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildColumnTitleValue(
                title: "Mobile Number",
                titleTextStyle: _titleStyle,
                value: vendor.finalVendorMobileNumber,
                customValueWidget: CustomClickToContactText(
                  countryCode: vendor.finalVendorMobileNumberCountryCode,
                  value: vendor.finalVendorMobileNumber,
                ),
              ),
              _textField("GST Number", vendor.finalVendorGstNumber),
            ],
          ),
          buildColumnTitleValue(
            title: "Bank Name",
            titleTextStyle: _titleStyle,
            value: _dash(vendor.finalVendorBankName),
            removeExpanded: true,
          ),
          Row(
            spacing: 10,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _textField("Account Number", vendor.finalVendorAccountNumber),
              _textField("IFSC Code", vendor.finalVendorIfscCode),
            ],
          ),
          buildColumnTitleValue(
            title: "Cancelled Cheque",
            titleTextStyle: _titleStyle,
            value: vendor.finalVendorCancelledChequeUrl,
            removeExpanded: true,
            customValueWidget: CustomButton.documentOutline(
              isDisable: vendor.finalVendorCancelledChequeUrl.isEmpty,
              onPressed:
                  () => showFilePreviewDialog(
                    context,
                    vendor.finalVendorCancelledChequeUrl.split(","),
                    title: "Cancelled Cheque",
                  ),
            ),
          ),

          // PO details
          Divider(height: 1, color: AppColor.dividerColor),
          Text("PO Details", style: AppTextStyle.ts12SB(color: AppColor.grey)),
          Row(
            spacing: 10,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildColumnTitleValue(
                title: "PO Code",
                titleTextStyle: _titleStyle,
                value: vendor.poSystemGeneratedCode,
                customValueWidget: buildDocumentRow(
                  context: context,
                  docNumber: vendor.poSystemGeneratedCode,
                  url: vendor.purchaseOrderUrl,
                  title: "PO Document",
                ),
              ),
              _amountField("Total (₹)", vendor.poAmount),
            ],
          ),
          Row(
            spacing: 10,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _amountField("Paid (₹)", vendor.poPaidAmount),
              _amountField("Outstanding (₹)", vendor.poPendingAmount),
            ],
          ),

          // Invoice details
          Divider(height: 1, color: AppColor.dividerColor),
          Text(
            "Invoice Details",
            style: AppTextStyle.ts12SB(color: AppColor.grey),
          ),
          Row(
            spacing: 10,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _amountField("Total (₹)", vendor.totalInvoiceAmount),
              _amountField("Paid (₹)", vendor.totalAmountPaid),
            ],
          ),
          Row(
            spacing: 10,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _amountField("TDS Paid (₹)", vendor.totalTdsAmountPaid),
              _amountField("Outstanding (₹)", vendor.remainingInvoiceAmount),
            ],
          ),
          Row(
            spacing: 10,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _amountField("Credit Note (₹)", vendor.totalCreditNoteAmount),
              _amountField("Debit Note (₹)", vendor.totalDebitNoteAmount),
            ],
          ),
          Row(
            children: [
              _amountField("Retention (₹)", vendor.totalRetentionAmount),
            ],
          ),
        ],
      ),
    );
  }

  String _dash(String value) => value.isEmpty ? "-" : value;

  Widget _textField(String title, String value) {
    return buildColumnTitleValue(
      title: title,
      titleTextStyle: _titleStyle,
      value: _dash(value),
    );
  }

  Widget _amountField(String title, double value) {
    return buildColumnTitleValue(
      title: title,
      titleTextStyle: _titleStyle,
      value: value.toIndianCurrency(),
      valueTextStyle: AppTextStyle.ts14SB(),
    );
  }
}
