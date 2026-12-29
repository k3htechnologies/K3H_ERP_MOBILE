import 'package:k3h_erp_app/core/models/file_picker.model.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';

class InvoiceModel {
  int materialRequisitionInvoiceId;
  String uniquekey;
  int materialRequisitionId;
  int materialRequisitionGrnId;
  String invoiceNumber;
  DateTime? invoiceDate;
  String uploadInvoiceUrl;
  String performaInvoiceUrl;
  String measurementReportUrl;
  double invoiceAmount;
  DateTime? invoiceDueDate;
  String remarks;
  String invoiceStatus;
  String approvalStatus;
  int clientRegistrationId;
  double invoiceAmountPaidTillDate;
  double invoiceTdsPaidTillDate;
  String debitNoteNumber;
  DateTime? debitNoteDate;
  double debitNoteAmount;
  String debitNoteUrl;
  String creditNoteNumber;
  DateTime? creditNoteDate;
  double creditNoteAmount;
  String creditNoteUrl;
  double retentionAmount;
  int createdById;
  String createdBy;
  DateTime createdDate;
  int modifiedById;
  String modifiedBy;
  DateTime? modifiedDate;
  bool isApproval;
  String vendorId;
  String vendorName;
  String vendorCompanyName;
  String vendorMobileNumber;
  String vendorMobileNumberCountryCode;
  String vendorGstNumber;
  String poSystemGeneratedCode;
  int vendorBankListMasterId;
  String vendorBankName;
  String vendorAccountNumber;
  String vendorIfscCode;
  String vendorCancelledChequeUrl;
  MultiFilePickerModel? uploadInvoiceFile;
  MultiFilePickerModel? performaInvoiceFile;

  InvoiceModel({
    required this.materialRequisitionInvoiceId,
    required this.uniquekey,
    required this.materialRequisitionId,
    required this.materialRequisitionGrnId,
    required this.invoiceNumber,
    required this.invoiceDate,
    required this.uploadInvoiceUrl,
    required this.performaInvoiceUrl,
    required this.measurementReportUrl,
    required this.invoiceAmount,
    required this.invoiceDueDate,
    required this.remarks,
    required this.invoiceStatus,
    required this.approvalStatus,
    required this.clientRegistrationId,
    required this.invoiceAmountPaidTillDate,
    required this.invoiceTdsPaidTillDate,
    required this.debitNoteNumber,
    required this.debitNoteDate,
    required this.debitNoteAmount,
    required this.debitNoteUrl,
    required this.creditNoteNumber,
    required this.creditNoteDate,
    required this.creditNoteAmount,
    required this.creditNoteUrl,
    required this.retentionAmount,
    required this.createdById,
    required this.createdBy,
    required this.createdDate,
    required this.modifiedById,
    required this.modifiedBy,
    required this.modifiedDate,
    required this.isApproval,
    required this.vendorId,
    required this.vendorName,
    required this.vendorCompanyName,
    required this.vendorMobileNumber,
    required this.vendorMobileNumberCountryCode,
    required this.vendorGstNumber,
    required this.poSystemGeneratedCode,
    required this.vendorBankListMasterId,
    required this.vendorBankName,
    required this.vendorAccountNumber,
    required this.vendorIfscCode,
    required this.vendorCancelledChequeUrl,
    this.performaInvoiceFile,
    this.uploadInvoiceFile,
  });

