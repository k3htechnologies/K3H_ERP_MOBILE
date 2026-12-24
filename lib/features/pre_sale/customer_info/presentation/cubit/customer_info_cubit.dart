import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:k3h_erp_app/core/base_state.dart';
import 'package:k3h_erp_app/core/models/village.model.dart';
import 'package:k3h_erp_app/core/repository/utils.repository.dart';
import 'package:k3h_erp_app/di/app_dependencies.dart';
import 'package:k3h_erp_app/features/channel_partner_module/channel_partner/data/model/channel_partner.model.dart';
import 'package:k3h_erp_app/features/channel_partner_module/channel_partner/data/repository/channel_partner.repository.dart';
import 'package:k3h_erp_app/features/pre_sale/customer_info/data/model/customer_info.model.dart';
import 'package:k3h_erp_app/features/pre_sale/customer_info/data/repository/customer_info.repository.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/utils/dialog_helper.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';

part 'customer_info_state.dart';

class CustomerInfoCubit extends Cubit<CustomerInfoState> {
  CustomerInfoCubit() : super(CustomerInfoState.initial());

  // REPOSITORY
  final CustomerInfoRepository _customerInfoRepository =
      serviceLocator<CustomerInfoRepository>();

  final ChannelPartnerRepository _channelPartnerRepository =
      serviceLocator<ChannelPartnerRepository>();

  final UtilsRepository _utilsRepository = serviceLocator<UtilsRepository>();

  // CLEAR PRE SALE ENQUIRY MODEL
  void clearsearchPreSaleEnquiry() {
    emit(
      state.copyWith(
        clearChannelPartner: true,
        clearChannelPartnerModel: true,
        selectedNationality: null,
      ),
    );
  }

  Future searchPreSaleEnquiry(BuildContext context, String value) async {
    emit(
      state.copyWith(searchText: value, preSaleEnquiryList: [], currentPage: 1),
    );
    await getPreSaleEnquiryList(context, 1);
  }

  Future applyCustomerInfoFilterAndSort({
    required BuildContext context,
    String? employeeName,
    String? projectName,
    String? mobileNumber,
    String? budget,
    String? requirementType,
    String? filterSource,
    String? filterSubSource,
    String? filterChannelPartnerMobile,
    String? filterNationality,
    String? filterCurrentLocation,
    String? filterCustomerClassification,
    String? filterEthnicity,
    String? filterSalesAdvisor,
    String? filterSourcingManager,
    String? filterAccommodation,
    String? filterFinalStage,
    DateTime? filterStartDate,
    DateTime? filterEndDate,
    String? sortColumn,
    String? sortDirection,
    bool? isClear,
  }) async {
    if (isClear ?? false) {
      emit(
        state.copyWith(
          searchText: "",
          filterByProjectNameText: "",
          filterByMobileNumberText: "",
          filterByBudgetText: "",
          filterByRequirementTypeText: "",
          filterSource: "",
          filterSubSource: "",
          filterChannelPartnerMobile: "",
          filterNationality: "",
          filterCurrentLocation: "",
          filterCustomerClassification: "",
          filterEthnicity: "",
          filterSalesAdvisor: "",
          filterSourcingManager: "",
          filterAccommodation: "",
          filterFinalStage: "",
          filterStartDate: null,
          filterEndDate: null,
          currentSortColumn: "Created Date",
          currentSortDirection: "DESC",
          preSaleEnquiryList: [],
        ),
      );
    } else {
      emit(
        state.copyWith(
          searchText: employeeName ?? state.searchText,
          filterByProjectNameText: projectName ?? state.filterByProjectNameText,
          filterByMobileNumberText:
              mobileNumber ?? state.filterByMobileNumberText,
          filterByBudgetText: budget ?? state.filterByBudgetText,
          filterByRequirementTypeText:
              requirementType ?? state.filterByRequirementTypeText,
          filterSource: filterSource ?? state.filterSource,
          filterSubSource: filterSubSource ?? state.filterSubSource,
          filterChannelPartnerMobile:
              filterChannelPartnerMobile ?? state.filterChannelPartnerMobile,
          filterNationality: filterNationality ?? state.filterNationality,
          filterCurrentLocation:
              filterCurrentLocation ?? state.filterCurrentLocation,
          filterCustomerClassification:
              filterCustomerClassification ??
              state.filterCustomerClassification,
          filterEthnicity: filterEthnicity ?? state.filterEthnicity,
          filterSalesAdvisor: filterSalesAdvisor ?? state.filterSalesAdvisor,
          filterSourcingManager:
              filterSourcingManager ?? state.filterSourcingManager,
          filterAccommodation: filterAccommodation ?? state.filterAccommodation,
          filterFinalStage: filterFinalStage ?? state.filterFinalStage,
          filterStartDate: filterStartDate,
          filterEndDate: filterEndDate,
          currentSortColumn: sortColumn ?? state.currentSortColumn,
          currentSortDirection: sortDirection ?? state.currentSortDirection,
          preSaleEnquiryList: [],
        ),
      );
    }
    await getPreSaleEnquiryList(context, 1);
  }

