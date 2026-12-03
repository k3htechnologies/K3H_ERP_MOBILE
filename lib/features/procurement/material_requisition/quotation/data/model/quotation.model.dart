import 'package:k3h_erp_app/features/masters/procurement_master/sub_material_master/data/model/sub_material_master.model.dart';
import 'package:k3h_erp_app/features/masters/specification_and_budget/specification_master/data/model/specification_master.model.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';

const double _epsilon = 2.220446049250313e-16; // same as JS Number.EPSILON

/// Rounds to 2 decimal places (paise).
double round2(double value) => ((value + _epsilon) * 100).round() / 100;

class VendorQuotationModel {
  int vendorId;
  String uniquekey;
  String verifiedNonVerified;
  String systemGeneratedCode;
  String vendorType;
  String ownershipType;
  String vendorBusinessType;
  String specialist;
  String companyName;
  String companyType;
  String vendorName;
  String mobileNumberCountryCode;
  String mobileNumber;
  String emailId;
  String aadharCardNumber;
  String aadharCardUrl;
  String panCardNumber;
  String panCardUrl;
  String gstNumber;
  String gstCertificateUrl;
  String address;
  int countryMasterId;
  String countryName;
  int stateMasterId;
  String stateName;
  int districtMasterId;
  String districtName;
  int cityMasterId;
  String cityName;
  String availableMaterialList;
  String availableContractList;
  int createdById;
  String createdBy;
  DateTime createdDate;
  int modifiedById;
  String modifiedBy;
  DateTime? modifiedDate;
  bool isApproval;
  bool isFinalized;
  String vendorFinalizationApproval;
  List<MaterialRequisitionQuotationTermsModel>
  materialRequisitionQuotationTermsData;
  List<SubMaterialMasterModel> submaterialList;
  List<SpecificationMasterModel> specificationMasterData;
  String magicLinkUrl;
  String projectName;
  String projectLocation;
  String materialRequisitionSystemGeneratedCode;

  VendorQuotationModel({
    required this.vendorId,
    required this.uniquekey,
    required this.verifiedNonVerified,
    required this.systemGeneratedCode,
    required this.vendorType,
    required this.ownershipType,
    required this.vendorBusinessType,
    required this.specialist,
    required this.companyName,
    required this.companyType,
    required this.vendorName,
    required this.mobileNumberCountryCode,
    required this.mobileNumber,
    required this.emailId,
    required this.aadharCardNumber,
    required this.aadharCardUrl,
    required this.panCardNumber,
    required this.panCardUrl,
    required this.gstNumber,
    required this.gstCertificateUrl,
    required this.address,
    required this.countryMasterId,
    required this.countryName,
    required this.stateMasterId,
    required this.stateName,
    required this.districtMasterId,
    required this.districtName,
    required this.cityMasterId,
    required this.cityName,
    required this.availableMaterialList,
    required this.availableContractList,
    required this.createdById,
    required this.createdBy,
    required this.createdDate,
    required this.modifiedById,
    required this.modifiedBy,
    required this.modifiedDate,
    required this.isApproval,
    required this.isFinalized,
    required this.vendorFinalizationApproval,
    required this.materialRequisitionQuotationTermsData,
    required this.submaterialList,
    required this.specificationMasterData,
    required this.magicLinkUrl,
    required this.projectName,
    required this.projectLocation,
    required this.materialRequisitionSystemGeneratedCode,
  });

