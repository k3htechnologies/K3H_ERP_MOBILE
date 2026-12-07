import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:k3h_erp_app/core/base_state.dart';
import 'package:k3h_erp_app/di/app_dependencies.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/finalize_vendors/data/model/material_wise_quotation.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/finalize_vendors/data/repository/finalize_vendor.repository.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';

part 'finalize_vendor_state.dart';

class FinalizeVendorCubit extends Cubit<FinalizeVendorState> {
  FinalizeVendorCubit() : super(FinalizeVendorState.initial());

  final FinalizeVendorRepository finalizeVendorRepository =
      serviceLocator<FinalizeVendorRepository>();

  // ADD FINALIZED VENDOR
  Future<void> addFinalizedVendor({
    required BuildContext context,
    required Map<String, dynamic> body,
  }) async {
    emit(state.copyWith(isLoading: true));

    final result = await finalizeVendorRepository.addFinalizedVendor(
      body: body,
    );

    result.fold(
      (failure) {
        emit(state.copyWith(isLoading: false));
        showErrorMessage(context, 'Error', failure.message);
      },
      (response) {
        emit(state.copyWith(isLoading: false));
        showSuccessMessage(context);
      },
    );
  }

  // PULL MATERIAL WISE QUOTATION
  Future<void> getMaterialWiseQuotation({
    required BuildContext context,
    required int materialRequisitionId,
    int? projectId,
    String? uniquekey,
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

  // REVOKE FINALIZATION VENDOR
  Future<void> revokeFinalizationVendor({
    required BuildContext context,
    required Map<String, dynamic> body,
  }) async {
    emit(state.copyWith(isLoading: true));

    final result = await finalizeVendorRepository.revokeFinalizationVendor(
      body: body,
    );

    result.fold(
      (failure) {
        emit(state.copyWith(isLoading: false));
        showErrorMessage(context, 'Error', failure.message);
      },
      (response) {
        emit(state.copyWith(isLoading: false));
        showSuccessMessage(context);
      },
    );
  }
}
