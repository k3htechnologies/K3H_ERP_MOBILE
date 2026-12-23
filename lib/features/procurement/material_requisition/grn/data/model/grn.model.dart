import 'package:k3h_erp_app/utils/functions/common_function.dart';

class GRNModel {
  int materialRequisitionGrnId;
  String uniquekey;
  int projectId;
  int materialRequisitionId;
  String systemGeneratedCode;
  String challanNumber;
  String vehicleNumber;
  String uploadChallanUrl;
  String proofOfDocumentUrl;
  String remarks;
  int vendorId;
  String vendorName;
  String poSystemGeneratedCode;
  String companyName;
  int clientRegistrationId;
  bool? isInvoiceCreated;
  bool? isInvoicePaymentCompleted;
  String approvalStatus;
  int createdById;
  String createdBy;
  DateTime createdDate;
  int modifiedById;
  String modifiedBy;
  DateTime? modifiedDate;
  List<MaterialRequisitionDetailGrnDatum> materialRequisitionDetailGrnData;
  GRNModel({
    required this.materialRequisitionGrnId,
    required this.uniquekey,
    required this.projectId,
    required this.materialRequisitionId,
    required this.systemGeneratedCode,
    required this.challanNumber,
    required this.vehicleNumber,
    required this.uploadChallanUrl,
    required this.proofOfDocumentUrl,
    required this.remarks,
    required this.vendorId,
    required this.vendorName,
    required this.poSystemGeneratedCode,
    required this.companyName,
    required this.clientRegistrationId,
    required this.isInvoiceCreated,
    required this.isInvoicePaymentCompleted,
    required this.approvalStatus,
    required this.createdById,
    required this.createdBy,
    required this.createdDate,
    required this.modifiedById,
    required this.modifiedBy,
    required this.modifiedDate,
    required this.materialRequisitionDetailGrnData,
  });
  factory GRNModel.fromJson(Map<String, dynamic> json) => GRNModel(
    materialRequisitionGrnId: parseValue<int>(json, "MaterialRequisitionGRNId"),
    uniquekey: parseValue<String>(json, "Uniquekey"),
    projectId: parseValue<int>(json, "ProjectId"),
    materialRequisitionId: parseValue<int>(json, "MaterialRequisitionId"),
    systemGeneratedCode: parseValue<String>(json, "SystemGeneratedCode"),
    challanNumber: parseValue<String>(json, "ChallanNumber"),
    vehicleNumber: parseValue<String>(json, "VehicleNumber"),
    uploadChallanUrl: parseValue<String>(json, "UploadChallanURL"),
    proofOfDocumentUrl: parseValue<String>(json, "ProofOfDocumentURL"),
    remarks: parseValue<String>(json, "Remarks"),
    vendorId: parseValue<int>(json, "VendorId"),
    vendorName: parseValue<String>(json, "VendorName"),
    poSystemGeneratedCode: parseValue<String>(json, "POSystemGeneratedCode"),
    companyName: parseValue<String>(json, "CompanyName"),
    clientRegistrationId: parseValue<int>(json, "ClientRegistrationId"),
    isInvoiceCreated: parseValue<bool>(json, "IsInvoiceCreated"),
    isInvoicePaymentCompleted: parseValue<bool>(
      json,
      "IsInvoicePaymentCompleted",
    ),
    approvalStatus: parseValue<String>(json, "ApprovalStatus"),
    createdById: parseValue<int>(json, "CreatedById"),
    createdBy: parseValue<String>(json, "CreatedBy"),
    createdDate: parseValue<DateTime>(json, "CreatedDate"),
    modifiedById: parseValue<int>(json, "ModifiedById"),
    modifiedBy: parseValue<String>(json, "ModifiedBy"),
    modifiedDate:
        json["ModifiedDate"] == null
            ? null
            : DateTime.parse(json["ModifiedDate"]),
    materialRequisitionDetailGrnData:
        json["MaterialRequisitionDetailGRNData"] == null
            ? []
            : List<MaterialRequisitionDetailGrnDatum>.from(
              json["MaterialRequisitionDetailGRNData"].map(
                (x) => MaterialRequisitionDetailGrnDatum.fromJson(x),
              ),
            ),
  );
  Map<String, dynamic> toJson() => {
    "MaterialRequisitionGRNId": materialRequisitionGrnId,
    "Uniquekey": uniquekey,
    "ProjectId": projectId,
    "MaterialRequisitionId": materialRequisitionId,
    "SystemGeneratedCode": systemGeneratedCode,
    "ChallanNumber": challanNumber,
    "VehicleNumber": vehicleNumber,
    "UploadChallanURL": uploadChallanUrl,
    "ProofOfDocumentURL": proofOfDocumentUrl,
    "Remarks": remarks,
    "VendorId": vendorId,
    "VendorName": vendorName,
    "POSystemGeneratedCode": poSystemGeneratedCode,
    "CompanyName": companyName,
    "ClientRegistrationId": clientRegistrationId,
    "IsInvoiceCreated": isInvoiceCreated,
    "IsInvoicePaymentCompleted": isInvoicePaymentCompleted,
    "ApprovalStatus": approvalStatus,
    "CreatedById": createdById,
    "CreatedBy": createdBy,
    "CreatedDate": createdDate.toIso8601String(),
    "ModifiedById": modifiedById,
    "ModifiedBy": modifiedBy,
    "ModifiedDate": modifiedDate?.toIso8601String(),
    "MaterialRequisitionDetailGRNData":
        materialRequisitionDetailGrnData.map((x) => x.toJson()).toList(),
  };
}