  factory VendorQuotationModel.fromJson(
    Map<String, dynamic> json,
  ) => VendorQuotationModel(
    vendorId: parseValue<int>(json, "VendorId"),
    uniquekey: parseValue<String>(json, "Uniquekey"),
    verifiedNonVerified: parseValue<String>(json, "VerifiedNonVerified"),
    systemGeneratedCode: parseValue<String>(json, "SystemGeneratedCode"),
    vendorType: parseValue<String>(json, "VendorType"),
    ownershipType: parseValue<String>(json, "OwnershipType"),
    vendorBusinessType: parseValue<String>(json, "VendorBusinessType"),
    specialist: parseValue<String>(json, "Specialist"),
    companyName: parseValue<String>(json, "CompanyName"),
    companyType: parseValue<String>(json, "CompanyType"),
    vendorName: parseValue<String>(json, "VendorName"),
    mobileNumberCountryCode: parseValue<String>(
      json,
      "MobileNumberCountryCode",
    ),
    mobileNumber: parseValue<String>(json, "MobileNumber"),
    emailId: parseValue<String>(json, "EmailId"),
    aadharCardNumber: parseValue<String>(json, "AadharCardNumber"),
    aadharCardUrl: parseValue<String>(json, "AadharCardURL"),
    panCardNumber: parseValue<String>(json, "PanCardNumber"),
    panCardUrl: parseValue<String>(json, "PanCardURL"),
    gstNumber: parseValue<String>(json, "GSTNumber"),
    gstCertificateUrl: parseValue<String>(json, "GSTCertificateURL"),
    address: parseValue<String>(json, "Address"),
    countryMasterId: parseValue<int>(json, "CountryMasterId"),
    countryName: parseValue<String>(json, "CountryName"),
    stateMasterId: parseValue<int>(json, "StateMasterId"),
    stateName: parseValue<String>(json, "StateName"),
    districtMasterId: parseValue<int>(json, "DistrictMasterId"),
    districtName: parseValue<String>(json, "DistrictName"),
    cityMasterId: parseValue<int>(json, "CityMasterId"),
    cityName: parseValue<String>(json, "CityName"),
    availableMaterialList: parseValue<String>(json, "AvailableMaterialList"),
    availableContractList: parseValue<String>(json, "AvailableContractList"),
    createdById: parseValue<int>(json, "CreatedById"),
    createdBy: parseValue<String>(json, "CreatedBy"),
    createdDate: parseValue<DateTime>(json, "CreatedDate"),
    modifiedById: parseValue<int>(json, "ModifiedById"),
    modifiedBy: parseValue<String>(json, "ModifiedBy"),
    modifiedDate:
        json["ModifiedDate"] == null
            ? null
            : DateTime.parse(json["ModifiedDate"]),
    isApproval: parseValue<bool>(json, "IsApproval"),
    isFinalized: parseValue<bool>(json, "IsFinalized"),
    vendorFinalizationApproval: parseValue<String>(
      json,
      "VendorFinalizationApproval",
    ),
    materialRequisitionQuotationTermsData:
        List<MaterialRequisitionQuotationTermsModel>.from(
          json["MaterialRequisitionQuotationTermsData"].map(
            (x) => MaterialRequisitionQuotationTermsModel.fromJson(x),
          ),
        ),
    submaterialList: List<SubMaterialMasterModel>.from(
      json["SubMaterialMasterData"].map(
        (x) => SubMaterialMasterModel.fromJson(x),
      ),
    ),
    specificationMasterData: List<SpecificationMasterModel>.from(
      json["SpecificationMasterData"].map(
        (x) => SpecificationMasterModel.fromJson(x),
      ),
    ),
    magicLinkUrl: parseValue<String>(json, "MagicLinkURL"),
    projectName: parseValue<String>(json, "ProjectName"),
    projectLocation: parseValue<String>(json, "ProjectLocation"),
    materialRequisitionSystemGeneratedCode: parseValue<String>(
      json,
      "MaterialRequisitionSystemGeneratedCode",
    ),
  );

  Map<String, dynamic> toJson() => {
    "VendorId": vendorId,
    "Uniquekey": uniquekey,
    "VerifiedNonVerified": verifiedNonVerified,
    "SystemGeneratedCode": systemGeneratedCode,
    "VendorType": vendorType,
    "OwnershipType": ownershipType,
    "VendorBusinessType": vendorBusinessType,
    "Specialist": specialist,
    "CompanyName": companyName,
    "CompanyType": companyType,
    "VendorName": vendorName,
    "MobileNumberCountryCode": mobileNumberCountryCode,
    "MobileNumber": mobileNumber,
    "EmailId": emailId,
    "AadharCardNumber": aadharCardNumber,
    "AadharCardURL": aadharCardUrl,
    "PanCardNumber": panCardNumber,
    "PanCardURL": panCardUrl,
    "GSTNumber": gstNumber,
    "GSTCertificateURL": gstCertificateUrl,
    "Address": address,
    "CountryMasterId": countryMasterId,
    "CountryName": countryName,
    "StateMasterId": stateMasterId,
    "StateName": stateName,
    "DistrictMasterId": districtMasterId,
    "DistrictName": districtName,
    "CityMasterId": cityMasterId,
    "CityName": cityName,
    "AvailableMaterialList": availableMaterialList,
    "AvailableContractList": availableContractList,
    "CreatedById": createdById,
    "CreatedBy": createdBy,
    "CreatedDate": createdDate.toIso8601String(),
    "ModifiedById": modifiedById,
    "ModifiedBy": modifiedBy,
    "ModifiedDate": modifiedDate?.toIso8601String(),
    "IsApproval": isApproval,
    "IsFinalized": isFinalized,
    "VendorFinalizationApproval": vendorFinalizationApproval,
    "MaterialRequisitionQuotationTermsData": List<dynamic>.from(
      materialRequisitionQuotationTermsData.map((x) => x.toJson()),
    ),
    "SubMaterialMasterData": List<SubMaterialMasterModel>.from(
      submaterialList.map((x) => x),
    ),
    "SpecificationMasterData": List<SpecificationMasterModel>.from(
      specificationMasterData.map((x) => x),
    ),
    "MagicLinkURL": magicLinkUrl,
    "ProjectName": projectName,
    "ProjectLocation": projectLocation,
    "MaterialRequisitionSystemGeneratedCode":
        materialRequisitionSystemGeneratedCode,
  };

