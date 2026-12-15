part of 'module_approval_report_cubit.dart';

class ModuleApprovalReportState extends BaseState {
  final List<ModuleApprovalReportModel> moduleApprovalReportList;
  final List<ModuleApprovalModel> moduleApprovalList;
  final ModuleApprovalModel? moduleApprovalModel;
  final int totalNumberOfRecord;
  final int currentPage;
  final String currentSortColumn;
  final String currentSortDirection;
  final String searchText;

  const ModuleApprovalReportState({
    super.isLoading,
    required this.moduleApprovalReportList,
    required this.totalNumberOfRecord,
    required this.currentPage,
    required this.currentSortColumn,
    required this.currentSortDirection,
    required this.searchText,
    required this.moduleApprovalList,
    this.moduleApprovalModel,
  });

  factory ModuleApprovalReportState.initial() => ModuleApprovalReportState(
    moduleApprovalReportList: [],
    totalNumberOfRecord: 0,
    currentPage: 1,
    currentSortColumn: '',
    currentSortDirection: '',
    searchText: '',
    moduleApprovalList: [],
    moduleApprovalModel: null,
  );
  ModuleApprovalReportState copyWith({
    bool? isLoading,
    List<ModuleApprovalReportModel>? moduleApprovalReportList,
    int? totalNumberOfRecord,
    int? currentPage,
    String? currentSortColumn,
    String? currentSortDirection,
    String? searchText,
    List<ModuleApprovalModel>? moduleApprovalList,
    ModuleApprovalModel? moduleApprovalModel,
  }) {
    return ModuleApprovalReportState(
      isLoading: isLoading ?? this.isLoading,
      moduleApprovalReportList:
          moduleApprovalReportList ?? this.moduleApprovalReportList,
      totalNumberOfRecord: totalNumberOfRecord ?? this.totalNumberOfRecord,
      currentPage: currentPage ?? this.currentPage,
      currentSortColumn: currentSortColumn ?? this.currentSortColumn,
      currentSortDirection: currentSortDirection ?? this.currentSortDirection,
      searchText: searchText ?? this.searchText,
      moduleApprovalList: moduleApprovalList ?? this.moduleApprovalList,
      moduleApprovalModel: moduleApprovalModel ?? this.moduleApprovalModel,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    moduleApprovalReportList,
    totalNumberOfRecord,
    currentPage,
    currentSortColumn,
    currentSortDirection,
    searchText,
    moduleApprovalList,
    moduleApprovalModel,
  ];
}