class MaterialRequisitionDetailGrnDatum {
  int materialRequisitionDetailGrnId;
  String uniquekey;
  int materialRequisitionGrnId;
  int materialRequisitionDetailId;
  String materialName;
  String subMaterialName;
  double materialQuantity;
  String uomCode;
  String uom;
  String qualityAnalysisRemarks;
  DateTime requiredDate;
  double totalReceivedMaterialQuantity;
  double totalReceivedQuantityByRequisition;
  String materialRequisitionType;
  int levelId1;
  String level1Name;
  int levelId2;
  String level2Name;
  int levelId3;
  String level3Name;
  int levelId4;
  String level4Name;
  String? level4SubMaterialUomCode;
  String? level4SubMaterialUom;
  int createdById;
  String createdBy;
  DateTime createdDate;
  int modifiedById;
  String modifiedBy;
  DateTime? modifiedDate;
  String vendorCompanyName;
  String vendorName;
  int vendorId;
  int materialRequisitionPurchaseOrderId;
  String poSystemGeneratedCode;
  String purchaseOrderUrl;
  String purchaseOrderCreatedBy;
  String purchaseOrderCreatedDate;
  MaterialRequisitionDetailGrnDatum({
    required this.materialRequisitionDetailGrnId,
    required this.uniquekey,
    required this.materialRequisitionGrnId,
    required this.materialRequisitionDetailId,
    required this.materialName,
    required this.subMaterialName,
    required this.materialQuantity,
    required this.uomCode,
    required this.uom,
    required this.qualityAnalysisRemarks,
    required this.requiredDate,
    required this.totalReceivedMaterialQuantity,
    required this.totalReceivedQuantityByRequisition,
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
    required this.createdById,
    required this.createdBy,
    required this.createdDate,
    required this.modifiedById,
    required this.modifiedBy,
    required this.modifiedDate,
    required this.vendorCompanyName,
    required this.vendorName,
    required this.vendorId,
    required this.materialRequisitionPurchaseOrderId,
    required this.poSystemGeneratedCode,
    required this.purchaseOrderUrl,
    required this.purchaseOrderCreatedBy,
    required this.purchaseOrderCreatedDate,
  });
  factory MaterialRequisitionDetailGrnDatum.fromJson(
    Map<String, dynamic> json,
  ) => MaterialRequisitionDetailGrnDatum(
    materialRequisitionDetailGrnId: parseValue<int>(
      json,
      "MaterialRequisitionDetailGRNId",
    ),
    uniquekey: parseValue<String>(json, "Uniquekey"),
    materialRequisitionGrnId: parseValue<int>(json, "MaterialRequisitionGRNId"),
    materialRequisitionDetailId: parseValue<int>(
      json,
      "MaterialRequisitionDetailId",
    ),
    materialName: parseValue<String>(json, "MaterialName"),
    subMaterialName: parseValue<String>(json, "SubMaterialName"),
    materialQuantity: parseValue<double>(json, "MaterialQuantity"),
    uomCode: parseValue<String>(json, "UomCode"),
    uom: parseValue<String>(json, "Uom"),
    qualityAnalysisRemarks: parseValue<String>(json, "QualityAnalystRemark"),
    requiredDate: parseValue<DateTime>(json, "RequiredDate"),
    totalReceivedMaterialQuantity: parseValue<double>(
      json,
      "TotalReceivedMaterialQuantity",
    ),
    totalReceivedQuantityByRequisition: parseValue<double>(
      json,
      "TotalReceivedQuantityByRequisition",
    ),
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
    level4SubMaterialUomCode: json["Level4SubMaterialUomCode"]?.toString(),
    level4SubMaterialUom: json["Level4SubMaterialUom"]?.toString(),
    createdById: parseValue<int>(json, "CreatedById"),
    createdBy: parseValue<String>(json, "CreatedBy"),
    createdDate: parseValue<DateTime>(json, "CreatedDate"),
    modifiedById: parseValue<int>(json, "ModifiedById"),
    modifiedBy: parseValue<String>(json, "ModifiedBy"),
    modifiedDate:
        json["ModifiedDate"] == null
            ? null
            : DateTime.parse(json["ModifiedDate"]),
    vendorCompanyName: parseValue<String>(json, "VendorCompanyName"),
    vendorName: parseValue<String>(json, "VendorName"),
    vendorId: parseValue<int>(json, "VendorId"),
    materialRequisitionPurchaseOrderId: parseValue<int>(
      json,
      "MaterialRequisitionPurchaseOrderId",
    ),
    poSystemGeneratedCode: parseValue<String>(json, "POSystemGeneratedCode"),
    purchaseOrderUrl: parseValue<String>(json, "PurchaseOrderURL"),
    purchaseOrderCreatedBy: parseValue<String>(json, "PurchaseOrderCreatedBy"),
    purchaseOrderCreatedDate: parseValue<String>(
      json,
      "PurchaseOrderCreatedDate",
    ),
  );
  Map<String, dynamic> toJson() => {
    "MaterialRequisitionDetailGRNId": materialRequisitionDetailGrnId,
    "Uniquekey": uniquekey,
    "MaterialRequisitionGRNId": materialRequisitionGrnId,
    "MaterialRequisitionDetailId": materialRequisitionDetailId,
    "MaterialName": materialName,
    "SubMaterialName": subMaterialName,
    "MaterialQuantity": materialQuantity,
    "UomCode": uomCode,
    "Uom": uom,
    "QualityAnalystRemark": qualityAnalysisRemarks,
    "RequiredDate": requiredDate.toIso8601String(),
    "TotalReceivedMaterialQuantity": totalReceivedMaterialQuantity,
    "TotalReceivedQuantityByRequisition": totalReceivedQuantityByRequisition,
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
    "CreatedById": createdById,
    "CreatedBy": createdBy,
    "CreatedDate": createdDate.toIso8601String(),
    "ModifiedById": modifiedById,
    "ModifiedBy": modifiedBy,
    "ModifiedDate": modifiedDate?.toIso8601String(),
    "VendorCompanyName": vendorCompanyName,
    "VendorName": vendorName,
    "VendorId": vendorId,
    "MaterialRequisitionPurchaseOrderId": materialRequisitionPurchaseOrderId,
    "POSystemGeneratedCode": poSystemGeneratedCode,
    "PurchaseOrderURL": purchaseOrderUrl,
    "PurchaseOrderCreatedBy": purchaseOrderCreatedBy,
    "PurchaseOrderCreatedDate": purchaseOrderCreatedDate,
  };
  Map<String, dynamic> toJsonPayload() => {
    "MaterialRequisitionPurchaseOrderId": materialRequisitionPurchaseOrderId,
    "MaterialRequisitionDetailGRNId": materialRequisitionDetailGrnId,
    "MaterialRequisitionDetailId": materialRequisitionDetailId,
    "TotalReceivedMaterialQuantity": totalReceivedMaterialQuantity,
    "QualityAnalystRemark": qualityAnalysisRemarks,
  };
}
