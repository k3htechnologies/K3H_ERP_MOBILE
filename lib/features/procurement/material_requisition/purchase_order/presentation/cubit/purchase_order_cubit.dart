import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:k3h_erp_app/core/base_state.dart';
import 'package:k3h_erp_app/core/models/file_picker.model.dart';
import 'package:k3h_erp_app/di/app_dependencies.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/purchase_order/data/repository/purchase_order.repository.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/utils/dialog_helper.dart';
part 'purchase_order_state.dart';

class PurchaseOrderCubit extends Cubit<PurchaseOrderState> {
  PurchaseOrderCubit() : super(PurchaseOrderState.initial());
  PurchaseOrderRepository purchaseOrderRepository =
      serviceLocator<PurchaseOrderRepository>();
  Future resetState() async {
    emit(PurchaseOrderState.initial());
  }

  Future addPurchaseOrder({
    required BuildContext context,
    required int projectId,
    required int materialRequisitionId,
    required String materialRequisitionDetailId,
    required MultiFilePickerModel purchaseOrder,
    required MultiFilePickerModel supportiveDocument,
  }) async {
    List<Map<String, dynamic>> fileList = [];
    for (int i = 0; i < purchaseOrder.fileNameList.length; i++) {
      if (purchaseOrder.fileNameList[i].contains("http")) continue;
      fileList.add({
        "key": "PurchaseOrderURL",
        "value": purchaseOrder.fileBytesList[i],
        "fileName": purchaseOrder.fileNameList[i],
      });
    }
    for (int i = 0; i < supportiveDocument.fileNameList.length; i++) {
      if (supportiveDocument.fileNameList[i].contains("http")) continue;
      fileList.add({
        "key": "SupportingDocumentURL",
        "value": supportiveDocument.fileBytesList[i],
        "fileName": supportiveDocument.fileNameList[i],
      });
    }
    var result = await purchaseOrderRepository.addUpdatePurchaseOrder(
      body: {
        "ProjectId": projectId.toString(),
        "MaterialRequisitionId": materialRequisitionId.toString(),
        "MaterialRequisitionPurchaseOrderId": '0',
        "MaterialRequisitionDetailId": materialRequisitionDetailId,
        "RemovePurchaseOrderURL": purchaseOrder.deletedFileList,
        "RemoveSupportingDocumentURL": supportiveDocument.deletedFileList,
      },
      fileList: fileList,
    );
    result.fold(
      (failure) {
        showErrorMessage(context, "error", failure.message);
      },
      (response) {
        goRouter.pop(true);
      },
    );
  }

  Future deletePurchaseOrder({
    required BuildContext context,
    required int projectId,
    required int materialRequisitionPOId,
    required String uniqueKey,
    required int materialRequisitionId,
  }) async {
    DialogHelper.showProcessingOverlay(context);
    var result = await purchaseOrderRepository.deletePurchaseOrder(
      projectId: projectId,
      materialRequisitionPOId: materialRequisitionPOId,
      uniqueKey: uniqueKey,
      materialRequisitionId: materialRequisitionId,
    );
    goRouter.pop();
    return result.fold(
      (failure) {
        showErrorMessage(context, 'error', failure.message);
        return false;
      },
      (success) {
        emit(state.copyWith(isLoading: false));
        showSuccessMessage(context, subTitle: success['message']);
        return true;
      },
    );
  }

  Future generatePurchaseOrder({
    required BuildContext context,
    required int projectId,
    required String materialRequisitionDetailId,
    required int materialRequisitionId,
    required String uniqueKey,
    required String remarks,
    required String termsCondition,
    required MultiFilePickerModel supportiveDocument,
  }) async {
    List<Map<String, dynamic>> fileList = [];

    for (int i = 0; i < supportiveDocument.fileNameList.length; i++) {
      if (supportiveDocument.fileNameList[i].contains("http")) continue;
      fileList.add({
        "key": "SupportingDocumentURL",
        "value": supportiveDocument.fileBytesList[i],
        "fileName": supportiveDocument.fileNameList[i],
      });
    }
    DialogHelper.showProcessingOverlay(context);
    var result = await purchaseOrderRepository.generatePurchaseOrder(
      body: {
        "ProjectId": projectId.toString(),
        "MaterialRequisitionDetailId": materialRequisitionDetailId,
        "MaterialRequisitionId": materialRequisitionId.toString(),
        "Uniquekey": uniqueKey,
        "Remarks": remarks,
        "TermsCondition": termsCondition,
      },
      fileList: fileList,
    );
    goRouter.pop();
    result.fold(
      (failure) {
        showErrorMessage(context, "Error", failure.message);
      },
      (response) {
        goRouter.pop(true);
      },
    );
  }
}
