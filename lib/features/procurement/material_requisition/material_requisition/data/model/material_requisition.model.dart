import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';

class MaterialRequisitionModel {
  int materialRequisitionId;
  String uniquekey;
  String systemGeneratedCode;
  String materialRequisitionType;
  int projectId;
  String projectName;
  String projectLocation;
  String companyName;
  String companyGSTNumber;
  String companyPANNumber;
  String closeCompletionRemark;
  String attachmentsURL;
  String remarks;
  int clientRegistrationId;
  String materialRequisitionStatus;
  bool isSplit;
  bool isCopy;
  bool isRequisitionAction;
  bool isApproval;
  String approvalStatus;
  int createdById;
  String createdBy;
  DateTime createdDate;
  String department;
  int departmentMasterId;
  int modifiedById;
  String modifiedBy;
  DateTime? modifiedDate;
  double paidAmount;
  double tdsPaidAmount;
  double totalPoAmount;
  double totalInvoiceAmount;
  double totalInvoiceAdjustmentAmount;
  int totalInvoice;
  String purchaseOrderURL;
  List<MaterialRequisitionDetailModel> materialRequisitionDetailData;
  List<MaterialRequisitionInvoiceModel> materialRequisitionInvoiceData;
  MaterialRequisitionModel({
    required this.materialRequisitionId,
    required this.uniquekey,
    required this.systemGeneratedCode,
    required this.materialRequisitionType,
    required this.projectId,
    required this.projectName,
    required this.projectLocation,
    required this.companyName,
    required this.companyGSTNumber,
    required this.companyPANNumber,
    required this.closeCompletionRemark,
    required this.attachmentsURL,
    required this.remarks,
    required this.clientRegistrationId,
    required this.materialRequisitionStatus,
    required this.isSplit,
    required this.isCopy,
    required this.isRequisitionAction,
    required this.isApproval,
    required this.approvalStatus,
    required this.createdById,
    required this.createdBy,
    required this.createdDate,
    required this.department,
    required this.departmentMasterId,
    required this.modifiedById,
    required this.modifiedBy,
    required this.modifiedDate,
    required this.paidAmount,
    required this.tdsPaidAmount,
    required this.totalPoAmount,
    required this.totalInvoiceAmount,
    required this.totalInvoice,
    required this.purchaseOrderURL,
    required this.totalInvoiceAdjustmentAmount,
    required this.materialRequisitionDetailData,
    required this.materialRequisitionInvoiceData,
  });
  factory MaterialRequisitionModel.fromJson(Map<String, dynamic> json) {
    debugPrint(
      'DEPT KEYS: ${json.keys.where((k) => k.toString().toLowerCase().contains('depart')).map((k) => '$k=${json[k]}').toList()}',
    );
    return MaterialRequisitionModel(
      materialRequisitionId: parseValue<int>(json, "MaterialRequisitionId"),
      uniquekey: parseValue<String>(json, "Uniquekey"),
      systemGeneratedCode: parseValue<String>(json, "SystemGeneratedCode"),
      materialRequisitionType: parseValue<String>(
        json,
        "MaterialRequisitionType",
      ),
      projectId: parseValue<int>(json, "ProjectId"),
      projectName: parseValue<String>(json, "ProjectName"),
      projectLocation: parseValue<String>(json, "ProjectLocation"),
      companyName: parseValue<String>(json, "CompanyName"),
      companyGSTNumber: parseValue<String>(json, "CompanyGSTNumber"),
      companyPANNumber: parseValue<String>(json, "CompanyPANNumber"),
      closeCompletionRemark: parseValue<String>(json, "CloseCompletionRemark"),
      attachmentsURL: parseValue<String>(json, "AttachmentsURL"),
      remarks: parseValue<String>(json, "Remarks"),
      clientRegistrationId: parseValue<int>(json, "ClientRegistrationId"),
      materialRequisitionStatus: parseValue<String>(
        json,
        "MaterialRequisitionStatus",
      ),
      isSplit: parseValue<bool>(json, "IsSplit"),
      isCopy: parseValue<bool>(json, "IsCopy"),
      isRequisitionAction: parseValue<bool>(json, "IsRequisitionAction"),
      isApproval: parseValue<bool>(json, "IsApproval"),
      approvalStatus: parseValue<String>(json, "ApprovalStatus"),
      createdById: parseValue<int>(json, "CreatedById"),
      createdBy: parseValue<String>(json, "CreatedBy"),
      createdDate: parseValue<DateTime>(json, "CreatedDate"),
      department: parseValue<String>(json, "Department"),
      departmentMasterId: parseValue<int>(json, "DepartmentMasterId"),
      modifiedById: parseValue<int>(json, "ModifiedById"),
      modifiedBy: parseValue<String>(json, "ModifiedBy"),
      modifiedDate:
          json["ModifiedDate"] == null
              ? null
              : parseValue<DateTime>(json, "ModifiedDate"),
      paidAmount: parseValue<double>(json, "PaidAmount"),
      tdsPaidAmount: parseValue<double>(json, "TDSPaidAmount"),
      totalPoAmount: parseValue<double>(json, "TotalPoAmount"),
      totalInvoiceAmount: parseValue<double>(json, "TotalInvoiceAmount"),
      totalInvoice: parseValue<int>(json, "TotalInvoice"),
      purchaseOrderURL: parseValue<String>(json, "PurchaseOrderURL"),
      totalInvoiceAdjustmentAmount: parseValue<double>(
        json,
        "TotalInvoiceAdjustmentAmount",
      ),
      materialRequisitionDetailData:
          (json["MaterialRequisitionDetailData"] as List? ?? [])
              .map((e) => MaterialRequisitionDetailModel.fromJson(e))
              .toList(),
      materialRequisitionInvoiceData:
          (json["MaterialRequisitionInvoiceData"] as List? ?? [])
              .map((e) => MaterialRequisitionInvoiceModel.fromJson(e))
              .toList(),
    );
  }
  Map<String, dynamic> toJson() => {
    "MaterialRequisitionId": materialRequisitionId,
    "Uniquekey": uniquekey,
    "SystemGeneratedCode": systemGeneratedCode,
    "MaterialRequisitionType": materialRequisitionType,
    "ProjectId": projectId,
    "ProjectName": projectName,
    "ProjectLocation": projectLocation,
    "CompanyName": companyName,
    "CompanyGSTNumber": companyGSTNumber,
    "CompanyPANNumber": companyPANNumber,
    "CloseCompletionRemark": closeCompletionRemark,
    "AttachmentsURL": attachmentsURL,
    "Remarks": remarks,
    "ClientRegistrationId": clientRegistrationId,
    "MaterialRequisitionStatus": materialRequisitionStatus,
    "IsSplit": isSplit,
    "IsCopy": isCopy,
    "IsRequisitionAction": isRequisitionAction,
    "IsApproval": isApproval,
    "ApprovalStatus": approvalStatus,
    "CreatedById": createdById,
    "CreatedBy": createdBy,
    "CreatedDate": createdDate.toIso8601String(),
    "Department": department,
    "DepartmentMasterId": departmentMasterId,
    "ModifiedById": modifiedById,
    "ModifiedBy": modifiedBy,
    "ModifiedDate": modifiedDate?.toIso8601String(),
    "PaidAmount": paidAmount,
    "TDSPaidAmount": tdsPaidAmount,
    "TotalPoAmount": totalPoAmount,
    "TotalInvoiceAmount": totalInvoiceAmount,
    "TotalInvoice": totalInvoice,
    "PurchaseOrderURL": purchaseOrderURL,
    "TotalInvoiceAdjustmentAmount": totalInvoiceAdjustmentAmount,
    "MaterialRequisitionDetailData":
        materialRequisitionDetailData.map((e) => e.toJson()).toList(),
    "MaterialRequisitionInvoiceData":
        materialRequisitionInvoiceData.map((e) => e.toJson()).toList(),
  };
}