  int updateCustomerInfoFilterCount(CustomerInfoState state) {
    final hasSort =
        state.currentSortColumn == "Full Name" &&
        (state.currentSortDirection == "ASC" ||
            state.currentSortDirection == "DESC");
    return getActiveFilterCount([
      state.searchText.trim().isNotEmpty,
      state.filterByProjectNameText.trim().isNotEmpty,
      state.filterByMobileNumberText.trim().isNotEmpty,
      state.filterByBudgetText.trim().isNotEmpty,
      state.filterByRequirementTypeText.trim().isNotEmpty,
      state.filterSource.trim().isNotEmpty,
      state.filterSubSource.trim().isNotEmpty,
      state.filterChannelPartnerMobile.trim().isNotEmpty,
      state.filterNationality.trim().isNotEmpty,
      state.filterCurrentLocation.trim().isNotEmpty,
      state.filterCustomerClassification.trim().isNotEmpty,
      state.filterEthnicity.trim().isNotEmpty,
      state.filterSalesAdvisor.trim().isNotEmpty,
      state.filterSourcingManager.trim().isNotEmpty,
      state.filterAccommodation.trim().isNotEmpty,
      state.filterFinalStage.trim().isNotEmpty,
      state.filterStartDate != null,
      state.filterEndDate != null,
      hasSort,
    ]);
  }

  // GET CUSTOMER INFO LIST
  Future getPreSaleEnquiryList(BuildContext context, int pageNumber) async {
    emit(state.copyWith(isLoading: true));

    var result = await _customerInfoRepository.getPreSaleEnquiryList(
      pageNumber: pageNumber,
      pageSize: 10,
      queryParams: {
        "Name": state.searchText,
        "ProjectName": state.filterByProjectNameText,
        "MobileNumber": state.filterByMobileNumberText,
        "Budget": state.filterByBudgetText,
        "RequirementType": state.filterByRequirementTypeText,
        "Source": state.filterSource,
        "SubSource": state.filterSubSource,
        "ChannelPartnerMobileNumber": state.filterChannelPartnerMobile,
        "Nationality": state.filterNationality,
        "CurrentLocation": state.filterCurrentLocation,
        "CustomerClassification": state.filterCustomerClassification,
        "Ethnicity": state.filterEthnicity,
        "SalesAdvisor": state.filterSalesAdvisor,
        "SourcingManager": state.filterSourcingManager,
        "Accommodation": state.filterAccommodation,
        "FinalStage": state.filterFinalStage,

        "FromDate": state.filterStartDate?.toIso8601String(),
        "ToDate": state.filterEndDate?.toIso8601String(),
        "IsCheckPermission": true,
        "SortBy": "${state.currentSortColumn} ${state.currentSortDirection}",
      },
    );

    result.fold(
      (failure) {
        emit(state.copyWith(isLoading: false));
        showErrorMessage(context, 'Error', failure.message);
      },
      (response) {
        final List<PreSaleEnquiryModel> newData =
            List<PreSaleEnquiryModel>.from(response['data'] ?? []);

        final List<PreSaleEnquiryModel> updatedList =
            pageNumber == 1
                ? newData
                : [...state.preSaleEnquiryList, ...newData];
        emit(
          state.copyWith(
            preSaleEnquiryList: updatedList,
            isLoading: false,
            totalNumberOfRecord: response["totalNumberOfRecord"],
            currentPage: pageNumber,
          ),
        );
      },
    );
  }

