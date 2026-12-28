import 'dart:convert';
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:k3h_erp_app/core/base_state.dart';
import 'package:k3h_erp_app/core/models/file_picker.model.dart';
import 'package:k3h_erp_app/di/app_dependencies.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/finalize_vendors/data/repository/finalize_vendor.repository.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/data/repository/invoice.repository.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/data/model/material_requisition.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/data/model/material_requisition_stages_summary_model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/data/model/project_setup_status.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/data/repository/material_requisition.repository.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/utils/dialog_helper.dart';
part 'material_requisition_state.dart';

class MaterialRequisitionCubit extends Cubit<MaterialRequisitionState> {
  MaterialRequisitionCubit() : super(MaterialRequisitionState.initial());
  // REPOSITORY
  final MaterialRequisitionRepository _materialRequisitionRepository =
      serviceLocator<MaterialRequisitionRepository>();
  final FinalizeVendorRepository finalizeVendorRepository =
      serviceLocator<FinalizeVendorRepository>();
  final InvoiceRepository invoiceRepository =
      serviceLocator<InvoiceRepository>();
  Future resetOverview() async {
    emit(state.copyWith(materialRequisitionOverview: null));
  }

  void searchMaterialRequisition(BuildContext context, String searchText) {
    emit(state.copyWith(searchText: searchText.trim()));
    getMaterialRequisitionList(context, 1);
  }

  void applyFilterAndSort({
    required BuildContext context,
    required int projectId,
    required String filterBySystemGeneratedCode,
    required int? filterByProjectId,
    required String? filterByMaterialRequisitionStatus,
    required String? filterByCompanyName,
    required String? filterByDepartment,
    required String? filterByMrApprovalStatus,
    required String? filterByType,
    required DateTime? filterByFromDate,
    required DateTime? filterByToDate,
    String? sortColumn,
    String? sortDirection,
  }) {
    emit(
      state.copyWith(
        searchText: filterBySystemGeneratedCode,
        filterByProjectId: filterByProjectId,
        filterByMaterialRequisitionStatus: filterByMaterialRequisitionStatus,
        filterByCompanyName: filterByCompanyName,
        filterByDepartment: filterByDepartment,
        filterByMrApprovalStatus: filterByMrApprovalStatus,
        filterByType: filterByType,
        filterByFromDate: filterByFromDate,
        filterByToDate: filterByToDate,
        currentSortColumn: sortColumn ?? "",
        currentSortDirection: sortDirection ?? "",
        currentPage: 1,
        materialRequisitionList: [],
      ),
    );
    getMaterialRequisitionList(context, 1);
  }

  Future getMaterialRequisitionList(
    BuildContext context,
    int pageNumber,
  ) async {
    emit(state.copyWith(isLoading: true));
    Map<String, dynamic> queryParams = {
      if (state.filterByProjectId != 0) "ProjectId": state.filterByProjectId,
      "SystemGeneratedCode": state.searchText,
      "MaterialRequisitionStatus": state.filterByMaterialRequisitionStatus,
      "MaterialRequisitionType": state.filterByType,
      "Department": state.filterByDepartment,
      "CompanyName": state.filterByCompanyName,
      "ApprovalStatus": state.filterByMrApprovalStatus,
      "FromDate": state.filterByFromDate.apiDate,
      "ToDate": state.filterByToDate.apiDate,
      "SortBy": "${state.currentSortColumn} ${state.currentSortDirection}",
    };
    var result = await _materialRequisitionRepository
        .getMaterialRequisitionList(
          pageNumber: pageNumber,
          pageSize: 10,
          queryParams: queryParams,
        );
    result.fold(
      (failure) {
        emit(state.copyWith(isLoading: false));
        showErrorMessage(context, 'Error', failure.message);
      },
      (response) {
        final List<MaterialRequisitionModel> newData =
            List<MaterialRequisitionModel>.from(response['data'] ?? []);
        final List<MaterialRequisitionModel> updatedList =
            pageNumber == 1
                ? newData
                : [...state.materialRequisitionList, ...newData];
        emit(
          state.copyWith(
            materialRequisitionList: updatedList,
            isLoading: false,
            currentPage: pageNumber,
            totalNumberOfRecord: response['totalNumberOfRecord'],
          ),
        );
      },
    );
  }

