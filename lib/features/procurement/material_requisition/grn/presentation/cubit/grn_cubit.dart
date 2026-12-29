import 'dart:convert';
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:k3h_erp_app/core/base_state.dart';
import 'package:k3h_erp_app/core/models/file_picker.model.dart';
import 'package:k3h_erp_app/di/app_dependencies.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/grn/data/model/grn.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/grn/data/repository/grn.repository.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/utils/dialog_helper.dart';
part 'grn_state.dart';

class GrnCubit extends Cubit<GrnState> {
  GrnCubit() : super(GrnState.initial());
  GrnRepository grnRepository = serviceLocator<GrnRepository>();
  void search(String query) => emit(state.copyWith(searchText: query));
  Future resetState() async {
    emit(state.copyWith(grnList: [], materialList: []));
  }

  Future getGrnList({
    required BuildContext context,
    required int materialRequisitionId,
    required String uniquekey,
    required int projectId,
  }) async {
    var result = await grnRepository.pullGrnList(
      materialRequisitionId: materialRequisitionId,
      uniqueyKey: uniquekey,
      projectId: projectId,
    );
    result.fold(
      (failure) {
        emit(state.copyWith(isLoading: false, grnList: []));
        showErrorMessage(context, "Error", failure.message);
      },
      (success) {
        final List<GRNModel> newData = List<GRNModel>.from(
          success['data'] ?? [],
        );
        emit(state.copyWith(grnList: newData, isLoading: false));
      },
    );
  }

  List<Map<String, dynamic>> _files(String key, MultiFilePickerModel model) => [
    for (int i = 0; i < model.fileBytesList.length; i++)
      {
        "key": key,
        "value": model.fileBytesList[i],
        "fileName": model.fileNameList[i],
      },
  ];
  Future addGRN({
    required BuildContext context,
    required int projectId,
    required int materialRequisitionId,
    required int vendorId,
    required String poSystemGeneratedCode,
    required List<MaterialRequisitionDetailGrnDatum>
    materialRequisitionDetailGRNJSON,
    required String challanNumber,
    required String vehicleNumber,
    required String remark,
    required MultiFilePickerModel challan,
    required MultiFilePickerModel proofOfDocument,
    required String materialRequisitonUniqueKey,
  }) async {
    DialogHelper.showProcessingOverlay(context);
    var body = {
      "ProjectId": projectId.toString(),
      "MaterialRequisitionId": materialRequisitionId.toString(),
      "VendorId": vendorId.toString(),
      "POSystemGeneratedCode": poSystemGeneratedCode,
      "MaterialRequisitionDetailGRNJSON": jsonEncode(
        materialRequisitionDetailGRNJSON.map((e) => e.toJsonPayload()).toList(),
      ),
      "ChallanNumber": challanNumber,
      "VehicleNumber": vehicleNumber.toUpperCase(),
      "Remarks": remark,
      "MaterialRequisitionGRNId": "0",
      "RemoveUploadChallanURL": challan.deletedFileList,
      "RemoveProofOfDocumentURL": proofOfDocument.deletedFileList,
    };
    var result = await grnRepository.addUpdateGrn(
      body: body,
      fileList: [
        ..._files("UploadChallanURL", challan),
        ..._files("ProofOfDocumentURL", proofOfDocument),
      ],
    );
    goRouter.pop();
    result.fold(
      (failure) {
        emit(state.copyWith(isLoading: false));
        showErrorMessage(context, "Error", failure.message);
      },
      (success) {
        goRouter.pop(true);
        showSuccessMessage(context, subTitle: success['message']);
        getGrnList(
          context: context,
          materialRequisitionId: materialRequisitionId,
          uniquekey: materialRequisitonUniqueKey,
          projectId: projectId,
        );
      },
    );
  }