  Future<void> getPreSaleEnquiryById({required int preSaleEnquiryId}) async {
    emit(state.copyWith(isFetchingEnquiryDetails: true));

    final queryParams = {"PreSaleEnquiryId": preSaleEnquiryId};

    final result = await _customerInfoRepository.getPreSaleEnquiryList(
      pageNumber: 1,
      pageSize: 1,
      queryParams: queryParams,
    );

    result.fold(
      (failure) {
        emit(
          state.copyWith(
            isFetchingEnquiryDetails: false,
            currentPreSaleEnquiryDetails: null,
          ),
        );
      },
      (response) {
        /// IMPORTANT: Repository already returns List<EnquiryModel>
        final List<PreSaleEnquiryModel> dataList =
            (response['data'] as List?)?.cast<PreSaleEnquiryModel>() ?? [];

        if (dataList.isNotEmpty) {
          final updatedEnquiry = dataList.first;

          emit(
            state.copyWith(
              currentPreSaleEnquiryDetails: updatedEnquiry,
              isFetchingEnquiryDetails: false,
            ),
          );
        } else {
          emit(
            state.copyWith(
              isFetchingEnquiryDetails: false,
              currentPreSaleEnquiryDetails: null,
            ),
          );
        }
      },
    );
  }

  Future<void> addPreSaleEnquiry({
    required BuildContext context,
    required int projectId,
    required String name,
    required String mobileNumberCountryCode,
    required String mobileNumber,
    required String emailId,
    DateTime? dateOfBirth,
    required String accommodation,
    required String occupationType,
    required String source,
    required String subSource,
    required String subSubSource,
    int? referralProjectId,
    int? referralInventoryFlatId,
    int? loyaltyProjectId,
    int? loyaltyInventoryFlatId,
    int? employeeReferenceEmployeeId,
    int? channelPartnerTeamMemberId,
    String? channelPartnerTeamMemberName,
    String? channelPartnerTeamMemberMobileNumber,
    String? channelPartnerTeamMemberMobileNumberCountryCode,
    String? channelPartnerTeamMemberEmailId,
    required String nationality,
    required String countryOfResidence,
    required String cityOfResidence,
    required String currentLocation,
    required String villageMasterId,
    required String possessionType,
    required double areaPreferred,
    required String desiredFloorBand,
    required String budget,
    required String requirement,
    required String requirementType,
    required String customerClassification,
    required String sourceOfFunding,
    required String ethnicity,
    required String finalStage,
    required String finalStageDetail,
    DateTime? enquiryDate,
    DateTime? nextFollowUpDate,
    required int salesAdvisorId,
    required int sourcingManagerId,
    required String remark,
    required String timeline,
    required String otp,
    required bool isIndian,
  }) async {
    DialogHelper.showProcessingOverlay(context);

    final Map<String, dynamic> payload = {
      "EnquiryId": 0,
      "ProjectId": projectId,
      "Name": name,
      "MobileNumberCountryCode": mobileNumberCountryCode,
      "MobileNumber": mobileNumber,
      "EmailId": emailId,

      if (dateOfBirth != null) "DateOfBirth": dateOfBirth.toIso8601String(),

      "Accommodation": accommodation,
      "OccupationType": occupationType,
      "Source": source,
      "SubSource": subSource,
      "SubSubSource": subSubSource,

      if (referralProjectId != null) "ReferralProjectId": referralProjectId,

      if (referralInventoryFlatId != null)
        "ReferralInventoryFlatId": referralInventoryFlatId,

      if (loyaltyProjectId != null) "LoyaltyProjectId": loyaltyProjectId,

      if (loyaltyInventoryFlatId != null)
        "LoyaltyInventoryFlatId": loyaltyInventoryFlatId,

      if (employeeReferenceEmployeeId != null)
        "EmployeeReferenceEmployeeId": employeeReferenceEmployeeId,

      if (channelPartnerTeamMemberId != null)
        "ChannelPartnerTeamMemberId": channelPartnerTeamMemberId,

      if (channelPartnerTeamMemberId == null)
        "ChannelPartnerTeamMemberName": channelPartnerTeamMemberName ?? "",

      if (channelPartnerTeamMemberId == null)
        "ChannelPartnerTeamMemberMobileNumber":
            channelPartnerTeamMemberMobileNumber ?? "",

      if (channelPartnerTeamMemberId == null)
        "ChannelPartnerTeamMemberMobileNumberCountryCode":
            channelPartnerTeamMemberMobileNumberCountryCode ?? "",

      if (channelPartnerTeamMemberId == null)
        "ChannelPartnerTeamMemberEmailId":
            channelPartnerTeamMemberEmailId ?? "",

      "Nationality": nationality,
      "CountryOfResidence": countryOfResidence,
      "CityOfResidence": cityOfResidence,
      "CurrentLocation": currentLocation,
      "VillageMasterId": villageMasterId,
      "PossessionType": possessionType,
      "AreaPreferred": areaPreferred,
      "DesiredFloorBand": desiredFloorBand,
      "Budget": budget,
      "Requirement": requirement,
      "RequirementType": requirementType,
      "CustomerClassification": customerClassification,
      "SourceOfFunding": sourceOfFunding,
      "Ethnicity": ethnicity,
      "FinalStage": finalStage,
      "FinalStageDetail": finalStageDetail,
      "EnquiryDate": enquiryDate?.toIso8601String(),
      "NextFollowUpDate": nextFollowUpDate?.toIso8601String(),

      "SalesAdvisorId": salesAdvisorId,
      "SourcingManagerId": sourcingManagerId,
      "Remark": remark,
      "Timeline": timeline,
      "OTP": otp,
    };

    final result = await _customerInfoRepository.addUpdatePreSaleEnquiry(
      body: payload,
    );

    goRouter.pop();

    result.fold(
      (failure) {
        showErrorMessage(context, 'Error', failure.message);
      },
      (response) async {
        emit(state.copyWith(searchText: ""));
        await getPreSaleEnquiryList(context, 1);

        if (!context.mounted) return;

        showSuccessMessage(context, subTitle: response['message']);

        if (goRouter.canPop()) {
          goRouter.pop();
        }
      },
    );
  }

