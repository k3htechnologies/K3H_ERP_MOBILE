import 'package:k3h_erp_app/utils/functions/common_function.dart';

class MaterialWiseQuotationModel {
  int materialRequisitionQuotationId;
  String uniquekey;
  int materialRequisitionQuotationTermsId;
  int materialRequisitionDetailId;
  String materialCode;
  String materialName;
  String subMaterialName;
  String uomCode;
  String uom;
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
  double materialQuantity;
  DateTime? requiredDate;
  List<MaterialWiseVendorQuotationModel> materialWiseVendorQuotationData;
  MaterialWiseQuotationModel({
    required this.materialRequisitionQuotationId,
    required this.uniquekey,
    required this.materialRequisitionQuotationTermsId,
    required this.materialRequisitionDetailId,
    required this.materialCode,
    required this.materialName,
    required this.subMaterialName,
    required this.uomCode,
    required this.uom,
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
    required this.materialQuantity,
    required this.requiredDate,
    required this.materialWiseVendorQuotationData,
  });
  factory MaterialWiseQuotationModel.fromJson(Map<String, dynamic> json) =>
      MaterialWiseQuotationModel(
        materialRequisitionQuotationId: parseValue<int>(
          json,
          "MaterialRequisitionQuotationId",
        ),
        uniquekey: parseValue<String>(json, "Uniquekey"),
        materialRequisitionQuotationTermsId: parseValue<int>(
          json,
          "MaterialRequisitionQuotationTermsId",
        ),
        materialRequisitionDetailId: parseValue<int>(
          json,
          "MaterialRequisitionDetailId",
        ),
        materialCode: parseValue<String>(json, "MaterialCode"),
        materialName: parseValue<String>(json, "MaterialName"),
        subMaterialName: parseValue<String>(json, "SubMaterialName"),
        uomCode: parseValue<String>(json, "UomCode"),
        uom: parseValue<String>(json, "Uom"),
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
        materialQuantity: parseValue<double>(json, "MaterialQuantity"),
        requiredDate:
            json["RequiredDate"] == null
                ? null
                : DateTime.tryParse(json["RequiredDate"].toString()),
        materialWiseVendorQuotationData:
            parseList<MaterialWiseVendorQuotationModel>(
              json,
              "MaterialWiseVendorQuotationData",
              MaterialWiseVendorQuotationModel.fromJson,
            ),
      );
  Map<String, dynamic> toJson() => {
    "MaterialRequisitionQuotationId": materialRequisitionQuotationId,
    "Uniquekey": uniquekey,
    "MaterialRequisitionQuotationTermsId": materialRequisitionQuotationTermsId,
    "MaterialRequisitionDetailId": materialRequisitionDetailId,
    "MaterialCode": materialCode,
    "MaterialName": materialName,
    "SubMaterialName": subMaterialName,
    "UomCode": uomCode,
    "Uom": uom,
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
    "MaterialQuantity": materialQuantity,
    "RequiredDate": requiredDate?.toIso8601String(),
    "MaterialWiseVendorQuotationData":
        materialWiseVendorQuotationData.map((x) => x.toJson()).toList(),
  };
}

class MaterialWiseVendorQuotationModel {
  int vendorId;
  String systemGeneratedCode;
  String companyName;
  String companyType;
  String vendorName;
  String mobileNumberCountryCode;
  String mobileNumber;
  String emailId;
  String gstNumber;
  String gstCertificateUrl;
  String logistics;
  double perPieceAmount;
  double initialQuotationAmount;
  double amount;
  double gstAmount;
  int expectedDeliveryInDays;
  double installation;
  double cgst;
  double sgst;
  double ugst;
  double tgst;
  String purchaseOrderUrl;
  bool isApproval;
  bool isFinalized;
  String approvalStatus;

  MaterialWiseVendorQuotationModel({
    required this.vendorId,
    required this.systemGeneratedCode,
    required this.companyName,
    required this.companyType,
    required this.vendorName,
    required this.mobileNumberCountryCode,
    required this.mobileNumber,
    required this.emailId,
    required this.gstNumber,
    required this.gstCertificateUrl,
    required this.logistics,
    required this.perPieceAmount,
    required this.initialQuotationAmount,
    required this.amount,
    required this.gstAmount,
    required this.expectedDeliveryInDays,
    required this.installation,
    required this.cgst,
    required this.sgst,
    required this.ugst,
    required this.tgst,
    required this.purchaseOrderUrl,
    required this.isApproval,
    required this.isFinalized,
    required this.approvalStatus,
  });

  factory MaterialWiseVendorQuotationModel.fromJson(
    Map<String, dynamic> json,
  ) => MaterialWiseVendorQuotationModel(
    vendorId: parseValue<int>(json, "VendorId"),
    systemGeneratedCode: parseValue<String>(json, "SystemGeneratedCode"),
    companyName: parseValue<String>(json, "CompanyName"),
    companyType: parseValue<String>(json, "CompanyType"),
    vendorName: parseValue<String>(json, "VendorName"),
    mobileNumberCountryCode: parseValue<String>(
      json,
      "MobileNumberCountryCode",
    ),
    mobileNumber: parseValue<String>(json, "MobileNumber"),
    emailId: parseValue<String>(json, "EmailId"),
    gstNumber: parseValue<String>(json, "GSTNumber"),
    gstCertificateUrl: parseValue<String>(json, "GSTCertificateURL"),
    logistics: parseValue<String>(json, "Logistics"),
    perPieceAmount: parseValue<double>(json, "PerPieceAmount"),
    initialQuotationAmount: parseValue<double>(json, "InitialQuotationAmount"),
    amount: parseValue<double>(json, "Amount"),
    gstAmount: parseValue<double>(json, "GSTAmount"),
    expectedDeliveryInDays: parseValue<int>(json, "ExpectedDeliveryInDays"),
    installation: parseValue<double>(json, "Installation"),
    cgst: parseValue<double>(json, "CGST"),
    sgst: parseValue<double>(json, "SGST"),
    ugst: parseValue<double>(json, "UGST"),
    tgst: parseValue<double>(json, "TGST"),
    purchaseOrderUrl: parseValue<String>(json, "PurchaseOrderURL"),
    isApproval: parseValue<bool>(json, "IsApproval"),
    isFinalized: parseValue<bool>(json, "IsFinalized"),
    approvalStatus: parseValue<String>(json, "ApprovalStatus"),
  );

  Map<String, dynamic> toJson() => {
    "VendorId": vendorId,
    "SystemGeneratedCode": systemGeneratedCode,
    "CompanyName": companyName,
    "CompanyType": companyType,
    "VendorName": vendorName,
    "MobileNumberCountryCode": mobileNumberCountryCode,
    "MobileNumber": mobileNumber,
    "EmailId": emailId,
    "GSTNumber": gstNumber,
    "GSTCertificateURL": gstCertificateUrl,
    "Logistics": logistics,
    "PerPieceAmount": perPieceAmount,
    "InitialQuotationAmount": initialQuotationAmount,
    "Amount": amount,
    "GSTAmount": gstAmount,
    "ExpectedDeliveryInDays": expectedDeliveryInDays,
    "Installation": installation,
    "CGST": cgst,
    "SGST": sgst,
    "UGST": ugst,
    "TGST": tgst,
    "PurchaseOrderURL": purchaseOrderUrl,
    "IsApproval": isApproval,
    "IsFinalized": isFinalized,
    "ApprovalStatus": approvalStatus,
  };
}
