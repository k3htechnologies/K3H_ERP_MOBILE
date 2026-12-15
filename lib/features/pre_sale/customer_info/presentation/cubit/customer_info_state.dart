part of 'customer_info_cubit.dart';

class CustomerInfoState extends BaseState {
  final List<PreSaleEnquiryModel> preSaleEnquiryList;
  final PreSaleEnquiryModel? currentPreSaleEnquiryDetails;
  final int totalNumberOfRecord;
  final int currentPage;
  final String currentSortColumn;
  final String currentSortDirection;
  final String searchText;
  final bool isFetchingEnquiryDetails;
  final String selectedNationality;
  final List<String> options = const ['Indian', 'NRI'];
  final ChannelPartnerModel? channelPartnerModel;
  final bool isFetchingChannelPartners;
  final bool isFromDashboard;
  final String filterByProjectNameText;
  final String filterByMobileNumberText;
  final String filterByBudgetText;
  final String filterByRequirementTypeText;
  final String filterSource;
  final String filterSubSource;
  final String filterChannelPartnerMobile;
  final String filterNationality;
  final String filterCurrentLocation;
  final String filterCustomerClassification;
  final String filterEthnicity;
  final String filterSalesAdvisor;
  final String filterSourcingManager;
  final String filterAccommodation;
  final String filterFollowUpDays;
  final String filterFinalStage;
  final DateTime? filterStartDate;
  final DateTime? filterEndDate;
  const CustomerInfoState({
    super.isLoading,
    required this.preSaleEnquiryList,
    required this.totalNumberOfRecord,
    required this.currentPage,
    required this.currentSortColumn,
    required this.currentSortDirection,
    required this.searchText,
    this.currentPreSaleEnquiryDetails,
    required this.isFetchingEnquiryDetails,
    this.selectedNationality = 'Indian',
    this.channelPartnerModel,
    required this.isFetchingChannelPartners,
    this.isFromDashboard = false,
    required this.filterByProjectNameText,
    required this.filterByMobileNumberText,
    required this.filterByBudgetText,
    required this.filterByRequirementTypeText,
    required this.filterSource,
    required this.filterSubSource,
    required this.filterChannelPartnerMobile,
    required this.filterNationality,
    required this.filterCurrentLocation,
    required this.filterCustomerClassification,
    required this.filterEthnicity,
    required this.filterSalesAdvisor,
    required this.filterSourcingManager,
    required this.filterAccommodation,
    required this.filterFollowUpDays,
    required this.filterFinalStage,
    this.filterStartDate,
    this.filterEndDate,
  });
  factory CustomerInfoState.initial() => CustomerInfoState(
    preSaleEnquiryList: [],
    totalNumberOfRecord: 0,
    currentPage: 1,
    currentSortColumn: '',
    currentSortDirection: '',
    searchText: '',
    currentPreSaleEnquiryDetails: null,
    isFetchingEnquiryDetails: false,
    selectedNationality: 'Indian',
    isFetchingChannelPartners: false,
    isFromDashboard: false,
    filterByProjectNameText: '',
    filterByMobileNumberText: '',
    filterByBudgetText: '',
    filterByRequirementTypeText: '',
    filterSource: '',
    filterSubSource: '',
    filterChannelPartnerMobile: '',
    filterNationality: '',
    filterCurrentLocation: '',
    filterCustomerClassification: '',
    filterEthnicity: '',
    filterSalesAdvisor: '',
    filterSourcingManager: '',
    filterAccommodation: '',
    filterFollowUpDays: '',
    filterFinalStage: '',
    filterStartDate: null,
    filterEndDate: null,
  );

  static const _noChange = Object();

