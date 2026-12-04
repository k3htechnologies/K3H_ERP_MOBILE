import 'package:k3h_erp_app/utils/static/static_attribute_values.dart';

List<Map<String, dynamic>> createAttributeList(List<String> values) {
  return List.generate(
    values.length,
    (index) => {'zAttributesId': index + 1, 'DisplayName': values[index]},
    growable: false,
  );
}

final List<Map<String, dynamic>> accountTypeList = createAttributeList(
  accountTypeValues,
);

final List<Map<String, dynamic>> natureOfAccountList = createAttributeList(
  natureOfAccountValues,
);
// ENQUIRY

final List<Map<String, dynamic>> currentAccommodation = createAttributeList(
  currentAccommodationValues,
);

final List<Map<String, dynamic>> occupationType = createAttributeList(
  occupationTypeValues,
);

final List<Map<String, dynamic>> sourceTypeList = createAttributeList(
  sourceTypeValues,
);

final List<Map<String, dynamic>> floorBrand = createAttributeList(
  floorBrandValues,
);

final List<Map<String, dynamic>> budgetInCrList = createAttributeList(
  budgetInCrValues,
);

final List<Map<String, dynamic>> possessionType = createAttributeList(
  possessionTypeValues,
);

final List<Map<String, dynamic>> requirementType = createAttributeList(
  requirementTypeValues,
);

final List<Map<String, dynamic>> commercialUnitTypeList = createAttributeList(
  commercialUnitTypeValues,
);

final List<Map<String, dynamic>> commercialLeasingTypeList =
    createAttributeList(commercialLeasingTypeValues);

final List<Map<String, dynamic>> timelineTypeList = createAttributeList(
  timelineTypeValues,
);

final List<Map<String, dynamic>> fundingSourceList = createAttributeList(
  fundingSourceValues,
);

final List<Map<String, dynamic>> ethnicityList = createAttributeList(
  ethnicityValues,
);

final List<Map<String, dynamic>> stageTypeList = createAttributeList(
  stageTypeValues,
);

final List<Map<String, dynamic>> finalStageDetailsList = createAttributeList(
  finalStageDetailsValues,
);

final List<Map<String, dynamic>> channelPartnerActivityList =
    createAttributeList(channelPartnerActivityValues);

final List<Map<String, dynamic>> directWalkingSubSourceList =
    createAttributeList(directWalkingSubSourceValues);

final List<Map<String, dynamic>> subSubSourceList = createAttributeList(
  subSubSourceValues,
);

final List<Map<String, dynamic>> lostReasonList = createAttributeList(
  lostReasonValues,
);

// CHANNEL PARTNER

final List<Map<String, dynamic>> designationList = createAttributeList(
  designationValues,
);

final List<Map<String, dynamic>> specialityList = createAttributeList(
  specialityValues,
);

final List<Map<String, dynamic>> companyTypeList = createAttributeList(
  companyTypeValues,
);

final List<Map<String, dynamic>> firmTypeList = createAttributeList(
  firmTypeValues,
);

final List<Map<String, dynamic>> type = createAttributeList(
  channelPartnerTypeValues,
);
// INVENTORY
// STATIC LISTS

final List<Map<String, dynamic>> flatTypeList = createAttributeList(
  flatTypeValues,
);

// STATIC LISTS FOR FLAT CONFIGURATION

final List<Map<String, dynamic>> residentialFlatConfigList =
    createAttributeList(residentialFlatConfigTypeValues);

final List<Map<String, dynamic>> commercialFlatConfigList = createAttributeList(
  commercialFlatValues,
);

// STATIC LISTS FOR FLAT STATUS

final List<Map<String, dynamic>> flatStatusList = createAttributeList(
  flatStatusValues,
);

final List<Map<String, dynamic>> flatStatusListWithOtherOptions =
    createAttributeList(flatStatusWithOtherOptionsValues);