  // ---------------------------------------------------------------------------
  // Vendor-level totals (sum of all its quotation terms entries)
  // ---------------------------------------------------------------------------

  /// Subtotal before tax.
  double get baseTotal => round2(
    materialRequisitionQuotationTermsData.fold(0.0, (s, t) => s + t.baseTotal),
  );

  /// Total GST.
  double get taxTotal => round2(
    materialRequisitionQuotationTermsData.fold(0.0, (s, t) => s + t.taxTotal),
  );

  /// Final amount (base + tax).
  double get grandTotal => round2(
    materialRequisitionQuotationTermsData.fold(0.0, (s, t) => s + t.grandTotal),
  );
}

class MaterialRequisitionQuotationTermsModel {
  int materialRequisitionQuotationTermsId;
  String uniquekey;
  int materialRequisitionId;
  int vendorId;
  int expectedDeliveryInDays;
  int expectedPaymentInDays;
  String quotationUrl;
  double total;
  List<MaterialRequisitionQuotationModel> materialRequisitionQuotationData;
  String systemGeneratedCode;
  String projectName;
  String companyName;
  String vendorName;
  String mobileNumber;
  String emailId;

  MaterialRequisitionQuotationTermsModel({
    required this.materialRequisitionQuotationTermsId,
    required this.uniquekey,
    required this.materialRequisitionId,
    required this.vendorId,
    required this.expectedDeliveryInDays,
    required this.expectedPaymentInDays,
    required this.quotationUrl,
    required this.total,
    required this.materialRequisitionQuotationData,
    required this.systemGeneratedCode,
    required this.projectName,
    required this.companyName,
    required this.vendorName,
    required this.mobileNumber,
    required this.emailId,
  });

  factory MaterialRequisitionQuotationTermsModel.fromJson(
    Map<String, dynamic> json,
  ) => MaterialRequisitionQuotationTermsModel(
    materialRequisitionQuotationTermsId: parseValue<int>(
      json,
      "MaterialRequisitionQuotationTermsId",
    ),
    uniquekey: parseValue<String>(json, "Uniquekey"),
    materialRequisitionId: parseValue<int>(json, "MaterialRequisitionId"),
    vendorId: parseValue<int>(json, "VendorId"),
    expectedDeliveryInDays: parseValue<int>(json, "ExpectedDeliveryInDays"),
    expectedPaymentInDays: parseValue<int>(json, "ExpectedPaymentInDays"),
    quotationUrl: parseValue<String>(json, "QuotationURL"),
    total: parseValue<double>(json, "Total"),
    materialRequisitionQuotationData:
        List<MaterialRequisitionQuotationModel>.from(
          json["MaterialRequisitionQuotationData"].map(
            (x) => MaterialRequisitionQuotationModel.fromJson(x),
          ),
        ),
    systemGeneratedCode: parseValue<String>(json, "SystemGeneratedCode"),
    projectName: parseValue<String>(json, "ProjectName"),
    companyName: parseValue<String>(json, "CompanyName"),
    vendorName: parseValue<String>(json, "VendorName"),
    mobileNumber: parseValue<String>(json, "MobileNumber"),
    emailId: parseValue<String>(json, "EmailId"),
  );

  Map<String, dynamic> toJson() => {
    "MaterialRequisitionQuotationTermsId": materialRequisitionQuotationTermsId,
    "Uniquekey": uniquekey,
    "MaterialRequisitionId": materialRequisitionId,
    "VendorId": vendorId,
    "ExpectedDeliveryInDays": expectedDeliveryInDays,
    "ExpectedPaymentInDays": expectedPaymentInDays,
    "QuotationURL": quotationUrl,
    "Total": total,
    "MaterialRequisitionQuotationData": List<dynamic>.from(
      materialRequisitionQuotationData.map((x) => x.toJson()),
    ),
    "SystemGeneratedCode": systemGeneratedCode,
    "ProjectName": projectName,
    "CompanyName": companyName,
    "VendorName": vendorName,
    "MobileNumber": mobileNumber,
    "EmailId": emailId,
  };

  // ---------------------------------------------------------------------------
  // Quotation-level totals (sum of its lines)
  // ---------------------------------------------------------------------------

