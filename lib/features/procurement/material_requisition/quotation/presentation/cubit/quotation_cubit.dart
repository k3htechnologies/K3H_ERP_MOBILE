import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:k3h_erp_app/core/models/file_picker.model.dart';
import 'package:k3h_erp_app/di/app_dependencies.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/quotation/data/model/quotation.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/quotation/data/repository/quotation.repository.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/quotation/presentation/cubit/quotation_state.dart';
import 'package:k3h_erp_app/features/vendor_management/data/model/vendor.model.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/utils/dialog_helper.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';

class QuotationCubit extends Cubit<QuotationState> {
  QuotationCubit() : super(QuotationState.initial());

  final QuotationRepository _repository = serviceLocator<QuotationRepository>();

  Future<void> searchVendor({
    required BuildContext context,
    required int materialRequisitionId,
    required String uniqueKey,
    required int projectId,
    required Set<String> materialRequisitionDetailIds,
    required String value,
  }) async {
    emit(state.copyWith(isLoading: true));

    final result = await _repository.getSelectedVendorForQuotation(
      materialRequisitionId: materialRequisitionId,
      uniqueKey: uniqueKey,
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

  Future<void> getSelectedVendorForQuotation({
    required BuildContext context,
    required int materialRequisitionId,
    required String uniqueKey,
    required int projectId,
  }) async {
    emit(state.copyWith(isLoading: true));

    final result = await _repository.getSelectedVendorForQuotation(
      materialRequisitionId: materialRequisitionId,
      uniqueKey: uniqueKey,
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
        emit(
          state.copyWith(
            vendorQuotationList: success['data'] as List<VendorQuotationModel>,
            isLoading: false,
          ),
        );
      },
    );
  }

  void reset() {
    emit(QuotationState.initial());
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
    required String uniqueKey,
    required int projectId,
  }) async {
    DialogHelper.showProcessingOverlay(context);

    emit(state.copyWith(isSaving: true));

    terms.total = terms.grandTotal;

    final quotationRows =
        terms.materialRequisitionQuotationData.map((row) {
          return {
            ...row.toJson(),
            'Logistics':
                row.materialRequisitionDetailId == 0
                    ? row.logistics
                    : row.materialName,
            'Amount': row.amount,
            'Installation': row.installation,
            'CGST': row.cgst,
            'SGST': row.sgst,
            'UGST': row.ugst,
            'TGST': row.tgst,
          };
        }).toList();

    final body = <String, String>{
      'MaterialRequisitionId': materialRequisitionId.toString(),
      'Uniquekey': uniqueKey,
      'MaterialRequisitionQuotationTermsId':
          terms.materialRequisitionQuotationTermsId.toString(),
      'ProjectId': projectId.toString(),
      'VendorId': terms.vendorId.toString(),
      'ExpectedDeliveryInDays': terms.expectedDeliveryInDays.toString(),
      'ExpectedPaymentInDays': terms.expectedPaymentInDays.toString(),
      'Total': terms.grandTotal.toString(),
      'MaterialRequisitionQuotationJSON': jsonEncode(quotationRows),
      'RemoveQuotationURL': file.deletedFileList,
    };

    // Prepare quotation files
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
        emit(state.copyWith(isSaving: false));

        if (context.mounted) {
          showErrorMessage(context, "Error", failure.message);
        }
        goRouter.pop();
        return false;
      },
      (success) async {
        emit(state.copyWith(isSaving: false));
        goRouter.pop();
        return true;
      },
    );
  }
}