  Future<void> getMaterialRequisitionOverview({
    required BuildContext context,
    required int projectId,
    required int materialRequisitionId,
  }) async {
    emit(state.copyWith(isLoading: true));
    var result = await _materialRequisitionRepository
        .getMaterialRequisitionOverview(
          materialRequisitionId: materialRequisitionId,
          projectId: projectId,
        );
    result.fold(
      (failure) {
        emit(state.copyWith(isLoading: false));
        showErrorMessage(context, 'Error', failure.message);
      },
      (response) {
        final List<MaterialRequisitionModel> materialRequisitionList =
            response['data'] as List<MaterialRequisitionModel>;
        final materialRequisitionDetails =
            materialRequisitionList.isNotEmpty
                ? materialRequisitionList.first
                : null;
        emit(
          state.copyWith(
            isLoading: false,
            materialRequisitionOverview: materialRequisitionDetails,
          ),
        );
      },
    );
  }

  Future addMaterialRequisition({
    required BuildContext context,
    required int projectId,
    required String remarks,
    required MultiFilePickerModel attachments,
    required List<MaterialRequisitionDetailModel> materialRequisitionDetailJSON,
  }) async {
    DialogHelper.showProcessingOverlay(context);
    Map<String, String> body = {
      "MaterialRequisitionId": 0.toString(),
      "ProjectId": projectId.toString(),
      "Remarks": remarks,
      "RemoveAttachmentsURL": attachments.deletedFileList,
      "MaterialRequisitionDetailJSON": jsonEncode(
        materialRequisitionDetailJSON.map((e) => e.toJsonPayload()).toList(),
      ),
    };
    List<Map<String, dynamic>> fileList = [];
    for (int i = 0; i < attachments.fileBytesList.length; i++) {
      if (attachments.fileNameList[i].contains("http")) {
        continue;
      }
      fileList.add({
        "key": "AttachmentsURL",
        "value": attachments.fileBytesList[i],
        "fileName": attachments.fileNameList[i],
      });
    }
    final result = await _materialRequisitionRepository
        .addUpdateMaterialRequisition(body: body, fileList: fileList);
    goRouter.pop();
    result.fold(
      (failure) {
        showErrorMessage(context, 'Error', failure.message);
      },
      (response) {
        getMaterialRequisitionList(context, 1);
        goRouter.pop();
        showSuccessMessage(context, subTitle: response['message']);
      },
    );
  }

  Future updateMaterialRequisition({
    required BuildContext context,
    required int materialRequisitionId,
    required String uniquekey,
    required int projectId,
    required String remarks,
    required MultiFilePickerModel attachments,
    required List<MaterialRequisitionDetailModel> materialRequisitionDetailJSON,
    required int index,
  }) async {
    DialogHelper.showProcessingOverlay(context);
    Map<String, String> body = {
      "MaterialRequisitionId": materialRequisitionId.toString(),
      "ProjectId": projectId.toString(),
      "Remarks": remarks,
      "Uniquekey": uniquekey,
      "RemoveAttachmentsURL": attachments.deletedFileList,
      "MaterialRequisitionDetailJSON": jsonEncode(
        materialRequisitionDetailJSON.map((e) => e.toJsonPayload()).toList(),
      ),
    };
    List<Map<String, dynamic>> fileList = [];
    for (int i = 0; i < attachments.fileBytesList.length; i++) {
      if (attachments.fileNameList[i].contains("http")) {
        continue;
      }
      fileList.add({
        "key": "AttachmentsURL",
        "value": attachments.fileBytesList[i],
        "fileName": attachments.fileNameList[i],
      });
    }
    var updateResult = await _materialRequisitionRepository
        .addUpdateMaterialRequisition(body: body, fileList: fileList);
    goRouter.pop();
    updateResult.fold(
      (failure) {
        showErrorMessage(context, 'Error', failure.message);
      },
      (response) {
        final updatedMaterialRequistion =
            response['data'][0] as MaterialRequisitionModel;
        if (state.materialRequisitionList.isNotEmpty &&
            index < state.materialRequisitionList.length) {
          final updatedList = List<MaterialRequisitionModel>.from(
            state.materialRequisitionList,
          );
          updatedList[index] = updatedMaterialRequistion;
          emit(
            state.copyWith(
              materialRequisitionList: updatedList,
              isLoading: false,
            ),
          );
        }
        showSuccessMessage(context, subTitle: response['message']);
        goRouter.pop();
      },
    );
  }

