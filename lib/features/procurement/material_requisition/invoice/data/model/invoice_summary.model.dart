import 'package:k3h_erp_app/utils/functions/common_function.dart';

class InvoiceSummaryModel {
  int materialRequisitionId;
  double totalInvoiceAmount;
  double totalAmountPaid;
  double totalTdsAmountPaid;
  double remainingInvoiceAmount;
  double poAmount;
  double poPaidAmount;
  double poPendingAmount;
  double totalCreditNoteAmount;
  double totalDebitNoteAmount;
  double totalRetentionAmount;
  int vendorId;
  String finalVendor;
  String finalVendorCompanyName;
  String finalVendorMobileNumber;
  String finalVendorMobileNumberCountryCode;
  String finalVendorGstNumber;
  String finalVendorBankName;
  String finalVendorAccountNumber;
  String finalVendorIfscCode;
  String finalVendorCancelledChequeUrl;
  String purchaseOrderUrl;
  String poSystemGeneratedCode;

  InvoiceSummaryModel({
    required this.materialRequisitionId,
    required this.totalInvoiceAmount,
    required this.totalAmountPaid,
    required this.totalTdsAmountPaid,
    required this.remainingInvoiceAmount,
    required this.poAmount,
    required this.poPaidAmount,
    required this.poPendingAmount,
    required this.totalCreditNoteAmount,
    required this.totalDebitNoteAmount,
    required this.totalRetentionAmount,
    required this.vendorId,
    required this.finalVendor,
    required this.finalVendorCompanyName,
    required this.finalVendorMobileNumber,
    required this.finalVendorMobileNumberCountryCode,
    required this.finalVendorGstNumber,
    required this.finalVendorBankName,
    required this.finalVendorAccountNumber,
    required this.finalVendorIfscCode,
    required this.finalVendorCancelledChequeUrl,
    required this.purchaseOrderUrl,
    required this.poSystemGeneratedCode,
  });

  factory InvoiceSummaryModel.fromJson(
    Map<String, dynamic> json,
  ) => InvoiceSummaryModel(
    materialRequisitionId: parseValue<int>(json, "MaterialRequisitionId"),
    totalInvoiceAmount: parseValue<double>(json, "TotalInvoiceAmount"),
    totalAmountPaid: parseValue<double>(json, "TotalAmountPaid"),
    totalTdsAmountPaid: parseValue<double>(json, "TotalTDSAmountPaid"),
    remainingInvoiceAmount: parseValue<double>(json, "RemainingInvoiceAmount"),
    poAmount: parseValue<double>(json, "POAmount"),
    poPaidAmount: parseValue<double>(json, "POPaidAmount"),
    poPendingAmount: parseValue<double>(json, "POPendingAmount"),
    totalCreditNoteAmount: parseValue<double>(json, "TotalCreditNoteAmount"),
    totalDebitNoteAmount: parseValue<double>(json, "TotalDebitNoteAmount"),
    totalRetentionAmount: parseValue<double>(json, "TotalRetentionAmount"),
    vendorId: parseValue<int>(json, "VendorId"),
    finalVendor: parseValue<String>(json, "FinalVendor"),
    finalVendorCompanyName: parseValue<String>(json, "FinalVendorCompanyName"),
    finalVendorMobileNumber: parseValue<String>(
      json,
      "FinalVendorMobileNumber",
    ),
    finalVendorMobileNumberCountryCode: parseValue<String>(
      json,
      "FinalVendorMobileNumberCountryCode",
    ),
    finalVendorGstNumber: parseValue<String>(json, "FinalVendorGSTNumber"),
    finalVendorBankName: parseValue<String>(json, "FinalVendorBankName"),
    finalVendorAccountNumber: parseValue<String>(
      json,
      "FinalVendorAccountNumber",
    ),
    finalVendorIfscCode: parseValue<String>(json, "FinalVendorIFSCCode"),
    finalVendorCancelledChequeUrl: parseValue<String>(
      json,
      "FinalVendorCancelledChequeURL",
    ),
    purchaseOrderUrl: parseValue<String>(json, "PurchaseOrderURL"),
    poSystemGeneratedCode: parseValue<String>(json, "POSystemGeneratedCode"),
  );

  Map<String, dynamic> toJson() => {
    "MaterialRequisitionId": materialRequisitionId,
    "TotalInvoiceAmount": totalInvoiceAmount,
    "TotalAmountPaid": totalAmountPaid,
    "TotalTDSAmountPaid": totalTdsAmountPaid,
    "RemainingInvoiceAmount": remainingInvoiceAmount,
    "POAmount": poAmount,
    "POPaidAmount": poPaidAmount,
    "POPendingAmount": poPendingAmount,
    "TotalCreditNoteAmount": totalCreditNoteAmount,
    "TotalDebitNoteAmount": totalDebitNoteAmount,
    "TotalRetentionAmount": totalRetentionAmount,
    "VendorId": vendorId,
    "FinalVendor": finalVendor,
    "FinalVendorCompanyName": finalVendorCompanyName,
    "FinalVendorMobileNumber": finalVendorMobileNumber,
    "FinalVendorMobileNumberCountryCode": finalVendorMobileNumberCountryCode,
    "FinalVendorGSTNumber": finalVendorGstNumber,
    "FinalVendorBankName": finalVendorBankName,
    "FinalVendorAccountNumber": finalVendorAccountNumber,
    "FinalVendorIFSCCode": finalVendorIfscCode,
    "FinalVendorCancelledChequeURL": finalVendorCancelledChequeUrl,
    "PurchaseOrderURL": purchaseOrderUrl,
    "POSystemGeneratedCode": poSystemGeneratedCode,
  };
}
