import 'package:k3h_erp_app/utils/functions/common_function.dart';

class PreSaleEnquiryModel {
  int preSaleEnquiryId;
  String uniquekey;
  int projectId;
  String projectName;
  String enquiryTimeInDisplay;
  String enquiryTimeIn;
  String name;
  String mobileNumberCountryCode;
  String mobileNumber;
  String emailId;
  DateTime? dateOfBirth;
  String accommodation;
  String occupationType;
  String source;
  String subSource;
  String subSubSource;
  String channelPartnerCode;
  String channelPartnerMobileNumberCountryCode;
  String channelPartnerName;
  String channelPartnerEmailId;
  String channelPartnerCompany;
  String channelPartnerMobileNumber;
  String channelPartnerFirmsType;
  String channelPartnerDesignation;
  String channelPartnerType;
  int channelPartnerTeamMemberId;
  String channelPartnerTeamMemberName;
  String channelPartnerTeamMemberMobileNumberCountryCode;
  String channelPartnerTeamMemberMobileNumber;
  String channelPartnerTeamMemberEmailId;
  String referralProjectName;
  String referralUnitNumber;
  int referralProjectId;
  int referralInventoryFlatId;
  String referralUnitOwnerName;
  int loyaltyProjectId;
  int loyaltyInventoryFlatId;
  String loyaltyExistingProjectName;
  String loyaltyExistingUnitNumber;
  String loyaltyExistingUnitOwnerName;
  int employeeReferenceEmployeeId;
  String employeeReferenceName;
  String employeeReferenceMobileNumber;
  String nationality;
  String countryOfResidence;
  String cityOfResidence;
  String currentLocation;
  String villageMasterId;
  String villageName;
  String possessionType;
  double areaPreferred;
  String desiredFloorBand;
  String budget;
  String requirement;
  String requirementType;
  String customerClassification;
  String sourceOfFunding;
  String ethnicity;
  String timeline;
  String finalStage;
  String finalStageDetail;
  DateTime enquiryDate;
  DateTime? nextFollowUpDate;
  int salesAdvisorId;
  String salesAdvisor;
  int sourcingManagerId;
  String sourcingManager;
  String enquiryTimeOutDisplay;
  String enquiryTimeOut;
  String remark;
  int createdById;
  String createdBy;
  DateTime createdDate;
  int modifiedById;
  String modifiedBy;
  DateTime? modifiedDate;
  bool isSend;

  PreSaleEnquiryModel({
    required this.preSaleEnquiryId,
    required this.uniquekey,
    required this.projectId,
    required this.projectName,
    required this.enquiryTimeInDisplay,
    required this.enquiryTimeIn,
    required this.name,
    required this.mobileNumberCountryCode,
    required this.mobileNumber,
    required this.emailId,
    required this.dateOfBirth,
    required this.accommodation,
    required this.occupationType,
    required this.source,
    required this.subSource,
    required this.subSubSource,
    required this.channelPartnerCode,
    required this.channelPartnerMobileNumberCountryCode,
    required this.channelPartnerName,
    required this.channelPartnerEmailId,
    required this.channelPartnerCompany,
    required this.channelPartnerMobileNumber,
    required this.channelPartnerFirmsType,
    required this.channelPartnerDesignation,
    required this.channelPartnerType,
    required this.channelPartnerTeamMemberId,
    required this.channelPartnerTeamMemberName,
    required this.channelPartnerTeamMemberMobileNumberCountryCode,
    required this.channelPartnerTeamMemberMobileNumber,
    required this.channelPartnerTeamMemberEmailId,
    required this.referralProjectName,
    required this.referralUnitNumber,
    required this.referralProjectId,
    required this.referralInventoryFlatId,
    required this.referralUnitOwnerName,
    required this.loyaltyProjectId,
    required this.loyaltyInventoryFlatId,
    required this.loyaltyExistingProjectName,
    required this.loyaltyExistingUnitNumber,
    required this.loyaltyExistingUnitOwnerName,
    required this.employeeReferenceEmployeeId,
    required this.employeeReferenceName,
    required this.employeeReferenceMobileNumber,
    required this.nationality,
    required this.countryOfResidence,
    required this.cityOfResidence,
    required this.currentLocation,
    required this.villageMasterId,
    required this.villageName,
    required this.possessionType,
    required this.areaPreferred,
    required this.desiredFloorBand,
    required this.budget,
    required this.requirement,
    required this.requirementType,
    required this.customerClassification,
    required this.sourceOfFunding,
    required this.ethnicity,
    required this.timeline,
    required this.finalStage,
    required this.finalStageDetail,
    required this.enquiryDate,
    required this.nextFollowUpDate,
    required this.salesAdvisorId,
    required this.salesAdvisor,
    required this.sourcingManagerId,
    required this.sourcingManager,
    required this.enquiryTimeOutDisplay,
    required this.enquiryTimeOut,
    required this.remark,
    required this.createdById,
    required this.createdBy,
    required this.createdDate,
    required this.modifiedById,
    required this.modifiedBy,
    required this.modifiedDate,
    required this.isSend,
  });