  Future deleteMaterialRequisition({
    required BuildContext context,
    required int index,
    required MaterialRequisitionModel materialRequisitionModel,
  }) async {
    DialogHelper.showProcessingOverlay(context);
    var deleteResult = await _materialRequisitionRepository
        .deleteMaterialRequisition(
          projectId: materialRequisitionModel.projectId,
          materialRequisitionId: materialRequisitionModel.materialRequisitionId,
          uniquekey: materialRequisitionModel.uniquekey,
        );
    goRouter.pop();
    deleteResult.fold(
      (failure) {
        emit(state.copyWith(isLoading: false));
        showErrorMessage(context, 'Error', failure.message);
      },
      (response) {
        final updatedMaterialRequisitionList =
            List<MaterialRequisitionModel>.from(state.materialRequisitionList);
        updatedMaterialRequisitionList.removeAt(index);
        emit(
          state.copyWith(
            materialRequisitionList: updatedMaterialRequisitionList,
            isLoading: false,
            totalNumberOfRecord:
                state.totalNumberOfRecord > 0
                    ? state.totalNumberOfRecord - 1
                    : 0,
          ),
        );
        showSuccessMessage(context, subTitle: response['message']);
      },
    );
  }

  Future closeCompletionMaterialRequisition({
    required BuildContext context,
    required MaterialRequisitionModel materialRequisitionModel,
    required String closeCompletionRemark,
    required String type,
  }) async {
    DialogHelper.showProcessingOverlay(context);
    var result = await _materialRequisitionRepository.closeMaterialRequisition(
      projectId: materialRequisitionModel.projectId,
      materialRequisitionId: materialRequisitionModel.materialRequisitionId,
      uniquekey: materialRequisitionModel.uniquekey,
      type: type,
      closeCompletionRemark: closeCompletionRemark,
    );
    goRouter.pop();
    result.fold(
      (failure) {
        emit(state.copyWith(isLoading: false));
        showErrorMessage(context, 'Error', failure.message);
      },
      (response) {
        goRouter.pop();
        goRouter.pop();
        getMaterialRequisitionList(context, 1);
        showSuccessMessage(context, subTitle: response['message']);
      },
    );
  }

  Future exportExcelPdf(BuildContext context, String exportType) async {
    DialogHelper.showProcessingOverlay(context);
    var result = await _materialRequisitionRepository
        .getMaterialRequisitionForExport(
          pageNumber: 1,
          pageSize: state.totalNumberOfRecord,
          queryParams: {
            "SystemGeneratedCode": state.searchText,
            "ExportType": exportType,
            if (state.filterByProjectId != 0)
              "ProjectId": state.filterByProjectId,
            "MaterialRequisitionStatus":
                state.filterByMaterialRequisitionStatus,
            "MaterialRequisitionType": state.filterByType,
            "Department": state.filterByDepartment,
            "CompanyName": state.filterByCompanyName,
            "ApprovalStatus": state.filterByMrApprovalStatus,
            "FromDate": state.filterByFromDate.apiDate,
            "ToDate": state.filterByToDate.apiDate,
          },
        );
    goRouter.pop();
    result.fold(
      (failure) {
        showErrorMessage(context, 'Error', failure.message);
      },
      (response) {
        showSuccessMessage(
          context,
          subTitle: 'Successfully Exported as $exportType',
        );
        exportExcelOrPdfMobile(
          response["data"],
          exportType.toLowerCase() == "pdf"
              ? "Material Requisition ${DateTime.now()}.pdf"
              : "Material Requisition ${DateTime.now()}.xlsx",
        );
      },
    );
  }

  void initializeMaterialList(
    List<MaterialRequisitionDetailModel> materialList,
  ) {
    emit(state.copyWith(materialList: materialList));
  }

  void addMaterial(MaterialRequisitionDetailModel material) {
    List<MaterialRequisitionDetailModel> existingMaterialList = List.from(
      state.materialList,
    );
    existingMaterialList.add(material);
    emit(state.copyWith(materialList: existingMaterialList));
  }

  Future<void> clearMaterialList() async {
    emit(state.copyWith(materialList: []));
  }

  void updateMaterialList(MaterialRequisitionDetailModel material, index) {
    List<MaterialRequisitionDetailModel> existingMaterialList = List.from(
      state.materialList,
    );
    existingMaterialList[index] = material;
    emit(state.copyWith(materialList: existingMaterialList));
  }

