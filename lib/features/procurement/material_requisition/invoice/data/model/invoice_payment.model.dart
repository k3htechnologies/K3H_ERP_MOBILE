import 'package:k3h_erp_app/utils/functions/common_function.dart';

class MaterialRequisitionPaymentModel {
  int materialRequisitionPaymentId;
  String uniquekey;
  int materialRequisitionInvoiceId;
  int materialRequisitionId;
  String paymentMode;
  int bankListMasterId;
  String bankName;
  String accountNumber;
  String ifscCode;
  String paymentType;
  double amountPaid;
  double tdsAmount;
  String transactionNumber;
  String transactionReceiptUrl;
  bool isAdvance;
  int projectBankListMasterId;
  String projectBankName;
  String projectAccountNumber;
  String projectIfscCode;
  String projectNatureOfAccount;
  String projectAcType;
  int clientRegistrationId;
  int createdById;
  String createdBy;
  DateTime createdDate;
  int modifiedById;
  String modifiedBy;
  DateTime? modifiedDate;

  MaterialRequisitionPaymentModel({
    required this.materialRequisitionPaymentId,
    required this.uniquekey,
    required this.materialRequisitionInvoiceId,
    required this.materialRequisitionId,
    required this.paymentMode,
    required this.bankListMasterId,
    required this.bankName,
    required this.accountNumber,
    required this.ifscCode,
    required this.paymentType,
    required this.amountPaid,
    required this.tdsAmount,
    required this.transactionNumber,
    required this.transactionReceiptUrl,
    required this.isAdvance,
    required this.projectBankListMasterId,
    required this.projectBankName,
    required this.projectAccountNumber,
    required this.projectIfscCode,
    required this.projectNatureOfAccount,
    required this.projectAcType,
    required this.clientRegistrationId,
    required this.createdById,
    required this.createdBy,
    required this.createdDate,
    required this.modifiedById,
    required this.modifiedBy,
    this.modifiedDate,
  });

  factory MaterialRequisitionPaymentModel.fromJson(
    Map<String, dynamic> json,
  ) => MaterialRequisitionPaymentModel(
    materialRequisitionPaymentId: parseValue<int>(
      json,
      "MaterialRequisitionPaymentId",
    ),
    uniquekey: parseValue<String>(json, "Uniquekey"),
    materialRequisitionInvoiceId: parseValue<int>(
      json,
      "MaterialRequisitionInvoiceId",
    ),
    materialRequisitionId: parseValue<int>(json, "MaterialRequisitionId"),
    paymentMode: parseValue<String>(json, "PaymentMode"),
    bankListMasterId: parseValue<int>(json, "BankListMasterId"),
    bankName: parseValue<String>(json, "BankName"),
    accountNumber: parseValue<String>(json, "AccountNumber"),
    ifscCode: parseValue<String>(json, "IFSCCode"),
    paymentType: parseValue<String>(json, "PaymentType"),
    amountPaid: parseValue<double>(json, "AmountPaid"),
    tdsAmount: parseValue<double>(json, "TDSAmount"),
    transactionNumber: parseValue<String>(json, "TransactionNumber"),
    transactionReceiptUrl: parseValue<String>(json, "TransactionReceiptURL"),
    isAdvance: parseValue<bool>(json, "IsAdvance"),
    projectBankListMasterId: parseValue<int>(json, "ProjectBankListMasterId"),
    projectBankName: parseValue<String>(json, "ProjectBankName"),
    projectAccountNumber: parseValue<String>(json, "ProjectAccountNumber"),
    projectIfscCode: parseValue<String>(json, "ProjectIFSCCode"),
    projectNatureOfAccount: parseValue<String>(json, "ProjectNatureOfAccount"),
    projectAcType: parseValue<String>(json, "ProjectAcType"),
    clientRegistrationId: parseValue<int>(json, "ClientRegistrationId"),
    createdById: parseValue<int>(json, "CreatedById"),
    createdBy: parseValue<String>(json, "CreatedBy"),
    createdDate: parseValue<DateTime>(json, "CreatedDate"),
    modifiedById: parseValue<int>(json, "ModifiedById"),
    modifiedBy: parseValue<String>(json, "ModifiedBy"),
    modifiedDate:
        json["ModifiedDate"] == null
            ? null
            : parseValue<DateTime>(json, "ModifiedDate"),
  );

  Map<String, dynamic> toJson() => {
    "MaterialRequisitionPaymentId": materialRequisitionPaymentId,
    "Uniquekey": uniquekey,
    "MaterialRequisitionInvoiceId": materialRequisitionInvoiceId,
    "MaterialRequisitionId": materialRequisitionId,
    "PaymentMode": paymentMode,
    "BankListMasterId": bankListMasterId,
    "BankName": bankName,
    "AccountNumber": accountNumber,
    "IFSCCode": ifscCode,
    "PaymentType": paymentType,
    "AmountPaid": amountPaid,
    "TDSAmount": tdsAmount,
    "TransactionNumber": transactionNumber,
    "TransactionReceiptURL": transactionReceiptUrl,
    "IsAdvance": isAdvance,
    "ProjectBankListMasterId": projectBankListMasterId,
    "ProjectBankName": projectBankName,
    "ProjectAccountNumber": projectAccountNumber,
    "ProjectIFSCCode": projectIfscCode,
    "ProjectNatureOfAccount": projectNatureOfAccount,
    "ProjectAcType": projectAcType,
    "ClientRegistrationId": clientRegistrationId,
    "CreatedById": createdById,
    "CreatedBy": createdBy,
    "CreatedDate": createdDate.toIso8601String(),
    "ModifiedById": modifiedById,
    "ModifiedBy": modifiedBy,
    "ModifiedDate": modifiedDate?.toIso8601String(),
  };
}
