import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:k3h_erp_app/core/base_state.dart';
import 'package:k3h_erp_app/di/app_dependencies.dart';
import 'package:k3h_erp_app/features/dashboard/data/model/module_approval.model.dart';
import 'package:k3h_erp_app/features/management_report/module_approval_report/data/model/module_approval_report.model.dart';
import 'package:k3h_erp_app/features/management_report/module_approval_report/data/repository/module_approval_report.repository.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/utils/dialog_helper.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';

part 'module_approval_report_state.dart';

class ModuleApprovalReportCubit extends Cubit<ModuleApprovalReportState> {
  ModuleApprovalReportCubit() : super(ModuleApprovalReportState.initial());

  // REPOSITORY
  final ModuleApprovalReportRepository _moduleApprovalReportRepository =
      serviceLocator<ModuleApprovalReportRepository>();

  Future searchModuleApprovalReport(BuildContext context, String value) async {
    emit(
      state.copyWith(
        searchText: value,
        moduleApprovalReportList: [],
        currentPage: 1,
      ),
    );
    await getModuleApprovalReportList(context, 1);
  }

  Map<String, List<ModuleApprovalModel>> groupApprovalsByModule(
    List<ModuleApprovalModel> approvals,
  ) {
    final Map<String, List<ModuleApprovalModel>> groupedData = {};

    for (final item in approvals) {
      groupedData.putIfAbsent(item.moduleName, () => []);
      groupedData[item.moduleName]!.add(item);
    }

    return groupedData;
  }

  // GET CUSTOMER INFO LIST
  Future getModuleApprovalReportList(
    BuildContext context,
    int pageNumber,
  ) async {
    emit(state.copyWith(isLoading: true));

    var result = await _moduleApprovalReportRepository
        .getModuleApprovalReportList(
          pageNumber: pageNumber,
          pageSize: 10,
          queryParams: {
            "EmployeeName": state.searchText,
            "IsCheckPermission": true,
            "SortBy":
                "${state.currentSortColumn} ${state.currentSortDirection}",
          },
        );

    result.fold(
      (failure) {
        emit(state.copyWith(isLoading: false));
        showErrorMessage(context, 'Error', failure.message);
      },
      (response) {
        final List<ModuleApprovalReportModel> newData =
            List<ModuleApprovalReportModel>.from(response['data'] ?? []);

        final List<ModuleApprovalReportModel> updatedList =
            pageNumber == 1
                ? newData
                : [...state.moduleApprovalReportList, ...newData];
        emit(
          state.copyWith(
            moduleApprovalReportList: updatedList,
            isLoading: false,
            totalNumberOfRecord: response["totalNumberOfRecord"],
            currentPage: pageNumber,
          ),
        );
      },
    );
  }

  Future<void> getModuleApprovalList(
    BuildContext context, {
    int pageNumber = 1,
    int? employeeId,
  }) async {
    emit(state.copyWith(isLoading: true));

    final result = await _moduleApprovalReportRepository.getModuleApprovalList(
      employeeId: employeeId!,
    );
    result.fold(
      (failure) {
        emit(state.copyWith(isLoading: false));
        showErrorMessage(context, 'Error Message', failure.message);
      },
      (response) {
        final List<ModuleApprovalModel> newData =
            List<ModuleApprovalModel>.from(response['data'] ?? []);
        final List<ModuleApprovalModel> updatedList =
            pageNumber == 1
                ? newData
                : [...state.moduleApprovalList, ...newData];
        emit(state.copyWith(isLoading: false, moduleApprovalList: updatedList));
      },
    );
  }

  Future exportExcelPdf(BuildContext context, String exportType) async {
    if (state.totalNumberOfRecord == 0) {
      showErrorMessage(context, "Error", "No Data Found.");
      return;
    }
    DialogHelper.showProcessingOverlay(context);
    final result = await _moduleApprovalReportRepository
        .exportModuleApprovalReport(
          pageNumber: 1,
          pageSize: state.totalNumberOfRecord,
          queryParams: {
            "ExportType": exportType,
            "BuildingName": state.searchText,
          },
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
              ? "Approval Report_${DateTime.now()}.pdf"
              : "Approval Report_${DateTime.now()}.xlsx",
        );
      },
    );
  }
}