  factory InvoiceModel.fromJson(Map<String, dynamic> json) => InvoiceModel(
    materialRequisitionInvoiceId: parseValue<int>(
      json,
      "MaterialRequisitionInvoiceId",
    ),
    uniquekey: parseValue<String>(json, "Uniquekey"),
    materialRequisitionId: parseValue<int>(json, "MaterialRequisitionId"),
    materialRequisitionGrnId: parseValue<int>(json, "MaterialRequisitionGRNId"),
    invoiceNumber: parseValue<String>(json, "InvoiceNumber"),
    invoiceDate:
        json["InvoiceDate"] == null
            ? null
            : parseValue<DateTime>(json, "InvoiceDate"),
    uploadInvoiceUrl: parseValue<String>(json, "UploadInvoiceURL"),
    performaInvoiceUrl: parseValue<String>(json, "PerformaInvoiceURL"),
    measurementReportUrl: parseValue<String>(json, "MeasurementReportURL"),
    invoiceAmount: parseValue<double>(json, "InvoiceAmount"),
    invoiceDueDate:
        json["InvoiceDueDate"] == null
            ? null
            : parseValue<DateTime>(json, "InvoiceDueDate"),
    remarks: parseValue<String>(json, "Remarks"),
    invoiceStatus: parseValue<String>(json, "InvoiceStatus"),
    approvalStatus: parseValue<String>(json, "ApprovalStatus"),
    clientRegistrationId: parseValue<int>(json, "ClientRegistrationId"),
    invoiceAmountPaidTillDate: parseValue<double>(
      json,
      "InvoiceAmountPaidTillDate",
    ),
    invoiceTdsPaidTillDate: parseValue<double>(json, "InvoiceTDSPaidTillDate"),
    debitNoteNumber: parseValue<String>(json, "DebitNoteNumber"),
    debitNoteDate:
        json["DebitNoteDate"] == null
            ? null
            : parseValue<DateTime>(json, "DebitNoteDate"),
    debitNoteAmount: parseValue<double>(json, "DebitNoteAmount"),
    debitNoteUrl: parseValue<String>(json, "DebitNoteURL"),
    creditNoteNumber: parseValue<String>(json, "CreditNoteNumber"),
    creditNoteDate:
        json["CreditNoteDate"] == null
            ? null
            : parseValue<DateTime>(json, "CreditNoteDate"),
    creditNoteAmount: parseValue<double>(json, "CreditNoteAmount"),
    creditNoteUrl: parseValue<String>(json, "CreditNoteURL"),
    retentionAmount: parseValue<double>(json, "RetentionAmount"),
    createdById: parseValue<int>(json, "CreatedById"),
    createdBy: parseValue<String>(json, "CreatedBy"),
    createdDate: parseValue<DateTime>(json, "CreatedDate"),
    modifiedById: parseValue<int>(json, "ModifiedById"),
    modifiedBy: parseValue<String>(json, "ModifiedBy"),
    modifiedDate:
        json["ModifiedDate"] == null
            ? null
            : parseValue<DateTime>(json, "ModifiedDate"),
    isApproval: parseValue<bool>(json, "IsApproval"),
    vendorId: parseValue<String>(json, "VendorId"),
    vendorName: parseValue<String>(json, "VendorName"),
    vendorCompanyName: parseValue<String>(json, "VendorCompanyName"),
    vendorMobileNumber: parseValue<String>(json, "VendorMobileNumber"),
    vendorMobileNumberCountryCode: parseValue<String>(
      json,
      "VendorMobileNumberCountryCode",
    ),
    vendorGstNumber: parseValue<String>(json, "VendorGSTNumber"),
    poSystemGeneratedCode: parseValue<String>(json, "POSystemGeneratedCode"),
    vendorBankListMasterId: parseValue<int>(json, "VendorBankListMasterId"),
    vendorBankName: parseValue<String>(json, "VendorBankName"),
    vendorAccountNumber: parseValue<String>(json, "VendorAccountNumber"),
    vendorIfscCode: parseValue<String>(json, "VendorIFSCCode"),
    vendorCancelledChequeUrl: parseValue<String>(
      json,
      "VendorCancelledChequeURL",
    ),
  );

  Map<String, dynamic> toJson() => {
    "MaterialRequisitionInvoiceId": materialRequisitionInvoiceId,
    "Uniquekey": uniquekey,
    "MaterialRequisitionId": materialRequisitionId,
    "MaterialRequisitionGRNId": materialRequisitionGrnId,
    "InvoiceNumber": invoiceNumber,
    "InvoiceDate": invoiceDate?.toIso8601String(),
    "UploadInvoiceURL": uploadInvoiceUrl,
    "PerformaInvoiceURL": performaInvoiceUrl,
    "MeasurementReportURL": measurementReportUrl,
    "InvoiceAmount": invoiceAmount,
    "InvoiceDueDate": invoiceDueDate?.toIso8601String(),
    "Remarks": remarks,
    "InvoiceStatus": invoiceStatus,
    "ApprovalStatus": approvalStatus,
    "ClientRegistrationId": clientRegistrationId,
    "InvoiceAmountPaidTillDate": invoiceAmountPaidTillDate,
    "InvoiceTDSPaidTillDate": invoiceTdsPaidTillDate,
    "DebitNoteNumber": debitNoteNumber,
    "DebitNoteDate": debitNoteDate?.toIso8601String(),
    "DebitNoteAmount": debitNoteAmount,
    "DebitNoteURL": debitNoteUrl,
    "CreditNoteNumber": creditNoteNumber,
    "CreditNoteDate": creditNoteDate?.toIso8601String(),
    "CreditNoteAmount": creditNoteAmount,
    "CreditNoteURL": creditNoteUrl,
    "RetentionAmount": retentionAmount,
    "CreatedById": createdById,
    "CreatedBy": createdBy,
    "CreatedDate": createdDate.toIso8601String(),
    "ModifiedById": modifiedById,
    "ModifiedBy": modifiedBy,
    "ModifiedDate": modifiedDate?.toIso8601String(),
    "IsApproval": isApproval,
    "VendorId": vendorId,
    "VendorName": vendorName,
    "VendorCompanyName": vendorCompanyName,
    "VendorMobileNumber": vendorMobileNumber,
    "VendorMobileNumberCountryCode": vendorMobileNumberCountryCode,
    "VendorGSTNumber": vendorGstNumber,
    "POSystemGeneratedCode": poSystemGeneratedCode,
    "VendorBankListMasterId": vendorBankListMasterId,
    "VendorBankName": vendorBankName,
    "VendorAccountNumber": vendorAccountNumber,
    "VendorIFSCCode": vendorIfscCode,
    "VendorCancelledChequeURL": vendorCancelledChequeUrl,
  };
}