  CustomerInfoState copyWith({
    bool? isLoading,
    List<PreSaleEnquiryModel>? preSaleEnquiryList,
    int? totalNumberOfRecord,
    int? currentPage,
    String? currentSortColumn,
    String? currentSortDirection,
    String? searchText,
    PreSaleEnquiryModel? currentPreSaleEnquiryDetails,
    bool? isFetchingEnquiryDetails,
    bool clearChannelPartner = false,
    String? selectedNationality,
    ChannelPartnerModel? channelPartnerModel,

    Object? isFetchingChannelPartners = _noChange,
    bool? isFromDashboard,
    String? filterByProjectNameText,
    String? filterByMobileNumberText,
    String? filterByBudgetText,
    String? filterByRequirementTypeText,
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
    String? filterFollowUpDays,
    String? filterFinalStage,
    Object? filterStartDate = _noChange,
    Object? filterEndDate = _noChange,
  }) {
    return CustomerInfoState(
      isLoading: isLoading ?? this.isLoading,
      preSaleEnquiryList: preSaleEnquiryList ?? this.preSaleEnquiryList,
      totalNumberOfRecord: totalNumberOfRecord ?? this.totalNumberOfRecord,
      currentPage: currentPage ?? this.currentPage,
      currentSortColumn: currentSortColumn ?? this.currentSortColumn,
      currentSortDirection: currentSortDirection ?? this.currentSortDirection,
      searchText: searchText ?? this.searchText,
      currentPreSaleEnquiryDetails:
          clearChannelPartner
              ? null
              : (currentPreSaleEnquiryDetails ??
                  this.currentPreSaleEnquiryDetails),
      isFetchingEnquiryDetails:
          isFetchingEnquiryDetails ?? this.isFetchingEnquiryDetails,
      selectedNationality: selectedNationality ?? this.selectedNationality,
      channelPartnerModel: channelPartnerModel ?? this.channelPartnerModel,
      isFetchingChannelPartners:
          isFetchingChannelPartners == _noChange
              ? this.isFetchingChannelPartners
              : isFetchingChannelPartners as bool,
      isFromDashboard: isFromDashboard ?? this.isFromDashboard,
      filterByProjectNameText:
          filterByProjectNameText ?? this.filterByProjectNameText,
      filterByMobileNumberText:
          filterByMobileNumberText ?? this.filterByMobileNumberText,
      filterByBudgetText: filterByBudgetText ?? this.filterByBudgetText,
      filterByRequirementTypeText:
          filterByRequirementTypeText ?? this.filterByRequirementTypeText,
      filterSource: filterSource ?? this.filterSource,
      filterSubSource: filterSubSource ?? this.filterSubSource,
      filterChannelPartnerMobile:
          filterChannelPartnerMobile ?? this.filterChannelPartnerMobile,

      filterNationality: filterNationality ?? this.filterNationality,

      filterCurrentLocation:
          filterCurrentLocation ?? this.filterCurrentLocation,

      filterCustomerClassification:
          filterCustomerClassification ?? this.filterCustomerClassification,

      filterEthnicity: filterEthnicity ?? this.filterEthnicity,

      filterSalesAdvisor: filterSalesAdvisor ?? this.filterSalesAdvisor,

      filterSourcingManager:
          filterSourcingManager ?? this.filterSourcingManager,

      filterAccommodation: filterAccommodation ?? this.filterAccommodation,

      filterFollowUpDays: filterFollowUpDays ?? this.filterFollowUpDays,

      filterFinalStage: filterFinalStage ?? this.filterFinalStage,

      filterStartDate:
          filterStartDate == _noChange
              ? this.filterStartDate
              : filterStartDate as DateTime?,

      filterEndDate:
          filterEndDate == _noChange
              ? this.filterEndDate
              : filterEndDate as DateTime?,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    preSaleEnquiryList,
    totalNumberOfRecord,
    currentPage,
    searchText,
    currentSortColumn,
    currentSortDirection,
    currentPreSaleEnquiryDetails,
    isFetchingEnquiryDetails,
    selectedNationality,
    isFetchingChannelPartners,
    channelPartnerModel,
    isFromDashboard,
    filterByProjectNameText,
    filterByMobileNumberText,
    filterByBudgetText,
    filterByRequirementTypeText,
    filterSource,
    filterSubSource,
    filterChannelPartnerMobile,
    filterNationality,
    filterCurrentLocation,
    filterCustomerClassification,
    filterEthnicity,
    filterSalesAdvisor,
    filterSourcingManager,
    filterAccommodation,
    filterFollowUpDays,
    filterFinalStage,
    filterStartDate,
    filterEndDate,
  ];
}