  Future<void> updatePreSaleEnquiry({
    required BuildContext context,
    required int index,
    required int preSaleEnquiryId,
    required String uniqueKey,
    required int projectId,
    required String name,
    required String mobileNumberCountryCode,
    required String mobileNumber,
    required String emailId,
    DateTime? dateOfBirth,
    required String accommodation,
    required String occupationType,
    required String source,
    required String subSource,
    required String subSubSource,
    int? referralProjectId,
    int? referralInventoryFlatId,
    int? loyaltyProjectId,
    int? loyaltyInventoryFlatId,
    int? employeeReferenceEmployeeId,
    int? channelPartnerTeamMemberId,
    String? channelPartnerTeamMemberName,
    String? channelPartnerTeamMemberMobileNumber,
    String? channelPartnerTeamMemberMobileNumberCountryCode,
    String? channelPartnerTeamMemberEmailId,
    required String nationality,
    required String countryOfResidence,
    required String cityOfResidence,
    required String currentLocation,
    required String villageMasterId,
    required String possessionType,
    required double areaPreferred,
    required String desiredFloorBand,
    required String budget,
    required String requirement,
    required String requirementType,
    required String customerClassification,
    required String sourceOfFunding,
    required String ethnicity,
    required String finalStage,
    required String finalStageDetail,
    DateTime? enquiryDate,
    DateTime? nextFollowUpDate,
    required int salesAdvisorId,
    required int sourcingManagerId,
    required String remark,
    required String timeline,
    required String otp,
  }) async {
    DialogHelper.showProcessingOverlay(context);

    final Map<String, dynamic> payload = {
      "PreSaleEnquiryId": preSaleEnquiryId,
      "Uniquekey": uniqueKey,
      "ProjectId": projectId,
      "Name": name,
      "MobileNumberCountryCode": mobileNumberCountryCode,
      "MobileNumber": mobileNumber,
      "EmailId": emailId,

      if (dateOfBirth != null) "DateOfBirth": dateOfBirth.toIso8601String(),

      "Accommodation": accommodation,
      "OccupationType": occupationType,
      "Source": source,
      "SubSource": subSource,
      "SubSubSource": subSubSource,

      if (referralProjectId != null) "ReferralProjectId": referralProjectId,

      if (referralInventoryFlatId != null)
        "ReferralInventoryFlatId": referralInventoryFlatId,

      if (loyaltyProjectId != null) "LoyaltyProjectId": loyaltyProjectId,

      if (loyaltyInventoryFlatId != null)
        "LoyaltyInventoryFlatId": loyaltyInventoryFlatId,

      if (employeeReferenceEmployeeId != null)
        "EmployeeReferenceEmployeeId": employeeReferenceEmployeeId,

      if (channelPartnerTeamMemberId != null)
        "ChannelPartnerTeamMemberId": channelPartnerTeamMemberId,

      if (channelPartnerTeamMemberId == null)
        "ChannelPartnerTeamMemberName": channelPartnerTeamMemberName ?? "",

      if (channelPartnerTeamMemberId == null)
        "ChannelPartnerTeamMemberMobileNumber":
            channelPartnerTeamMemberMobileNumber ?? "",

      if (channelPartnerTeamMemberId == null)
        "ChannelPartnerTeamMemberMobileNumberCountryCode":
            channelPartnerTeamMemberMobileNumberCountryCode ?? "",

      if (channelPartnerTeamMemberId == null)
        "ChannelPartnerTeamMemberEmailId":
            channelPartnerTeamMemberEmailId ?? "",

      "Nationality": nationality,
      "CountryOfResidence": countryOfResidence,
      "CityOfResidence": cityOfResidence,
      "CurrentLocation": currentLocation,
      "VillageMasterId": villageMasterId,
      "PossessionType": possessionType,
      "AreaPreferred": areaPreferred,
      "DesiredFloorBand": desiredFloorBand,
      "Budget": budget,
      "Requirement": requirement,
      "RequirementType": requirementType,
      "CustomerClassification": customerClassification,
      "SourceOfFunding": sourceOfFunding,
      "Ethnicity": ethnicity,
      "FinalStage": finalStage,
      "FinalStageDetail": finalStageDetail,

      if (enquiryDate != null) "EnquiryDate": enquiryDate.toIso8601String(),

      if (nextFollowUpDate != null)
        "NextFollowUpDate": nextFollowUpDate.toIso8601String(),

      "SalesAdvisorId": salesAdvisorId,
      "SourcingManagerId": sourcingManagerId,
      "Remark": remark,
      "Timeline": timeline,
      "OTP": otp,
    };

    final result = await _customerInfoRepository.addUpdatePreSaleEnquiry(
      body: payload,
    );

    goRouter.pop();

    result.fold(
      (failure) {
        showErrorMessage(context, 'Error', failure.message);
      },
      (response) {
        goRouter.pop();
        final updatedBuilding = response['data'][0] as PreSaleEnquiryModel;
        if (state.preSaleEnquiryList.isNotEmpty &&
            index < state.preSaleEnquiryList.length) {
          final updatedList = List<PreSaleEnquiryModel>.from(
            state.preSaleEnquiryList,
          );
          updatedList[index] = updatedBuilding;
          emit(state.copyWith(preSaleEnquiryList: updatedList));
        }
        showSuccessMessage(context, subTitle: response['message']);
      },
    );
  }