final List<Map<String, dynamic>> parkingStatusListWithOtherOptions =
    createAttributeList(parkingStatusWithOtherOptionsValues);
final List<Map<String, dynamic>> flatFacingList = createAttributeList(
  flatFacingValues,
);

// Legal
// Litigation

final List<Map<String, dynamic>> caseTypeList = createAttributeList(
  caseTypeValues,
);

final List<Map<String, dynamic>> priorityList = createAttributeList(
  priorityValues,
);

final List<Map<String, dynamic>> courtTypeList = createAttributeList(
  courtTypeValues,
);

// Company Master

final List<Map<String, dynamic>> genderList = createAttributeList(genderValues);

final List<Map<String, dynamic>> materialRequisitionStagesList =
    createAttributeList(materialRequisitionStagesValues);

final List<Map<String, dynamic>> materialRequisitionStatusList =
    createAttributeList(materialRequisitionStatusValues);

final List<Map<String, dynamic>> projectStatusList = createAttributeList(
  projectStatusValues,
);

final List<Map<String, dynamic>> callStatus = createAttributeList(
  callStatusValues,
);

final List<Map<String, dynamic>> callPurpose = createAttributeList(
  callPurposeValues,
);

final List<Map<String, dynamic>> statusModeList = createAttributeList(
  statusModeValues,
);

final List<Map<String, dynamic>> platformTypeList = createAttributeList(
  platformTypeValues,
);

final List<Map<String, dynamic>> moduleTypeList = createAttributeList(
  moduleTypeValues,
);

final List<Map<String, dynamic>> ibmObmRangeFilter = createAttributeList(
  ibmObmRangeFilterValues,
);

final List<Map<String, dynamic>> inwardOutwardDocumentType =
    createAttributeList(inwardOutwardDocumentTypeValues);

final List<Map<String, dynamic>> inwardOutwardDeliveryMode =
    createAttributeList(inwardOutwardDeliveryModeValues);

final List<Map<String, dynamic>> inwardOutwardDeliveryStatus =
    createAttributeList(inwardOutwardDeliveryStatusValues);

final List<Map<String, dynamic>> ibmObmReportType = createAttributeList(
  ibmObmReportTypeValues,
);

final List<Map<String, dynamic>> year = createAttributeList(yearValues);

final List<Map<String, dynamic>> supportList = createAttributeList(
  supportValues,
);

final List<Map<String, dynamic>> paymentModeList = createAttributeList(
  paymentModeValues,
);

final List<Map<String, dynamic>> paymentTypeList = createAttributeList(
  paymentTypeValues,
);

final List<Map<String, dynamic>> financialYearList = createAttributeList(
  financialYearValues,
);

final List<Map<String, dynamic>> paymentReceivedFormList = createAttributeList(
  paymentReceivedFormValues,
);

final List<Map<String, dynamic>> paymentForList = createAttributeList(
  paymentForValues,
);

final List<Map<String, dynamic>> unitSqFtLumpsumList = createAttributeList(
  unitSqFtLumpsumValues,
);

final List<Map<String, dynamic>> propertyTypeList = createAttributeList(
  propertyTypeValues,
);

final List<Map<String, dynamic>> tenureList = createAttributeList(tenureValues);

final List<Map<String, dynamic>> tenurePaymentModeList = createAttributeList(
  tenderPaymentModeValues,
);

final List<Map<String, dynamic>> aopStatusList = createAttributeList(
  aopStatusValues,
);

final List<Map<String, dynamic>> tenantDocumentTypesList = createAttributeList(
  tenantDocumentTypeValues,
);

final List<Map<String, dynamic>> applicantTypeList = createAttributeList(
  applicantTypeValues,
);

final List<Map<String, dynamic>> tenantAmountTypeList = createAttributeList(
  tenantAmountTypeValues,
);

final List<Map<String, dynamic>> extraCarpetAreaList = createAttributeList(
  extraCarpetAreaValues,
);