  factory PreSaleEnquiryModel.fromJson(
    Map<String, dynamic> json,
  ) => PreSaleEnquiryModel(
    preSaleEnquiryId: parseValue<int>(json, "PreSaleEnquiryId"),
    uniquekey: parseValue<String>(json, "Uniquekey"),
    projectId: parseValue<int>(json, "ProjectId"),
    projectName: parseValue<String>(json, "ProjectName"),
    enquiryTimeInDisplay: parseValue<String>(json, "EnquiryTimeInDisplay"),
    enquiryTimeIn: parseValue<String>(json, "EnquiryTimeIn"),
    name: parseValue<String>(json, "Name"),
    mobileNumberCountryCode: parseValue<String>(
      json,
      "MobileNumberCountryCode",
    ),
    mobileNumber: parseValue<String>(json, "MobileNumber"),
    emailId: parseValue<String>(json, "EmailId"),
    dateOfBirth:
        json['DateOfBirth'] != null
            ? DateTime.parse(json['DateOfBirth'])
            : null,
    accommodation: parseValue<String>(json, "Accommodation"),
    occupationType: parseValue<String>(json, "OccupationType"),
    source: parseValue<String>(json, "Source"),
    subSource: parseValue<String>(json, "SubSource"),
    subSubSource: parseValue<String>(json, "SubSubSource"),
    channelPartnerCode: parseValue<String>(json, "ChannelPartnerCode"),
    channelPartnerMobileNumberCountryCode: parseValue<String>(
      json,
      "ChannelPartnerMobileNumberCountryCode",
    ),
    channelPartnerName: parseValue<String>(json, "ChannelPartnerName"),
    channelPartnerEmailId: parseValue<String>(json, "ChannelPartnerEmailId"),
    channelPartnerCompany: parseValue<String>(json, "ChannelPartnerCompany"),
    channelPartnerMobileNumber: parseValue<String>(
      json,
      "ChannelPartnerMobileNumber",
    ),
    channelPartnerFirmsType: parseValue<String>(
      json,
      "ChannelPartnerFirmsType",
    ),
    channelPartnerDesignation: parseValue<String>(
      json,
      "ChannelPartnerDesignation",
    ),
    channelPartnerType: parseValue<String>(json, "ChannelPartnerType"),
    channelPartnerTeamMemberId: parseValue<int>(
      json,
      "ChannelPartnerTeamMemberId",
    ),
    channelPartnerTeamMemberName: parseValue<String>(
      json,
      "ChannelPartnerTeamMemberName",
    ),
    channelPartnerTeamMemberMobileNumberCountryCode: parseValue<String>(
      json,
      "ChannelPartnerTeamMemberMobileNumberCountryCode",
    ),
    channelPartnerTeamMemberMobileNumber: parseValue<String>(
      json,
      "ChannelPartnerTeamMemberMobileNumber",
    ),
    channelPartnerTeamMemberEmailId: parseValue<String>(
      json,
      "ChannelPartnerTeamMemberEmailId",
    ),
    referralProjectName: parseValue<String>(json, "ReferralProjectName"),
    referralUnitNumber: parseValue<String>(json, "ReferralUnitNumber"),
    referralProjectId: parseValue<int>(json, "ReferralProjectId"),
    referralInventoryFlatId: parseValue<int>(json, "ReferralInventoryFlatId"),
    referralUnitOwnerName: parseValue<String>(json, "ReferralUnitOwnerName"),
    loyaltyProjectId: parseValue<int>(json, "LoyaltyProjectId"),
    loyaltyInventoryFlatId: parseValue<int>(json, "LoyaltyInventoryFlatId"),
    loyaltyExistingProjectName: parseValue<String>(
      json,
      "LoyaltyExistingProjectName",
    ),
    loyaltyExistingUnitNumber: parseValue<String>(
      json,
      "LoyaltyExistingUnitNumber",
    ),
    loyaltyExistingUnitOwnerName: parseValue<String>(
      json,
      "LoyaltyExistingUnitOwnerName",
    ),
    employeeReferenceEmployeeId: parseValue<int>(
      json,
      "EmployeeReferenceEmployeeId",
    ),
    employeeReferenceName: json["EmployeeReferenceName"],
    employeeReferenceMobileNumber: json["EmployeeReferenceMobileNumber"],
    nationality: parseValue<String>(json, "Nationality"),
    countryOfResidence: parseValue<String>(json, "CountryOfResidence"),
    cityOfResidence: parseValue<String>(json, "CityOfResidence"),
    currentLocation: parseValue<String>(json, "CurrentLocation"),
    villageMasterId: parseValue<String>(json, "VillageMasterId"),
    villageName: parseValue<String>(json, "VillageName"),
    possessionType: parseValue<String>(json, "PossessionType"),
    areaPreferred: parseValue<double>(json, "AreaPreferred"),
    desiredFloorBand: parseValue<String>(json, "DesiredFloorBand"),
    budget: parseValue<String>(json, "Budget"),
    requirement: parseValue<String>(json, "Requirement"),
    requirementType: parseValue<String>(json, "RequirementType"),
    customerClassification: parseValue<String>(json, "CustomerClassification"),
    sourceOfFunding: parseValue<String>(json, "SourceOfFunding"),
    ethnicity: parseValue<String>(json, "Ethnicity"),
    timeline: parseValue<String>(json, "Timeline"),
    finalStage: parseValue<String>(json, "FinalStage"),
    finalStageDetail: parseValue<String>(json, "FinalStageDetail"),
    enquiryDate: parseValue<DateTime>(json, "EnquiryDate"),
    nextFollowUpDate:
        json["NextFollowUpDate"] == null
            ? null
            : parseValue<DateTime>(json, "NextFollowUpDate"),
    salesAdvisorId: parseValue<int>(json, "SalesAdvisorId"),
    salesAdvisor: parseValue<String>(json, "SalesAdvisor"),
    sourcingManagerId: parseValue<int>(json, "SourcingManagerId"),
    sourcingManager: parseValue<String>(json, "SourcingManager"),
    enquiryTimeOutDisplay: parseValue<String>(json, "EnquiryTimeOutDisplay"),
    enquiryTimeOut: parseValue<String>(json, "EnquiryTimeOut"),
    remark: parseValue<String>(json, "Remark"),
    createdById: parseValue<int>(json, "CreatedById"),
    createdBy: parseValue<String>(json, "CreatedBy"),
    createdDate: parseValue<DateTime>(json, "CreatedDate"),
    modifiedById: parseValue<int>(json, "ModifiedById"),
    modifiedBy: parseValue<String>(json, "ModifiedBy"),
    modifiedDate:
        json["ModifiedDate"] == null
            ? null
            : parseValue<DateTime>(json, "ModifiedDate"),
    isSend: parseValue<bool>(json, "IsSend"),
  );