  Future<List<PreSaleEnquiryModel>> fetchPreSaleEnquiryByMobileNo({
    required String value,
    required String mobileNumberCountryCode,
  }) async {
    final result = await _customerInfoRepository.getPreSaleEnquiryList(
      pageNumber: 1,
      pageSize: 1,
      queryParams: {
        "MobileNumber": value,
        "IsCheckPermission": true,
        "MobileNumberCountryCode": mobileNumberCountryCode,
        "NotCheckFinalStage": "LOST,BOOKING DONE,CANCELLED",
      },
    );

    return result.fold((failure) => [], (response) {
      final enquiry = response['data'] as List<PreSaleEnquiryModel>;

      return enquiry;
    });
  }

  // NATIONALITY SELECTION FOR RADIO BUTTONS
  void onSelectedOptionChanged(String value) {
    emit(state.copyWith(selectedNationality: value));
  }

  // FETCH PRE SALE ENQUIRY LIST FOR DROPDOWN
  Future<List<ChannelPartnerModel>> fetchChannelPartners(
    int pageNumber, {
    String? value,
  }) async {
    emit(state.copyWith(isFetchingChannelPartners: true));
    final result = await _channelPartnerRepository.getChannelPartnerList(
      pageNumber: pageNumber,
      pageSize: 10,
      queryParams: {
        "SystemGeneratedCode": value ?? "",
        "IsCheckPermission": false,
      },
    );

    return result.fold((failure) => [], (response) {
      final partners = response['data'] as List<ChannelPartnerModel>;

      ///  Auto store first partner when searching by mobile
      if (partners.isNotEmpty && value != null && value.isNotEmpty) {
        emit(state.copyWith(channelPartnerModel: partners.first));
      }
      emit(state.copyWith(isFetchingChannelPartners: false));

      return partners;
    });
  }