  Future updateGRN({
    required BuildContext context,
    required int projectId,
    required int materialRequisitionId,
    required int materialRequisitionGRNId,
    required int vendorId,
    required String poSystemGeneratedCode,
    required List<MaterialRequisitionDetailGrnDatum>
    materialRequisitionDetailGRNJSON,
    required String challanNumber,
    required String vehicleNumber,
    required String remark,
    required MultiFilePickerModel challan,
    required MultiFilePickerModel proofOfDocument,
    required String materialRequisitonUniqueKey,
    required int index,
    required String uniquekey,
  }) async {
    DialogHelper.showProcessingOverlay(context);
    var body = {
      "ProjectId": projectId.toString(),
      "MaterialRequisitionId": materialRequisitionId.toString(),
      "VendorId": vendorId.toString(),
      "POSystemGeneratedCode": poSystemGeneratedCode,
      "MaterialRequisitionDetailGRNJSON": jsonEncode(
        materialRequisitionDetailGRNJSON.map((e) => e.toJsonPayload()).toList(),
      ),
      "ChallanNumber": challanNumber,
      "VehicleNumber": vehicleNumber.toUpperCase(),
      "Remarks": remark,
      "MaterialRequisitionGRNId": materialRequisitionGRNId.toString(),
      "RemoveUploadChallanURL": challan.deletedFileList,
      "RemoveProofOfDocumentURL": proofOfDocument.deletedFileList,
      "Uniquekey": uniquekey,
    };
    var result = await grnRepository.addUpdateGrn(
      body: body,
      fileList: [
        ..._files("UploadChallanURL", challan),
        ..._files("ProofOfDocumentURL", proofOfDocument),
      ],
    );
    goRouter.pop();
    result.fold(
      (failure) {
        showErrorMessage(context, "Error", failure.message);
      },
      (response) {
        final updated = response['data'][0] as GRNModel;
        if (index < state.grnList.length) {
          final updatedList = List<GRNModel>.from(state.grnList);
          updatedList[index] = updated;
          emit(state.copyWith(grnList: updatedList, isLoading: false));
        }
        showSuccessMessage(context, subTitle: response['message']);
        goRouter.pop(true);
      },
    );
  }

  Future<bool> deleteGRN({
    required BuildContext context,
    required GRNModel grnModel,
    required int projectId,
    required int index,
  }) async {
    DialogHelper.showProcessingOverlay(context);
    var result = await grnRepository.deleteGrn(
      materialRequisitionGRNId: grnModel.materialRequisitionGrnId,
      uniquekey: grnModel.uniquekey,
      materialRequisitionId: grnModel.materialRequisitionId,
      projectId: projectId,
    );
    goRouter.pop();
    return result.fold(
      (failure) {
        showErrorMessage(context, 'error', failure.message);
        return false;
      },
      (response) {
        final updatedGrnList = List<GRNModel>.from(state.grnList);
        updatedGrnList.removeAt(index);
        emit(state.copyWith(grnList: updatedGrnList, isLoading: false));
        showSuccessMessage(context, subTitle: response['message']);
        return true;
      },
    );
  }

  void initializeMaterialList(
    List<MaterialRequisitionDetailGrnDatum> materialList,
  ) {
    emit(state.copyWith(materialList: materialList));
  }

  void addMaterial(MaterialRequisitionDetailGrnDatum material) {
    emit(state.copyWith(materialList: [...state.materialList, material]));
  }

  Future<void> clearMaterialList() async {
    emit(state.copyWith(materialList: []));
  }

  void updateMaterialList(MaterialRequisitionDetailGrnDatum material, index) {
    final list = List<MaterialRequisitionDetailGrnDatum>.from(
      state.materialList,
    );
    list[index] = material;
    emit(state.copyWith(materialList: list));
  }

  void deleteMaterial(index) {
    final list = List<MaterialRequisitionDetailGrnDatum>.from(
      state.materialList,
    );
    list.removeAt(index);
    emit(state.copyWith(materialList: list));
  }

  Future<GRNModel?> getGrnById({
    required BuildContext context,
    required int projectId,
    required int materialRequisitionId,
    required String uniquekey,
    required int? materialRequisitionGrnId,
  }) async {
    if (materialRequisitionGrnId == null) return null;
    emit(state.copyWith(isLoading: true));
    var result = await grnRepository.pullGrnList(
      uniqueyKey: uniquekey,
      materialRequisitionId: materialRequisitionId,
      projectId: projectId,
      queryParams: {"MaterialRequisitionGRNId": materialRequisitionGrnId},
    );
    return result.fold(
      (failure) {
        emit(state.copyWith(isLoading: false));
        showErrorMessage(context, 'Error', failure.message);
        return null;
      },
      (response) {
        final List<GRNModel> grnList = List<GRNModel>.from(
          response['data'] ?? [],
        );
        final grnDetails = grnList.isNotEmpty ? grnList.first : null;
        emit(state.copyWith(isLoading: false));
        return grnDetails;
      },
    );
  }

  Future exportPdf(
    BuildContext context, {
    required int projectId,
    required int materialRequisitionId,
    required String uniquekey,
  }) async {
    DialogHelper.showProcessingOverlay(context);
    var result = await grnRepository.generateMaterialRequisitionGrnPDF(
      projectId: projectId,
      queryParams: {"ExportType": "MATERIAL REQUISITION GRN PDF"},
      materialRequisitionId: materialRequisitionId,
      uniqueyKey: uniquekey,
    );
    goRouter.pop();
    result.fold(
      (failure) {
        showErrorMessage(
          context,
          'Error',
          failure.message,
          isMenuChanged: failure.isMenuChanged,
        );
      },
      (response) {
        showSuccessMessage(context, subTitle: 'Successfully Exported as PDF');
        exportExcelOrPdfMobile(
          response["data"],
          "Proposed Offer ${DateTime.now()}.pdf",
        );
      },
    );
  }
}