class MaterialRequisitionDetailModel {
  int materialRequisitionDetailId;
  String uniquekey;
  int materialMasterId;
  String materialCode;
  String materialName;
  String subMaterialName;
  int subMaterialMasterId;
  double materialQuantity;
  int uomMasterId;
  String uomCode;
  String uom;
  DateTime requiredDate;
  String materialRequisitionType;
  int levelId1;
  String level1Name;
  int levelId2;
  String level2Name;
  int levelId3;
  String level3Name;
  int levelId4;
  String level4Name;
  String level4SubMaterialUomCode;
  String level4SubMaterialUom;
  double materialReceivedQuantityTillDate;
  String approvalStatus;
  String vendorSystemGeneratedCode;
  String vendorCompanyName;
  String vendorName;
  int vendorId;
  double amount;
  String poSystemGeneratedCode;
  String purchaseOrderURL;
  String supportingDocumentURL;
  int materialRequisitionPurchaseOrderId;
  String purchaseOrderCreatedBy;
  DateTime? purchaseOrderCreatedDate;
  String remark;
  int createdById;
  String createdBy;
  DateTime createdDate;
  int modifiedById;
  String modifiedBy;
  DateTime? modifiedDate;
  double totalVendorServicesExtraCharges;
  MaterialRequisitionDetailModel({
    required this.materialRequisitionDetailId,
    required this.uniquekey,
    required this.materialMasterId,
    required this.materialCode,
    required this.materialName,
    required this.subMaterialName,
    required this.subMaterialMasterId,
    required this.materialQuantity,
    required this.uomMasterId,
    required this.uomCode,
    required this.uom,
    required this.requiredDate,
    required this.materialRequisitionType,
    required this.levelId1,
    required this.level1Name,
    required this.levelId2,
    required this.level2Name,
    required this.levelId3,
    required this.level3Name,
    required this.levelId4,
    required this.level4Name,
    required this.level4SubMaterialUomCode,
    required this.level4SubMaterialUom,
    required this.materialReceivedQuantityTillDate,
    required this.approvalStatus,
    required this.vendorSystemGeneratedCode,
    required this.vendorCompanyName,
    required this.vendorName,
    required this.vendorId,
    required this.amount,
    required this.poSystemGeneratedCode,
    required this.purchaseOrderURL,
    required this.supportingDocumentURL,
    required this.materialRequisitionPurchaseOrderId,
    required this.purchaseOrderCreatedBy,
    required this.purchaseOrderCreatedDate,
    required this.remark,
    required this.createdById,
    required this.createdBy,
    required this.createdDate,
    required this.modifiedById,
    required this.modifiedBy,
    required this.totalVendorServicesExtraCharges,
    this.modifiedDate,
  });
  factory MaterialRequisitionDetailModel.fromJson(
    Map<String, dynamic> json,
  ) => MaterialRequisitionDetailModel(
    materialRequisitionDetailId: parseValue<int>(
      json,
      "MaterialRequisitionDetailId",
    ),
    uniquekey: parseValue<String>(json, "Uniquekey"),
    materialMasterId: parseValue<int>(json, "MaterialMasterId"),
    materialCode: parseValue<String>(json, "MaterialCode"),
    materialName: parseValue<String>(json, "MaterialName"),
    subMaterialName: parseValue<String>(json, "SubMaterialName"),
    subMaterialMasterId: parseValue<int>(json, "SubMaterialMasterId"),
    materialQuantity: parseValue<double>(json, "MaterialQuantity"),
    uomMasterId: parseValue<int>(json, "UomMasterId"),
    uomCode: parseValue<String>(json, "UomCode"),
    uom: parseValue<String>(json, "Uom"),
    requiredDate: parseValue<DateTime>(json, "RequiredDate"),
    materialRequisitionType: parseValue<String>(
      json,
      "MaterialRequisitionType",
    ),
    levelId1: parseValue<int>(json, "LevelId1"),
    level1Name: parseValue<String>(json, "Level1Name"),
    levelId2: parseValue<int>(json, "LevelId2"),
    level2Name: parseValue<String>(json, "Level2Name"),
    levelId3: parseValue<int>(json, "LevelId3"),
    level3Name: parseValue<String>(json, "Level3Name"),
    levelId4: parseValue<int>(json, "LevelId4"),
    level4Name: parseValue<String>(json, "Level4Name"),
    level4SubMaterialUomCode: parseValue<String>(
      json,
      "Level4SubMaterialUomCode",
    ),
    level4SubMaterialUom: parseValue<String>(json, "Level4SubMaterialUom"),
    materialReceivedQuantityTillDate: parseValue<double>(
      json,
      "MaterialReceivedQuantityTillDate",
    ),
    approvalStatus: parseValue<String>(json, "ApprovalStatus"),
    vendorSystemGeneratedCode: parseValue<String>(
      json,
      "VendorSystemGeneratedCode",
    ),
    vendorCompanyName: parseValue<String>(json, "VendorCompanyName"),
    vendorName: parseValue<String>(json, "VendorName"),
    vendorId: parseValue<int>(json, "VendorId"),
    amount: parseValue<double>(json, "Amount"),
    poSystemGeneratedCode: parseValue<String>(json, "POSystemGeneratedCode"),
    purchaseOrderURL: parseValue<String>(json, "PurchaseOrderURL"),
    supportingDocumentURL: parseValue<String>(json, "SupportingDocumentURL"),
    materialRequisitionPurchaseOrderId: parseValue<int>(
      json,
      "MaterialRequisitionPurchaseOrderId",
    ),
    purchaseOrderCreatedBy: parseValue<String>(json, "PurchaseOrderCreatedBy"),
    purchaseOrderCreatedDate:
        json["PurchaseOrderCreatedDate"] == null
            ? null
            : DateFormat(
              "MM/dd/yyyy HH:mm:ss",
            ).parse(json["PurchaseOrderCreatedDate"]),
    remark: parseValue<String>(json, "Remark"),
    totalVendorServicesExtraCharges: parseValue<double>(
      json,
      "TotalVendorServicesExtraCharges",
    ),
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
    "MaterialRequisitionDetailId": materialRequisitionDetailId,
    "Uniquekey": uniquekey,
    "MaterialMasterId": materialMasterId,
    "MaterialCode": materialCode,
    "MaterialName": materialName,
    "SubMaterialName": subMaterialName,
    "SubMaterialMasterId": subMaterialMasterId,
    "MaterialQuantity": materialQuantity,
    "UomMasterId": uomMasterId,
    "UomCode": uomCode,
    "Uom": uom,
    "RequiredDate": requiredDate.toIso8601String(),
    "MaterialRequisitionType": materialRequisitionType,
    "LevelId1": levelId1,
    "Level1Name": level1Name,
    "LevelId2": levelId2,
    "Level2Name": level2Name,
    "LevelId3": levelId3,
    "Level3Name": level3Name,
    "LevelId4": levelId4,
    "Level4Name": level4Name,
    "Level4SubMaterialUomCode": level4SubMaterialUomCode,
    "Level4SubMaterialUom": level4SubMaterialUom,
    "MaterialReceivedQuantityTillDate": materialReceivedQuantityTillDate,
    "ApprovalStatus": approvalStatus,
    "VendorSystemGeneratedCode": vendorSystemGeneratedCode,
    "VendorCompanyName": vendorCompanyName,
    "VendorName": vendorName,
    "VendorId": vendorId,
    "Amount": amount,
    "POSystemGeneratedCode": poSystemGeneratedCode,
    "PurchaseOrderURL": purchaseOrderURL,
    "SupportingDocumentURL": supportingDocumentURL,
    "MaterialRequisitionPurchaseOrderId": materialRequisitionPurchaseOrderId,
    "PurchaseOrderCreatedBy": purchaseOrderCreatedBy,
    "PurchaseOrderCreatedDate": purchaseOrderCreatedDate?.toIso8601String(),
    "Remark": remark,
    "TotalVendorServicesExtraCharges": totalVendorServicesExtraCharges,
    "CreatedById": createdById,
    "CreatedBy": createdBy,
    "CreatedDate": createdDate.toIso8601String(),
    "ModifiedById": modifiedById,
    "ModifiedBy": modifiedBy,
    "ModifiedDate": modifiedDate?.toIso8601String(),
  };
  Map<String, dynamic> toJsonPayload() => {
    'MaterialRequisitionDetailId': materialRequisitionDetailId,
    'MaterialMasterId': materialMasterId,
    'MaterialName': materialName,
    'SubMaterialName': subMaterialName,
    'SubMaterialMasterId': subMaterialMasterId,
    'UomMasterId': uomMasterId,
    'UomCode': uomCode,
    'LevelId1': levelId1,
    'Level1Name': level1Name.isEmpty ? null : level1Name,
    'LevelId2': levelId2,
    'Level2Name': level2Name.isEmpty ? null : level2Name,
    'LevelId3': levelId3,
    'Level3Name': level3Name.isEmpty ? null : level3Name,
    'LevelId4': levelId4,
    'Level4Name': level4Name.isEmpty ? null : level4Name,
    'Level4SubMaterialUomCode':
        level4SubMaterialUomCode.isEmpty ? null : level4SubMaterialUomCode,
    'Level4SubMaterialUom':
        level4SubMaterialUom.isEmpty ? null : level4SubMaterialUom,
    'MaterialQuantity': materialQuantity,
    'RequiredDate': formatDateTimeForApi(requiredDate),
    'MaterialRequisitionType': materialRequisitionType,
    'Remark': remark,
  };
}