  Future<List<ChannelPartnerModel>> fetchChannelPartnersByMobile(
    String? value,
  ) async {
    final result = await _channelPartnerRepository.getChannelPartnerList(
      pageNumber: 1,
      pageSize: 10,
      queryParams: {"MobileNumber": value ?? "", "IsCheckPermission": false},
    );

    return result.fold((failure) => [], (response) {
      final partners = response['data'] as List<ChannelPartnerModel>;

      return partners;
    });
  }

  // FETCH VILLAGES LIST FOR DROPDOWN
  Future<Map<String, dynamic>> fetchVillages(
    int pageNumber, {
    String? value,
  }) async {
    final result = await _utilsRepository.getVillageList(
      pageNumber: pageNumber,
      pageSize: 15,
      queryParams:
          value != null && value.isNotEmpty ? {"VillageName": value} : {},
    );

    return result.fold(
      (failure) => {
        "itemList": <Map<String, dynamic>>[],
        "totalNumberOfRecord": 0,
      },
      (response) {
        final villages = response['data'] as List<VillageModel>;

        return {
          "itemList":
              villages.map((village) {
                return {
                  "zAttributesId": village.villageMasterId,
                  "DisplayName": village.villageName,
                };
              }).toList(),
          "totalNumberOfRecord": response['totalNumberOfRecord'] ?? 0,
        };
      },
    );
  }