  /// Subtotal before tax.
  double get baseTotal => round2(
    materialRequisitionQuotationData.fold(
      0.0,
      (s, r) => s + r.computeAmountInstallation,
    ),
  );

  /// Total GST.
  double get taxTotal => round2(
    materialRequisitionQuotationData.fold(
      0.0,
      (s, r) => s + r.computeTaxAmount,
    ),
  );

  /// Final amount (base + tax).
  double get grandTotal => round2(
    materialRequisitionQuotationData.fold(
      0.0,
      (s, r) => s + r.computeGrandTotal,
    ),
  );
  Iterable<MaterialRequisitionQuotationModel> get materialLines =>
      materialRequisitionQuotationData.where((l) => !l.isLogistics);

  Iterable<MaterialRequisitionQuotationModel> get serviceLines =>
      materialRequisitionQuotationData.where((l) => l.isLogistics);

  double get materialsTotal =>
      round2(materialLines.fold(0.0, (s, r) => s + r.computeGrandTotal));

  double get servicesTotal =>
      round2(serviceLines.fold(0.0, (s, r) => s + r.computeGrandTotal));

  /// A stored quotation URL means it was submitted. Change this if your API has a status field.
  bool get isSubmitted => quotationUrl.trim().isNotEmpty;
}

class MaterialRequisitionQuotationModel {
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
  String? level4SubMaterialUomCode;
  String? level4SubMaterialUom;
  double materialQuantity;
  double materialPerUnit;
  String logistics;
  double amount;
  double installation;
  double cgst;
  double sgst;
  double ugst;
  double tgst;
  String approvalStatus;
  bool isFinalized;
  bool isFinalizedByOtherVendor;

  MaterialRequisitionQuotationModel({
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
    required this.materialPerUnit,
    required this.logistics,
    required this.amount,
    required this.installation,
    required this.cgst,
    required this.sgst,
    required this.ugst,
    required this.tgst,
    required this.approvalStatus,
    required this.isFinalized,
    required this.isFinalizedByOtherVendor,
  });

  factory MaterialRequisitionQuotationModel.fromJson(
    Map<String, dynamic> json,
  ) => MaterialRequisitionQuotationModel(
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
    level4SubMaterialUomCode: json["Level4SubMaterialUomCode"],
    level4SubMaterialUom: json["Level4SubMaterialUom"],
    materialQuantity: parseValue<double>(json, "MaterialQuantity"),
    materialPerUnit: parseValue<double>(json, "MaterialPerUnit"),
    logistics: parseValue<String>(json, "Logistics"),
    amount: parseValue<double>(json, "Amount"),
    installation: parseValue<double>(json, "Installation"),
    cgst: parseValue<double>(json, "CGST"),
    sgst: parseValue<double>(json, "SGST"),
    ugst: parseValue<double>(json, "UGST"),
    tgst: parseValue<double>(json, "TGST"),
    approvalStatus: parseValue<String>(json, "ApprovalStatus"),
    isFinalized: parseValue<bool>(json, "IsFinalized"),
    isFinalizedByOtherVendor: parseValue<bool>(
      json,
      "IsFinalizedByOtherVendor",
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
    "MaterialPerUnit": materialPerUnit,
    "Logistics": logistics,
    "Amount": amount,
    "Installation": installation,
    "CGST": cgst,
    "SGST": sgst,
    "UGST": ugst,
    "TGST": tgst,
    "ApprovalStatus": approvalStatus,
    "IsFinalized": isFinalized,
    "IsFinalizedByOtherVendor": isFinalizedByOtherVendor,
  };

  // ---------------------------------------------------------------------------
  // Line-level calculations
  // ---------------------------------------------------------------------------

  bool get isLogistics {
    return materialRequisitionDetailId == 0;
  }

  /// Supply amount: Qty x Unit Price (logistics: flat Amount).
  double get computeAmount =>
      isLogistics ? round2(amount) : round2(materialQuantity * materialPerUnit);

  /// Supply + installation: Qty x (Unit Price + Installation) (logistics: flat Amount).
  double get computeAmountInstallation =>
      isLogistics
          ? round2(amount)
          : round2(materialQuantity * (materialPerUnit + installation));

  /// Total GST % (CGST + SGST + UGST + TGST).
  double get computeTaxPercent => cgst + sgst + ugst + tgst;

  /// Tax in rupees, rounded per line.
  double get computeTaxAmount =>
      round2(computeAmountInstallation * computeTaxPercent / 100);

  /// Line total = taxable amount + tax.
  double get computeGrandTotal =>
      round2(computeAmountInstallation + computeTaxAmount);
}
