import 'dart:convert';
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:k3h_erp_app/core/base_state.dart';
import 'package:k3h_erp_app/di/app_dependencies.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/finalize_vendors/data/model/material_wise_quotation.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/finalize_vendors/data/repository/finalize_vendor.repository.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/utils/dialog_helper.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
part 'finalize_vendor_state.dart';

class FinalizeVendorCubit extends Cubit<FinalizeVendorState> {
  FinalizeVendorCubit() : super(FinalizeVendorState.initial());
  final FinalizeVendorRepository finalizeVendorRepository =
      serviceLocator<FinalizeVendorRepository>();

  Future resetState() async {
    emit(state.copyWith(materialWiseQuotationList: []));
  }

  Future<bool> addFinalizedVendor({
    required BuildContext context,
    required int materialRequisitionId,
    required String uniquekey,
    required int projectId,
    required Map<int, int> selectedVendors,
  }) async {
    final details = [
      for (final material in state.materialWiseQuotationList)
        for (final vendor in material.materialWiseVendorQuotationData)
          if (selectedVendors[material.materialRequisitionDetailId] ==
                  vendor.vendorId &&
              vendor.amount > 0)
            {
              'MaterialRequisitionDetailId':
                  material.materialRequisitionDetailId,
              'VendorId': vendor.vendorId,
            },
    ];
    if (details.isEmpty) {
      showErrorMessage(context, 'Error', 'Please select a quoted vendor');
      return false;
    }
    final body = {
      'MaterialRequisitionId': materialRequisitionId.toString(),
      'Uniquekey': uniquekey,
      'ProjectId': projectId.toString(),
      'MaterialRequisitionDetailIdWiseVendorIdJSON': jsonEncode(details),
    };
    emit(state.copyWith(isLoading: true));
    final result = await finalizeVendorRepository.addFinalizedVendor(
      body: body,
    );
    return await result.fold(
      (failure) async {
        emit(state.copyWith(isLoading: false));
        if (context.mounted) {
          showErrorMessage(context, 'Error', failure.message);
        }
        return false;
      },
      (response) async {
        final updatedById = {
          for (final item in List<MaterialWiseQuotationModel>.from(
            response['data'],
          ))
            item.materialRequisitionDetailId: item,
        };
        final updatedList = [
          for (final item in state.materialWiseQuotationList)
            updatedById[item.materialRequisitionDetailId] ?? item,
        ];
        emit(
          state.copyWith(
            materialWiseQuotationList: updatedList,
            isLoading: false,
          ),
        );
        if (context.mounted) {
          showSuccessMessage(
            context,
            subTitle: 'Vendor finalized successfully',
          );
        }
        return true;
      },
    );
  }

  Future<void> getMaterialWiseQuotation({
    required BuildContext context,
    required int materialRequisitionId,
    required int projectId,
    required String uniquekey,
  }) async {
    emit(state.copyWith(isLoading: true));
    final result = await finalizeVendorRepository.getMaterialWiseQuotation(
      materialRequisitionId: materialRequisitionId,
      projectId: projectId,
      uniquekey: uniquekey,
    );
    result.fold(
      (failure) {
        emit(state.copyWith(isLoading: false));
        showErrorMessage(context, 'Error', failure.message);
      },
      (response) {
        final rawData = response['data'] as List<MaterialWiseQuotationModel>;
        emit(
          state.copyWith(isLoading: false, materialWiseQuotationList: rawData),
        );
      },
    );
  }

  Future<bool> revokeFinalizedVendor({
    required BuildContext context,
    required int materialRequisitionId,
    required int materialRequisitionDetailId,
    required int projectId,
    required String uniquekey,
    required int vendorId,
  }) async {
    emit(state.copyWith(isLoading: true));
    final result = await finalizeVendorRepository.revokeFinalizedVendor(
      body: {
        'MaterialRequisitionDetailId': materialRequisitionDetailId,
        'MaterialRequisitionId': materialRequisitionId,
        'ProjectId': projectId,
        'Uniquekey': uniquekey.trim(),
        'VendorId': vendorId,
      },
    );
    return await result.fold(
      (failure) async {
        emit(state.copyWith(isLoading: false));
        if (context.mounted) {
          showErrorMessage(context, 'Error', failure.message);
        }
        return false;
      },
      (response) async {
        emit(state.copyWith(isLoading: false, materialWiseQuotationList: []));
        if (context.mounted) {
          showSuccessMessage(context, subTitle: response['message']);
          await getMaterialWiseQuotation(
            context: context,
            materialRequisitionId: materialRequisitionId,
            projectId: projectId,
            uniquekey: uniquekey,
          );
        }
        return true;
      },
    );
  }

  Future exportExcel({
    required BuildContext context,
    required int materialRequisitionId,
    required int projectId,
    required String uniquekey,
    required String materialRequisitionDetailId,
  }) async {
    DialogHelper.showProcessingOverlay(context);
    var result = await finalizeVendorRepository
        .getSelectedVendorForQuotationForExport(
          materialRequisitionId: materialRequisitionId,
          projectId: projectId,
          uniquekey: uniquekey,
          queryParams: {
            "ExportType": "VENDOR COMPARISON CHART",
            "MaterialRequisitionDetailId": materialRequisitionDetailId,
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
          "Vendor Comparison ${DateTime.now()}.xlsx",
        );
      },
    );
  }
}
