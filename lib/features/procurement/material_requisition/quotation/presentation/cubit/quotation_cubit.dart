import 'dart:convert';
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:k3h_erp_app/core/models/file_picker.model.dart';
import 'package:k3h_erp_app/di/app_dependencies.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/quotation/data/model/quotation.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/quotation/data/repository/quotation.repository.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/quotation/presentation/cubit/quotation_state.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/utils/dialog_helper.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';

class QuotationCubit extends Cubit<QuotationState> {
  QuotationCubit() : super(QuotationState.initial());
  final QuotationRepository _repository = serviceLocator<QuotationRepository>();
  Future<void> searchVendor({
    required BuildContext context,
    required int materialRequisitionId,
    required String uniquekey,
    required int projectId,
    required Set<String> materialRequisitionDetailIds,
    required String value,
  }) async {
    emit(state.copyWith(isLoading: true));
    final result = await _repository.getSelectedVendorForQuotation(
      materialRequisitionId: materialRequisitionId,
      uniquekey: uniquekey,
      projectId: projectId,
    );
    result.fold(
      (failure) {
        emit(state.copyWith(isLoading: false));
        if (context.mounted) {
          showErrorMessage(context, "Error", failure.message);
        }
      },
      (success) {
        emit(state.copyWith(isLoading: false));
      },
    );
  }

  Future resetState() async {
    emit(state.copyWith(vendorQuotationList: []));
  }

  Future<bool> getSelectedVendorForQuotation({
    required BuildContext context,
    required int materialRequisitionId,
    required String uniquekey,
    required int projectId,
  }) async {
    emit(state.copyWith(isLoading: true));
    final result = await _repository.getSelectedVendorForQuotation(
      materialRequisitionId: materialRequisitionId,
      uniquekey: uniquekey,
      projectId: projectId,
    );

    return result.fold(
      (failure) {
        emit(state.copyWith(isLoading: false));
        if (context.mounted) {
          showErrorMessage(context, 'Error', failure.message);
        }
        return false;
      },
      (success) {
        emit(
          state.copyWith(
            vendorQuotationList: success['data'] as List<VendorQuotationModel>,
            isLoading: false,
          ),
        );
        return true;
      },
    );
  }

  void selectVendor(VendorQuotationModel vendor) =>
      emit(state.copyWith(selectedVendorQuotation: vendor));
  void clearSelection() =>
      emit(state.copyWith(clearSelectedVendorQuotation: true));
  Future<bool> addUpdateSelectedVendorQuotation({
    required BuildContext context,
    required MaterialRequisitionQuotationTermsModel terms,
    required MultiFilePickerModel file,
    required int materialRequisitionId,
    required String uniquekey,
    required int projectId,
    required int vendorId,
  }) async {
    DialogHelper.showProcessingOverlay(context);
    emit(state.copyWith(isLoading: true));
    terms.total = terms.grandTotal;
    final quotationRows =
        terms.materialRequisitionQuotationData.map((row) {
          final isLogisticsRow = row.materialRequisitionDetailId == 0;
          final logisticsName =
              (row.logistics.isNotEmpty && row.logistics != '0')
                  ? row.logistics
                  : row.materialName;
          return {
            ...row.toJson(),
            'Logistics': isLogisticsRow ? logisticsName : row.materialName,
            'Amount':
                isLogisticsRow ? row.amount : row.computeAmountInstallation,
            'Installation': row.installation,
            'CGST': row.cgst,
            'SGST': row.sgst,
            'UGST': 0.0,
            'TGST': row.ugst,
          };
        }).toList();
    final body = <String, String>{
      'MaterialRequisitionId': materialRequisitionId.toString(),
      'Uniquekey': terms.uniquekey,
      'MaterialRequisitionQuotationTermsId':
          terms.materialRequisitionQuotationTermsId.toString(),
      'ProjectId': projectId.toString(),
      'VendorId': vendorId.toString(),
      'ExpectedDeliveryInDays': terms.expectedDeliveryInDays.toString(),
      'ExpectedPaymentInDays': terms.expectedPaymentInDays.toString(),
      'Total': terms.grandTotal.toString(),
      'MaterialRequisitionQuotationJSON': jsonEncode(quotationRows),
      'RemoveQuotationURL': file.deletedFileList,
    };
    final List<Map<String, dynamic>> fileList = [];
    for (int i = 0; i < file.fileNameList.length; i++) {
      if (file.fileNameList[i].startsWith("http")) {
        continue;
      }
      fileList.add({
        'key': 'QuotationURL',
        'value': file.fileBytesList[i],
        'fileName': file.fileNameList[i],
      });
    }
    final result = await _repository.addUpdateMaterialRequisitionQuotation(
      body: body,
      fileList: fileList,
    );
    return result.fold(
      (failure) async {
        emit(state.copyWith(isLoading: false));
        if (context.mounted) {
          showErrorMessage(context, "Error", failure.message);
        }
        goRouter.pop();
        return false;
      },
      (success) async {
        if (isClosed) return false;
        final savedTermsList =
            success['data'] as List<MaterialRequisitionQuotationTermsModel>;
        if (savedTermsList.isEmpty) {
          return false;
        }
        final savedTerms = savedTermsList.first;
        final updatedList =
            state.vendorQuotationList.map((vendor) {
              if (vendor.vendorId != savedTerms.vendorId) return vendor;
              if (vendor.materialRequisitionQuotationTermsData.isEmpty) {
                vendor.materialRequisitionQuotationTermsData.add(savedTerms);
              } else {
                vendor.materialRequisitionQuotationTermsData[0] = savedTerms;
              }
              return vendor;
            }).toList();
        goRouter.pop();
        emit(
          state.copyWith(isLoading: false, vendorQuotationList: updatedList),
        );
        return true;
      },
    );
  }

  Future<void> clearQuotation({
    required BuildContext context,
    required int materialRequisitionQuotationTermsId,
    required String uniquekey,
    required int vendorId,
    required int projectId,
    required int materialRequisitionId,
    required String materialRequisitionUniqukey,
  }) async {
    DialogHelper.showProcessingOverlay(context);
    final deleteResult = await _repository.deleteMaterialRequisitionQuotation(
      materialRequisitionQuotationTermsId: materialRequisitionQuotationTermsId,
      uniquekey: uniquekey,
      vendorId: vendorId,
      projectId: projectId,
      materialRequisitionId: materialRequisitionId,
    );
    if (isClosed || !context.mounted) return;

    await deleteResult.fold(
      (failure) async {
        showErrorMessage(context, 'Error', failure.message);
        goRouter.pop();
      },
      (response) async {
        showSuccessMessage(context, subTitle: response['message']);

        final isRefreshed = await getSelectedVendorForQuotation(
          context: context,
          materialRequisitionId: materialRequisitionId,
          uniquekey: materialRequisitionUniqukey,
          projectId: projectId,
        );

        if (!isRefreshed ||
            state.selectedVendorQuotation?.vendorId != vendorId) {
          goRouter.pop();
          return;
        }

        final updatedVendor =
            state.vendorQuotationList
                .where((vendor) => vendor.vendorId == vendorId)
                .firstOrNull;

        if (updatedVendor != null) {
          selectVendor(updatedVendor);
        } else {
          clearSelection();
        }
        goRouter.pop();
      },
    );
  }
}