  Map<String, dynamic> toJson() => {
    "PreSaleEnquiryId": preSaleEnquiryId,
    "Uniquekey": uniquekey,
    "ProjectId": projectId,
    "ProjectName": projectName,
    "EnquiryTimeInDisplay": enquiryTimeInDisplay,
    "EnquiryTimeIn": enquiryTimeIn,
    "Name": name,
    "MobileNumberCountryCode": mobileNumberCountryCode,
    "MobileNumber": mobileNumber,
    "EmailId": emailId,
    "DateOfBirth": dateOfBirth?.toIso8601String(),
    "Accommodation": accommodation,
    "OccupationType": occupationType,
    "Source": source,
    "SubSource": subSource,
    "SubSubSource": subSubSource,
    "ChannelPartnerCode": channelPartnerCode,
    "ChannelPartnerMobileNumberCountryCode":
        channelPartnerMobileNumberCountryCode,
    "ChannelPartnerName": channelPartnerName,
    "ChannelPartnerEmailId": channelPartnerEmailId,
    "ChannelPartnerCompany": channelPartnerCompany,
    "ChannelPartnerMobileNumber": channelPartnerMobileNumber,
    "ChannelPartnerFirmsType": channelPartnerFirmsType,
    "ChannelPartnerDesignation": channelPartnerDesignation,
    "ChannelPartnerType": channelPartnerType,
    "ChannelPartnerTeamMemberId": channelPartnerTeamMemberId,
    "ChannelPartnerTeamMemberName": channelPartnerTeamMemberName,
    "ChannelPartnerTeamMemberMobileNumberCountryCode":
        channelPartnerTeamMemberMobileNumberCountryCode,
    "ChannelPartnerTeamMemberMobileNumber":
        channelPartnerTeamMemberMobileNumber,
    "ChannelPartnerTeamMemberEmailId": channelPartnerTeamMemberEmailId,
    "ReferralProjectName": referralProjectName,
    "ReferralUnitNumber": referralUnitNumber,
    "ReferralProjectId": referralProjectId,
    "ReferralInventoryFlatId": referralInventoryFlatId,
    "ReferralUnitOwnerName": referralUnitOwnerName,
    "LoyaltyProjectId": loyaltyProjectId,
    "LoyaltyInventoryFlatId": loyaltyInventoryFlatId,
    "LoyaltyExistingProjectName": loyaltyExistingProjectName,
    "LoyaltyExistingUnitNumber": loyaltyExistingUnitNumber,
    "LoyaltyExistingUnitOwnerName": loyaltyExistingUnitOwnerName,
    "EmployeeReferenceEmployeeId": employeeReferenceEmployeeId,
    "EmployeeReferenceName": employeeReferenceName,
    "EmployeeReferenceMobileNumber": employeeReferenceMobileNumber,
    "Nationality": nationality,
    "CountryOfResidence": countryOfResidence,
    "CityOfResidence": cityOfResidence,
    "CurrentLocation": currentLocation,
    "VillageMasterId": villageMasterId,
    "VillageName": villageName,
    "PossessionType": possessionType,
    "AreaPreferred": areaPreferred,
    "DesiredFloorBand": desiredFloorBand,
    "Budget": budget,
    "Requirement": requirement,
    "RequirementType": requirementType,
    "CustomerClassification": customerClassification,
    "SourceOfFunding": sourceOfFunding,
    "Ethnicity": ethnicity,
    "Timeline": timeline,
    "FinalStage": finalStage,
    "FinalStageDetail": finalStageDetail,
    "EnquiryDate": enquiryDate.toIso8601String(),
    "NextFollowUpDate": nextFollowUpDate?.toIso8601String(),
    "SalesAdvisorId": salesAdvisorId,
    "SalesAdvisor": salesAdvisor,
    "SourcingManagerId": sourcingManagerId,
    "SourcingManager": sourcingManager,
    "EnquiryTimeOutDisplay": enquiryTimeOutDisplay,
    "EnquiryTimeOut": enquiryTimeOut,
    "Remark": remark,
    "CreatedById": createdById,
    "CreatedBy": createdBy,
    "CreatedDate": createdDate.toIso8601String(),
    "ModifiedById": modifiedById,
    "ModifiedBy": modifiedBy,
    "ModifiedDate": modifiedDate?.toIso8601String(),
    "IsSend": isSend,
  };
}