class MaterialRequisitionInvoiceModel {
  int materialRequisitionInvoiceId;
  String? uniquekey;
  int materialRequisitionId;
  int projectId;
  String invoiceNumber;
  DateTime? invoiceDate;
  String uploadInvoiceURL;
  String performaInvoiceURL;
  String measurementReportURL;
  String removeUploadInvoiceURL;
  String removePerformaInvoiceURL;
  String removeMeasurementReportURL;
  double invoiceAmount;
  double invoiceAmountPaidTillDate;
  double invoiceTDSPaidTillDate;
  DateTime? invoiceDueDate;
  String? remarks;
  String invoiceStatus;
  int materialRequisitionGRNId;
  bool isApproval;
  String debitNoteNumber;
  DateTime? debitNoteDate;
  double debitNoteAmount;
  String debitNoteURL;
  String creditNoteNumber;
  DateTime? creditNoteDate;
  double creditNoteAmount;
  String creditNoteURL;
  double retentionAmount;
  String vendorId;
  String vendorName;
  String vendorCompanyName;
  String vendorMobileNumber;
  String vendorMobileNumberCountryCode;
  String vendorGSTNumber;
  String poSystemGeneratedCode;
  int clientRegistrationId;
  int createdById;
  String createdBy;
  DateTime createdDate;
  int modifiedById;
  String modifiedBy;
  DateTime? modifiedDate;
  MaterialRequisitionInvoiceModel({
    required this.materialRequisitionInvoiceId,
    required this.uniquekey,
    required this.projectId,
    required this.materialRequisitionId,
    required this.invoiceNumber,
    required this.invoiceDate,
    required this.uploadInvoiceURL,
    required this.removeUploadInvoiceURL,
    required this.performaInvoiceURL,
    required this.removePerformaInvoiceURL,
    required this.measurementReportURL,
    required this.removeMeasurementReportURL,
    required this.invoiceAmount,
    required this.invoiceAmountPaidTillDate,
    required this.invoiceTDSPaidTillDate,
    required this.invoiceDueDate,
    required this.remarks,
    required this.invoiceStatus,
    required this.materialRequisitionGRNId,
    required this.isApproval,
    required this.debitNoteNumber,
    required this.debitNoteDate,
    required this.debitNoteAmount,
    required this.debitNoteURL,
    required this.creditNoteNumber,
    required this.creditNoteDate,
    required this.creditNoteAmount,
    required this.creditNoteURL,
    required this.retentionAmount,
    required this.vendorId,
    required this.vendorName,
    required this.vendorCompanyName,
    required this.vendorMobileNumber,
    required this.vendorMobileNumberCountryCode,
    required this.vendorGSTNumber,
    required this.poSystemGeneratedCode,
    required this.clientRegistrationId,
    required this.createdById,
    required this.createdBy,
    required this.createdDate,
    required this.modifiedById,
    required this.modifiedBy,
    required this.modifiedDate,
  });
  factory MaterialRequisitionInvoiceModel.fromJson(
    Map<String, dynamic> json,
  ) => MaterialRequisitionInvoiceModel(
    materialRequisitionInvoiceId: parseValue<int>(
      json,
      "MaterialRequisitionInvoiceId",
    ),
    uniquekey: parseValue<String>(json, "Uniquekey"),
    projectId: parseValue<int>(json, "ProjectId"),
    materialRequisitionId: parseValue<int>(json, "MaterialRequisitionId"),
    invoiceNumber: parseValue<String>(json, "InvoiceNumber"),
    invoiceDate:
        json["InvoiceDate"] == null
            ? null
            : parseValue<DateTime>(json, "InvoiceDate"),
    uploadInvoiceURL: parseValue<String>(json, "UploadInvoiceURL"),
    performaInvoiceURL: parseValue<String>(json, "PerformaInvoiceURL"),
    measurementReportURL: parseValue<String>(json, "MeasurementReportURL"),
    removeUploadInvoiceURL: parseValue<String>(json, "RemoveUploadInvoiceURL"),
    removePerformaInvoiceURL: parseValue<String>(
      json,
      "RemovePerformaInvoiceURL",
    ),
    removeMeasurementReportURL: parseValue<String>(
      json,
      "RemoveMeasurementReportURL",
    ),
    invoiceAmount: parseValue<double>(json, "InvoiceAmount"),
    invoiceAmountPaidTillDate: parseValue<double>(
      json,
      "InvoiceAmountPaidTillDate",
    ),
    invoiceTDSPaidTillDate: parseValue<double>(json, "InvoiceTDSPaidTillDate"),
    invoiceDueDate:
        json["InvoiceDueDate"] == null
            ? null
            : parseValue<DateTime>(json, "InvoiceDueDate"),
    remarks: parseValue<String>(json, "Remarks"),
    invoiceStatus: parseValue<String>(json, "ApprovalStatus"),
    materialRequisitionGRNId: parseValue<int>(json, "MaterialRequisitionGRNId"),
    isApproval: parseValue<bool>(json, "IsApproval"),
    debitNoteNumber: parseValue<String>(json, "DebitNoteNumber"),
    debitNoteDate:
        json["DebitNoteDate"] == null
            ? null
            : parseValue<DateTime>(json, "DebitNoteDate"),
    debitNoteAmount: parseValue<double>(json, "DebitNoteAmount"),
    debitNoteURL: parseValue<String>(json, "DebitNoteURL"),
    creditNoteNumber: parseValue<String>(json, "CreditNoteNumber"),
    creditNoteDate:
        json["CreditNoteDate"] == null
            ? null
            : parseValue<DateTime>(json, "CreditNoteDate"),
    creditNoteAmount: parseValue<double>(json, "CreditNoteAmount"),
    creditNoteURL: parseValue<String>(json, "CreditNoteURL"),
    retentionAmount: parseValue<double>(json, "RetentionAmount"),
    vendorId: parseValue<String>(json, "VendorId"),
    vendorName: parseValue<String>(json, "VendorName"),
    vendorCompanyName: parseValue<String>(json, "VendorCompanyName"),
    vendorMobileNumber: parseValue<String>(json, "VendorMobileNumber"),
    vendorMobileNumberCountryCode: parseValue<String>(
      json,
      "VendorMobileNumberCountryCode",
    ),
    vendorGSTNumber: parseValue<String>(json, "VendorGSTNumber"),
    poSystemGeneratedCode: parseValue<String>(json, "POSystemGeneratedCode"),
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
    "MaterialRequisitionInvoiceId": materialRequisitionInvoiceId,
    "Uniquekey": uniquekey,
    "ProjectId": projectId,
    "MaterialRequisitionId": materialRequisitionId,
    "InvoiceNumber": invoiceNumber,
    "InvoiceDate": invoiceDate?.toIso8601String(),
    "UploadInvoiceURL": uploadInvoiceURL,
    "PerformaInvoiceURL": performaInvoiceURL,
    "MeasurementReportURL": measurementReportURL,
    "RemoveUploadInvoiceURL": removeUploadInvoiceURL,
    "RemovePerformaInvoiceURL": removePerformaInvoiceURL,
    "RemoveMeasurementReportURL": removeMeasurementReportURL,
    "InvoiceAmount": invoiceAmount,
    "InvoiceAmountPaidTillDate": invoiceAmountPaidTillDate,
    "InvoiceTDSPaidTillDate": invoiceTDSPaidTillDate,
    "InvoiceDueDate": invoiceDueDate?.toIso8601String(),
    "Remarks": remarks,
    "ApprovalStatus": invoiceStatus,
    "MaterialRequisitionGRNId": materialRequisitionGRNId,
    "IsApproval": isApproval,
    "DebitNoteNumber": debitNoteNumber,
    "DebitNoteDate": debitNoteDate?.toIso8601String(),
    "DebitNoteAmount": debitNoteAmount,
    "DebitNoteURL": debitNoteURL,
    "CreditNoteNumber": creditNoteNumber,
    "CreditNoteDate": creditNoteDate?.toIso8601String(),
    "CreditNoteAmount": creditNoteAmount,
    "CreditNoteURL": creditNoteURL,
    "RetentionAmount": retentionAmount,
    "VendorId": vendorId,
    "VendorName": vendorName,
    "VendorCompanyName": vendorCompanyName,
    "VendorMobileNumber": vendorMobileNumber,
    "VendorMobileNumberCountryCode": vendorMobileNumberCountryCode,
    "VendorGSTNumber": vendorGSTNumber,
    "POSystemGeneratedCode": poSystemGeneratedCode,
    "ClientRegistrationId": clientRegistrationId,
    "CreatedById": createdById,
    "CreatedBy": createdBy,
    "CreatedDate": createdDate.toIso8601String(),
    "ModifiedById": modifiedById,
    "ModifiedBy": modifiedBy,
    "ModifiedDate": modifiedDate?.toIso8601String(),
  };
}