  Future<void> sendCustomerInfo({
    required BuildContext context,
    required int index,
    required int preSaleEnquiryId,
    required String uniqueKey,
    required int projectId,
    required String name,
    required String mobileNumberCountryCode,
    required String mobileNumber,
    required String emailId,
    DateTime? dateOfBirth,
    required String accommodation,
    required String occupationType,
    required String source,
    required String subSource,
    required String subSubSource,
    int? referralProjectId,
    int? referralInventoryFlatId,
    int? loyaltyProjectId,
    int? loyaltyInventoryFlatId,
    int? employeeReferenceEmployeeId,
    int? channelPartnerTeamMemberId,
    String? channelPartnerTeamMemberName,
    String? channelPartnerTeamMemberMobileNumber,
    String? channelPartnerTeamMemberMobileNumberCountryCode,
    String? channelPartnerTeamMemberEmailId,
    required String nationality,
    required String countryOfResidence,
    required String cityOfResidence,
    required String currentLocation,
    required String villageMasterId,
    required String possessionType,
    required double areaPreferred,
    required String desiredFloorBand,
    required String budget,
    required String requirement,
    required String requirementType,
    required String customerClassification,
    required String sourceOfFunding,
    required String ethnicity,
    required String finalStage,
    required String finalStageDetail,
    DateTime? enquiryDate,
    DateTime? nextFollowUpDate,
    required int salesAdvisorId,
    required int sourcingManagerId,
    required String remark,
    required String timeline,
    required String otp,
    required bool isSend,
  }) async {
    DialogHelper.showProcessingOverlay(context);

    final Map<String, dynamic> payload = {
      "PreSaleEnquiryId": preSaleEnquiryId,
      "Uniquekey": uniqueKey,
      "ProjectId": projectId,
      "Name": name,
      "MobileNumberCountryCode": mobileNumberCountryCode,
      "MobileNumber": mobileNumber,
      "EmailId": emailId,

      if (dateOfBirth != null) "DateOfBirth": dateOfBirth.toIso8601String(),

      "Accommodation": accommodation,
      "OccupationType": occupationType,
      "Source": source,
      "SubSource": subSource,
      "SubSubSource": subSubSource,

      if (referralProjectId != null) "ReferralProjectId": referralProjectId,

      if (referralInventoryFlatId != null)
        "ReferralInventoryFlatId": referralInventoryFlatId,

      if (loyaltyProjectId != null) "LoyaltyProjectId": loyaltyProjectId,

      if (loyaltyInventoryFlatId != null)
        "LoyaltyInventoryFlatId": loyaltyInventoryFlatId,

      if (employeeReferenceEmployeeId != null)
        "EmployeeReferenceEmployeeId": employeeReferenceEmployeeId,

      if (channelPartnerTeamMemberId != null)
        "ChannelPartnerTeamMemberId": channelPartnerTeamMemberId,

      if (channelPartnerTeamMemberId == null)
        "ChannelPartnerTeamMemberName": channelPartnerTeamMemberName ?? "",

      if (channelPartnerTeamMemberId == null)
        "ChannelPartnerTeamMemberMobileNumber":
            channelPartnerTeamMemberMobileNumber ?? "",

      if (channelPartnerTeamMemberId == null)
        "ChannelPartnerTeamMemberMobileNumberCountryCode":
            channelPartnerTeamMemberMobileNumberCountryCode ?? "",

      if (channelPartnerTeamMemberId == null)
        "ChannelPartnerTeamMemberEmailId":
            channelPartnerTeamMemberEmailId ?? "",

      "Nationality": nationality,
      "CountryOfResidence": countryOfResidence,
      "CityOfResidence": cityOfResidence,
      "CurrentLocation": currentLocation,
      "VillageMasterId": villageMasterId,
      "PossessionType": possessionType,
      "AreaPreferred": areaPreferred,
      "DesiredFloorBand": desiredFloorBand,
      "Budget": budget,
      "Requirement": requirement,
      "RequirementType": requirementType,
      "CustomerClassification": customerClassification,
      "SourceOfFunding": sourceOfFunding,
      "Ethnicity": ethnicity,
      "FinalStage": finalStage,
      "FinalStageDetail": finalStageDetail,

      if (enquiryDate != null) "EnquiryDate": enquiryDate.toIso8601String(),

      if (nextFollowUpDate != null)
        "NextFollowUpDate": nextFollowUpDate.toIso8601String(),

      "SalesAdvisorId": salesAdvisorId,
      "SourcingManagerId": sourcingManagerId,
      "Remark": remark,
      "Timeline": timeline,
      "OTP": otp,
      "isSend": true,
    };

    final result = await _customerInfoRepository.addUpdatePreSaleEnquiry(
      body: payload,
    );

    goRouter.pop();

    result.fold(
      (failure) {
        showErrorMessage(context, 'Error', failure.message);
      },
      (response) {
        goRouter.pop();
        final updatedBuilding = response['data'][0] as PreSaleEnquiryModel;
        if (state.preSaleEnquiryList.isNotEmpty &&
            index < state.preSaleEnquiryList.length) {
          final updatedList = List<PreSaleEnquiryModel>.from(
            state.preSaleEnquiryList,
          );
          updatedList[index] = updatedBuilding;
          emit(state.copyWith(preSaleEnquiryList: updatedList));
        }
        showSuccessMessage(context, subTitle: response['message']);
      },
    );
  }

  Future exportExcelPdf(BuildContext context, String exportType) async {
    if (state.totalNumberOfRecord == 0) {
      showErrorMessage(context, "Error", "No Data Found.");
      return;
    }
    DialogHelper.showProcessingOverlay(context);
    final result = await _customerInfoRepository.exportPreSaleEnquiry(
      pageNumber: 1,
      pageSize: state.totalNumberOfRecord,
      queryParams: {"ExportType": exportType, "BuildingName": state.searchText},
    );
    goRouter.pop();
    result.fold(
      (failure) {
        showErrorMessage(context, "Error", failure.message);
      },
      (success) {
        showSuccessMessage(
          context,
          subTitle: 'Successfully Exported as $exportType',
        );
        exportExcelOrPdfMobile(
          success["data"],
          exportType.toLowerCase() == "pdf"
              ? "Pre Sale Enquiry_${DateTime.now()}.pdf"
              : "Pre Sale Enquiry_${DateTime.now()}.xlsx",
        );
      },
    );
  }
}
