part of 'material_requisition_cubit.dart';

final class MaterialRequisitionState extends BaseState {
  final List<MaterialRequisitionModel> materialRequisitionList;
  final List<MaterialRequisitionDetailModel> materialList;
  final int totalNumberOfRecord;
  final String searchText;
  final int currentPage;
  final MaterialRequisitionModel? materialRequisitionOverview;
  final int filterByProjectId;
  final String filterByMaterialRequisitionStatus;
  final DateTime? filterByFromDate;
  final DateTime? filterByToDate;
  final String filterByCompanyName;
  final String filterByDepartment;
  final String filterByMrApprovalStatus;
  final String filterByType;
  final String currentSortColumn;
  final String currentSortDirection;
  final List<MaterialRequisitionStagesSummaryModel>
  materialRequisitionStagesSummaryList;
  final String searchTextSummary;

  const MaterialRequisitionState({
    super.isLoading,
    required this.materialRequisitionList,
    required this.totalNumberOfRecord,
    required this.currentPage,
    required this.searchText,
    required this.materialList,
    required this.materialRequisitionOverview,
    required this.filterByProjectId,
    required this.filterByMaterialRequisitionStatus,
    required this.filterByCompanyName,
    required this.filterByDepartment,
    required this.filterByMrApprovalStatus,
    required this.filterByType,
    required this.filterByFromDate,
    required this.filterByToDate,
    required this.currentSortColumn,
    required this.currentSortDirection,
    required this.materialRequisitionStagesSummaryList,
    required this.searchTextSummary,
  });
  factory MaterialRequisitionState.initial() {
    return const MaterialRequisitionState(
      isLoading: false,
      materialRequisitionList: [],
      materialList: [],
      totalNumberOfRecord: 0,
      currentPage: 1,
      searchText: "",
      materialRequisitionOverview: null,
      filterByProjectId: 0,
      filterByMaterialRequisitionStatus: "",
      filterByCompanyName: "",
      filterByDepartment: "",
      filterByMrApprovalStatus: "",
      filterByType: "",
      filterByFromDate: null,
      filterByToDate: null,
      currentSortColumn: '',
      currentSortDirection: '',
      materialRequisitionStagesSummaryList: [],
      searchTextSummary: '',
    );
  }
  static const _noChange = Object();
  MaterialRequisitionState copyWith({
    bool? isLoading,
    List<MaterialRequisitionModel>? materialRequisitionList,
    List<MaterialRequisitionDetailModel>? materialList,
    int? totalNumberOfRecord,
    int? currentPage,
    String? searchText,
    MaterialRequisitionModel? materialRequisitionOverview,
    String? currentSortColumn,
    String? currentSortDirection,
    Object? filterByProjectId = _noChange,
    Object? filterByMaterialRequisitionStatus = _noChange,
    Object? filterByFromDate = _noChange,
    Object? filterByToDate = _noChange,
    Object? filterByCompanyName = _noChange,
    Object? filterByDepartment = _noChange,
    Object? filterByMrApprovalStatus = _noChange,
    Object? filterByType = _noChange,
    List<MaterialRequisitionStagesSummaryModel>?
    materialRequisitionStagesSummaryList,
    String? searchTextSummary,
  }) {
    return MaterialRequisitionState(
      isLoading: isLoading ?? this.isLoading,
      materialRequisitionList:
          materialRequisitionList ?? this.materialRequisitionList,
      currentPage: currentPage ?? this.currentPage,
      totalNumberOfRecord: totalNumberOfRecord ?? this.totalNumberOfRecord,
      searchText: searchText ?? this.searchText,
      materialList: materialList ?? this.materialList,
      materialRequisitionOverview:
          materialRequisitionOverview ?? this.materialRequisitionOverview,
      filterByProjectId:
          filterByProjectId == _noChange
              ? this.filterByProjectId
              : filterByProjectId as int? ?? 0,
      filterByMaterialRequisitionStatus:
          filterByMaterialRequisitionStatus == _noChange
              ? this.filterByMaterialRequisitionStatus
              : filterByMaterialRequisitionStatus as String? ?? "",
      filterByFromDate:
          filterByFromDate == _noChange
              ? this.filterByFromDate
              : filterByFromDate as DateTime?,
      filterByToDate:
          filterByToDate == _noChange
              ? this.filterByToDate
              : filterByToDate as DateTime?,
      filterByCompanyName:
          filterByCompanyName == _noChange
              ? this.filterByCompanyName
              : filterByCompanyName as String? ?? "",
      filterByDepartment:
          filterByDepartment == _noChange
              ? this.filterByDepartment
              : filterByDepartment as String? ?? "",
      filterByMrApprovalStatus:
          filterByMrApprovalStatus == _noChange
              ? this.filterByMrApprovalStatus
              : filterByMrApprovalStatus as String? ?? "",
      filterByType:
          filterByType == _noChange
              ? this.filterByType
              : filterByType as String? ?? "",
      currentSortColumn: currentSortColumn ?? this.currentSortColumn,
      currentSortDirection: currentSortDirection ?? this.currentSortDirection,
      materialRequisitionStagesSummaryList:
          materialRequisitionStagesSummaryList ??
          this.materialRequisitionStagesSummaryList,
      searchTextSummary: searchTextSummary ?? this.searchTextSummary,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    materialRequisitionList,
    materialList,
    totalNumberOfRecord,
    currentPage,
    searchText,
    materialRequisitionOverview,
    filterByProjectId,
    filterByMaterialRequisitionStatus,
    filterByFromDate,
    filterByToDate,
    filterByCompanyName,
    filterByDepartment,
    filterByMrApprovalStatus,
    filterByType,
    materialRequisitionStagesSummaryList,
    searchTextSummary,
  ];
}