  void deleteMaterial(index) {
    List<MaterialRequisitionDetailModel> existingMaterialList = List.from(
      state.materialList,
    );
    existingMaterialList.removeAt(index);
    emit(state.copyWith(materialList: existingMaterialList));
  }

  int updateFilterCount(MaterialRequisitionState state) {
    final hasSort =
        state.currentSortColumn == "MR Code" &&
        (state.currentSortDirection == "ASC" ||
            state.currentSortDirection == "DESC");
    return getActiveFilterCount([
      state.searchText.trim().isNotEmpty,
      state.filterByProjectId != 0,
      state.filterByMaterialRequisitionStatus.trim().isNotEmpty,
      state.filterByCompanyName.trim().isNotEmpty,
      state.filterByDepartment.trim().isNotEmpty,
      state.filterByMrApprovalStatus.trim().isNotEmpty,
      state.filterByType.trim().isNotEmpty,
      state.filterByFromDate != null,
      state.filterByToDate != null,
      hasSort,
    ]);
  }

  Future<ProjectSetupStatusModel?> fetchProjectSetupStatus({
    required BuildContext context,
    required int projectId,
    bool showLoader = true,
  }) async {
    if (showLoader) DialogHelper.showProcessingOverlay(context);
    var result = await _materialRequisitionRepository
        .getCheckProjectSetupStatus(
          projectId: projectId,
          pageName: 'MATERIAL REQUISITION APPROVAL',
        );
    return result.fold(
      (failure) {
        if (showLoader) goRouter.pop();
        return null;
      },
      (response) {
        final List<ProjectSetupStatusModel> projectSetupStatus =
            response['data'] as List<ProjectSetupStatusModel>;
        final projectSetup =
            projectSetupStatus.isNotEmpty ? projectSetupStatus.first : null;
        if (showLoader) goRouter.pop();
        return projectSetup;
      },
    );
  }

  Future exportOverviewPdf(BuildContext context) async {
    DialogHelper.showProcessingOverlay(context);
    var result = await _materialRequisitionRepository
        .getMaterialRequisitionOverviewForExport(
          materialRequisitionId:
              state.materialRequisitionOverview?.materialRequisitionId ?? 0,
          projectId: state.materialRequisitionOverview?.projectId ?? 0,
          queryParams: {"ExportType": "MATERIAL REQUISITION PDF"},
        );
    goRouter.pop();
    result.fold(
      (failure) {
        showErrorMessage(context, 'Error', failure.message);
      },
      (response) {
        showSuccessMessage(context, subTitle: 'Successfully Exported as PDF');
        exportExcelOrPdfMobile(
          response["data"],
          "Material Requisition PDF ${DateTime.now()}.pdf",
        );
      },
    );
  }

  Future clearSummary() async {
    emit(state.copyWith(materialRequisitionStagesSummaryList: []));
  }

  Future getMaterialRequisitionStagesSummaryList({
    required BuildContext context,
    required int materialRequisitionId,
    required int projectId,
  }) async {
    emit(state.copyWith(isLoading: true));
    Map<String, dynamic> queryParams = {
      "MaterialSubMaterial": state.searchTextSummary,
    };
    var result = await _materialRequisitionRepository
        .getMaterialRequisitionStagesSummary(
          materialRequisitionId: materialRequisitionId,
          projectId: projectId,
          queryParams: queryParams,
        );
    result.fold(
      (failure) {
        emit(state.copyWith(isLoading: false));
        showErrorMessage(context, 'Error', failure.message);
      },
      (response) {
        final List<MaterialRequisitionStagesSummaryModel> newData =
            List<MaterialRequisitionStagesSummaryModel>.from(
              response['data'] ?? [],
            );

        emit(
          state.copyWith(
            materialRequisitionStagesSummaryList: newData,
            isLoading: false,
          ),
        );
      },
    );
  }

  Future searchSummary({
    required BuildContext context,
    required String searchText,
    required int materialRequisitionId,
    required int projectId,
  }) async {
    emit(
      state.copyWith(
        searchTextSummary: searchText,
        materialRequisitionStagesSummaryList: [],
      ),
    );
    await getMaterialRequisitionStagesSummaryList(
      context: context,
      materialRequisitionId: materialRequisitionId,
      projectId: projectId,
    );
  }

