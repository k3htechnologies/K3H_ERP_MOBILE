import 'package:k3h_erp_app/core/base_state.dart';
import 'package:k3h_erp_app/features/call_monitoring/data/model/call_monitoring.model.dart';

class CallMonitoringState extends BaseState {
  final List<CallMonitoringModel> callMonitoringList;
  final int id;
  final String pageName;
  final String filterByCallStatus;
  final String filterByCallPurpose;
  final DateTime? filterByFromDate;
  final DateTime? filterByToDate;

  final int currentPage;
  final int totalNumberOfRecord;

  const CallMonitoringState({
    super.isLoading,
    required this.callMonitoringList,
    required this.filterByCallStatus,
    required this.filterByCallPurpose,
    this.filterByFromDate,
    this.filterByToDate,
    required this.currentPage,
    required this.totalNumberOfRecord,
    required this.pageName,
    required this.id,
  });

  factory CallMonitoringState.inital() => CallMonitoringState(
    callMonitoringList: [],
    filterByCallStatus: "",
    filterByCallPurpose: "",
    filterByFromDate: null,
    filterByToDate: null,
    currentPage: 1,
    totalNumberOfRecord: 0,
    id: 0,
    pageName: "",
  );

  static const _noChange = Object();

  CallMonitoringState copyWith({
    bool? isLoading,
    List<CallMonitoringModel>? callMonitoringList,
    String? filterByCallStatus,
    String? filterByCallPurpose,
    Object? filterByFromDate = _noChange,
    Object? filterByToDate = _noChange,
    int? currentPage,
    int? totalNumberOfRecord,
    int? id,
    String? pageName,
  }) {
    return CallMonitoringState(
      isLoading: isLoading ?? this.isLoading,
      callMonitoringList: callMonitoringList ?? this.callMonitoringList,
      filterByCallStatus: filterByCallStatus ?? this.filterByCallStatus,
      filterByCallPurpose: filterByCallPurpose ?? this.filterByCallPurpose,
      filterByFromDate:
          filterByFromDate == _noChange
              ? this.filterByFromDate
              : filterByFromDate as DateTime?,
      filterByToDate:
          filterByToDate == _noChange
              ? this.filterByToDate
              : filterByToDate as DateTime?,
      id: id ?? this.id,
      pageName: pageName ?? this.pageName,
      currentPage: currentPage ?? this.currentPage,
      totalNumberOfRecord: totalNumberOfRecord ?? this.totalNumberOfRecord,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    callMonitoringList,
    filterByCallStatus,
    filterByCallPurpose,
    filterByFromDate,
    filterByToDate,
    currentPage,
    totalNumberOfRecord,
    id,
    pageName,
  ];
}
