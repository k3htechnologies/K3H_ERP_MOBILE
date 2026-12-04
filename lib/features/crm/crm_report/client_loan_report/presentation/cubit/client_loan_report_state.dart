part of 'client_loan_report_cubit.dart';

final class ClientLoanReportState extends BaseState {
  final List<ClientLoanReportModel> clientLoanReportList;
  final int totalNumberOfRecord;
  final int currentPage;
  final String searchText;
  final String currentSortColumn;
  final String currentSortDirection;
  final String filterByApplicantName;
  final String filterByApplicantMobileNumber;
  final String filterBuildingNumberC;
  final String filterWing;
  final String filterFloor;
  final String filterUnitNumber;
  final int filterAgreementValue;
  final String filterStatus;
  const ClientLoanReportState({
    super.isLoading,
    required this.clientLoanReportList,
    required this.totalNumberOfRecord,
    required this.currentPage,
    required this.searchText,
    required this.currentSortColumn,
    required this.currentSortDirection,
    required this.filterByApplicantName,
    required this.filterByApplicantMobileNumber,
    required this.filterBuildingNumberC,
    required this.filterWing,
    required this.filterFloor,
    required this.filterUnitNumber,
    required this.filterAgreementValue,
    required this.filterStatus,
  });

  factory ClientLoanReportState.initial() => ClientLoanReportState(
    isLoading: true,
    clientLoanReportList: [],
    totalNumberOfRecord: 0,
    currentPage: 0,
    searchText: '',
    currentSortColumn: '',
    currentSortDirection: '',
    filterByApplicantName: '',
    filterByApplicantMobileNumber: '',
    filterBuildingNumberC: '',
    filterWing: '',
    filterFloor: '',
    filterUnitNumber: '',
    filterAgreementValue: 0,
    filterStatus: '',
  );
  ClientLoanReportState copyWith({
    bool? isLoading,
    List<ClientLoanReportModel>? clientLoanReportList,
    int? totalNumberOfRecord,
    int? currentPage,
    String? searchText,
    String? currentSortColumn,
    String? currentSortDirection,
    String? filterByApplicantName,
    String? filterByApplicantMobileNumber,
    String? filterBuildingNumberC,
    String? filterWing,
    String? filterFloor,
    String? filterUnitNumber,
    int? filterAgreementValue,
    String? filterStatus,
  }) {
    return ClientLoanReportState(
      isLoading: isLoading ?? this.isLoading,
      clientLoanReportList: clientLoanReportList ?? this.clientLoanReportList,
      totalNumberOfRecord: totalNumberOfRecord ?? this.totalNumberOfRecord,
      currentPage: currentPage ?? this.currentPage,
      searchText: searchText ?? this.searchText,
      currentSortColumn: currentSortColumn ?? this.currentSortColumn,
      currentSortDirection: currentSortDirection ?? this.currentSortDirection,
      filterByApplicantName:
          filterByApplicantName ?? this.filterByApplicantName,
      filterByApplicantMobileNumber:
          filterByApplicantMobileNumber ?? this.filterByApplicantMobileNumber,
      filterBuildingNumberC:
          filterBuildingNumberC ?? this.filterBuildingNumberC,
      filterWing: filterWing ?? this.filterWing,
      filterFloor: filterFloor ?? this.filterFloor,
      filterUnitNumber: filterUnitNumber ?? this.filterUnitNumber,
      filterAgreementValue: filterAgreementValue ?? this.filterAgreementValue,
      filterStatus: filterStatus ?? this.filterStatus,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    clientLoanReportList,
    totalNumberOfRecord,
    currentPage,
    searchText,
    currentSortColumn,
    currentSortDirection,
    filterByApplicantName,
    filterByApplicantMobileNumber,
    filterBuildingNumberC,
    filterWing,
    filterFloor,
    filterUnitNumber,
    filterAgreementValue,
    filterStatus,
  ];
}