  Future exportMaterialRequisitionSummaryExcel(
    BuildContext context, {
    required int materialRequisitionId,
    required int projectId,
  }) async {
    DialogHelper.showProcessingOverlay(context);
    var result = await _materialRequisitionRepository
        .getMaterialRequisitionStagesSummaryForExport(
          materialRequisitionId: materialRequisitionId,
          projectId: projectId,
          queryParams: {
            "ExportType": "Excel",
            "MaterialSubMaterial": state.searchTextSummary,
          },
        );
    goRouter.pop();
    result.fold(
      (failure) {
        showErrorMessage(context, 'Error', failure.message);
      },
      (response) {
        showSuccessMessage(context, subTitle: 'Successfully Exported as EXCEL');
        exportExcelOrPdfMobile(
          response["data"],
          "Material Requisition Stages Summary ${DateTime.now()}.xlsx",
        );
      },
    );
  }

  Future<MaterialRequisitionModel?> getMaterialRequisitionDetails({
    required BuildContext context,
    required int projectId,
    required int materialRequisitionId,
  }) async {
    emit(state.copyWith(isLoading: true));
    var result = await _materialRequisitionRepository
        .getMaterialRequisitionDetails(
          materialRequisitionId: materialRequisitionId,
          projectId: projectId,
        );
    return result.fold(
      (failure) {
        emit(state.copyWith(isLoading: false));
        showErrorMessage(context, 'Error', failure.message);
        return null;
      },
      (response) {
        emit(state.copyWith(isLoading: false));
        final list = response['data'] as List<MaterialRequisitionModel>;
        if (list.isEmpty) {
          showErrorMessage(context, 'Error', 'Material requisition not found');
          return null;
        }
        return list.first;
      },
    );
  }

  Future<bool> splitMaterialRequisition({
    required BuildContext context,
    required int materialRequisitionId,
    required String uniqueKey,
    required int projectId,
    required String remarks,
    required Map<int, double> splitQuantities,
    required List<MaterialRequisitionDetailModel> materialRequisitionDetailJSON,
  }) async {
    final selectedList =
        materialRequisitionDetailJSON
            .where(
              (e) => splitQuantities.containsKey(e.materialRequisitionDetailId),
            )
            .map((e) {
              final qty = splitQuantities[e.materialRequisitionDetailId]!;
              return {
                'MaterialRequisitionDetailId': e.materialRequisitionDetailId,
                'MaterialMasterId': e.materialMasterId,
                'MaterialName': e.materialName,
                'SubMaterialMasterId': e.subMaterialMasterId,
                'SubMaterialName': e.subMaterialName,
                'UomCode': e.uomCode,
                'UomMasterId': e.uomMasterId,
                'LevelId1': e.levelId1,
                'Level1Name': e.level1Name,
                'LevelId2': e.levelId2,
                'Level2Name': e.level2Name,
                'LevelId3': e.levelId3,
                'Level3Name': e.level3Name,
                'LevelId4': e.levelId4,
                'Level4Name': e.level4Name,
                'Level4SubMaterialUomCode': e.level4SubMaterialUomCode,
                'Level4SubMaterialUom': e.level4SubMaterialUom,
                'MaterialQuantity': qty % 1 == 0 ? qty.toInt() : qty,
                'RequiredDate': e.requiredDate.toIso8601String(),
                'MaterialRequisitionType': e.materialRequisitionType,
                'Remark': e.remark,
              };
            })
            .toList();

    DialogHelper.showProcessingOverlay(context);

    final result = await _materialRequisitionRepository
        .addUpdateMaterialRequisition(
          body: {
            "MaterialRequisitionId": materialRequisitionId.toString(),
            "ProjectId": projectId.toString(),
            "Uniquekey": uniqueKey,
            "Remarks": remarks,
            "IsSplit": "1",
            "IsCopy": "0",
            "MaterialRequisitionDetailJSON": jsonEncode(selectedList),
          },
          fileList: [],
        );

    goRouter.pop();

    return result.fold(
      (failure) {
        showErrorMessage(context, 'Error', failure.message);
        return false;
      },
      (response) {
        goRouter.pop();
        showSuccessMessage(context, subTitle: response['message']);
        getMaterialRequisitionOverview(
          context: context,
          projectId: projectId,
          materialRequisitionId: materialRequisitionId,
        );
        return true;
      },
    );
  }
}