final List<Map<String, dynamic>> projectCategoryList = createAttributeList(
  projectCategoryValues,
);
final List<Map<String, dynamic>> statusList = createAttributeList(statusValues);

final List<Map<String, dynamic>> vendorTypeList = createAttributeList(
  vendorTypeValues,
);

final List<Map<String, dynamic>> ownershipTypeList = createAttributeList(
  ownershipTypeValues,
);
final List<Map<String, dynamic>> vendorBusinessTypeList = createAttributeList(
  vendorBusinessTypeValues,
);
// TERM SHEET TYPE
final List<Map<String, dynamic>> typeList = createAttributeList(
  termSheetTypeValues,
);

//DSRA
final List<Map<String, dynamic>> dsraTermList = createAttributeList(
  dsraTermListValues,
);

// TERM SHEET DOCUMENT
final List<Map<String, dynamic>> termSheetDocumentList = createAttributeList(
  termSheetDocumentsValues,
);
final List<Map<String, dynamic>> termSheetApprovalStatus = createAttributeList(
  approvalStatusValues,
);

// VISITOR MANAGEMENT

// GATE PASS
final List<Map<String, dynamic>> gatePassPurpose = createAttributeList(
  gatePassPurposeValues,
);

final List<Map<String, dynamic>> existingBuildingType = createAttributeList(
  existingBuildingTypeValues,
);

final List<Map<String, dynamic>> plotShapeList = createAttributeList(
  plotShapeValues,
);

final List<Map<String, dynamic>> roadWidthList = createAttributeList(
  roadWidthValues,
);

final List<Map<String, dynamic>> soilTypeList = createAttributeList(
  soilTypeValues,
);
final List<Map<String, dynamic>> selectedExistingGroundConditionsList =
    createAttributeList(selectedExistingGroundConditionsValues);

final List<Map<String, dynamic>> selectedETypeOfWaterSupplyAvailableList =
    createAttributeList(selectedETypeOfWaterSupplyAvailableValues);

final List<Map<String, dynamic>> selectedSurroundingLandUseList =
    createAttributeList(selectedSurroundingLandUseValues);

final List<Map<String, dynamic>> selectedTypeOfLandTenureList =
    createAttributeList(selectedTypeOfLandTenureValues);

final List<Map<String, dynamic>> selectedselectedLandOwnershipList =
    createAttributeList(selectedLandOwnershipValues);

final List<Map<String, dynamic>> constructionTypeList = createAttributeList(
  constructionTypeValues,
);
final List<Map<String, dynamic>> drawingStatusTypeList = createAttributeList(
  drawingStatusTypeValues,
);
final List<Map<String, dynamic>> budgetLevelTypeList = createAttributeList(
  budgetLevelTypeValues,
);
final List<Map<String, dynamic>> otherChargesApplicableForList =
    createAttributeList(otherChargesApplicableForValues);
final List<Map<String, dynamic>> noticeSectionTypeList = createAttributeList(
  noticeSectionTypeValues,
);
final List<Map<String, dynamic>> companyDocumentList = createAttributeList(
  companyDocumentValues,
);
final List<Map<String, dynamic>> taxTrackerNoticeStatus = createAttributeList(
  taxTrackerNoticeStatusValues,
);

final List<Map<String, dynamic>> taxTrackerRequestType = createAttributeList(
  taxTrackerRequestTypeValues,
);

final List<Map<String, dynamic>> taxTrackerOrderStatus = createAttributeList(
  taxTrackerOrderStatusValues,
);

final List<Map<String, dynamic>> taxTrackerAuthorityType = createAttributeList(
  taxTrackerAuthorityTypeValues,
);

final List<Map<String, dynamic>> taxTrackerGovernmentComplianceList =
    createAttributeList(taxTrackerGovernmentComplianceValues);

final List<Map<String, dynamic>> clientLoanReportStatus = createAttributeList(
  clientLoanReportStatusValues,
);
