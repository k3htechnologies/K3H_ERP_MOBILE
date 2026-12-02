import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:k3h_erp_app/di/app_dependencies.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/procurement_enquiry/data/repository/procurement_enquiry.repository.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/procurement_enquiry/presentation/cubit/procurement_enquiry_state.dart';
import 'package:k3h_erp_app/features/vendor_management/data/model/vendor.model.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';

class ProcurementEnquiryCubit extends Cubit<ProcurementEnquiryState> {
  ProcurementEnquiryCubit() : super(ProcurementEnquiryState.initial());

  final ProcurementEnquiryRepository _repository =
      serviceLocator<ProcurementEnquiryRepository>();
  int _requestId = 0; // ignores stale responses when selection changes quickly

  Future<void> searchVendor({
    required BuildContext context,
    required int materialRequisitionId,
    required String uniqueKey,
    required int projectId,
    required Set<String> materialRequisitionDetailIds,
    required String value,
  }) async {
    final requestId = ++_requestId;

    // Keep the old vendorList so selected vendors aren't dropped mid-load.
    emit(state.copyWith(isLoading: true));

    final result = await _repository.getVendorForEnquiry(
      materialRequisitionId: materialRequisitionId,
      materialRequisitionDetailId: materialRequisitionDetailIds.join(','),
      uniqueKey: uniqueKey,
      projectId: projectId,
      queryParams: {'SearchVendor': value},
    );

    // A newer request was fired (or cubit closed) -> ignore this result.
    if (isClosed || requestId != _requestId) return;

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
            vendorList: success['data'] as List<VendorModel>,
            isLoading: false,
          ),
        );
      },
    );
  }

  Future<void> getVendor({
    required BuildContext context,
    required int materialRequisitionId,
    required String uniqueKey,
    required int projectId,
    required Set<String> materialRequisitionDetailIds,
  }) async {
    final requestId = ++_requestId;

    // Keep the old vendorList so selected vendors aren't dropped mid-load.
    emit(state.copyWith(isLoading: true));

    final result = await _repository.getVendorForEnquiry(
      materialRequisitionId: materialRequisitionId,
      materialRequisitionDetailId: materialRequisitionDetailIds.join(','),
      uniqueKey: uniqueKey,
      projectId: projectId,
    );

    // A newer request was fired (or cubit closed) -> ignore this result.
    if (isClosed || requestId != _requestId) return;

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
            vendorList: success['data'] as List<VendorModel>,
            isLoading: false,
          ),
        );
      },
    );
  }

  void reset() {
    _requestId++; // invalidate any in-flight request
    emit(ProcurementEnquiryState.initial());
  }

  Future<void> addUpdateVendor({
    required BuildContext context,
    required int materialRequisitionId,
    required String uniqueKey,
    required int projectId,
    required Set<String> materialRequisitionDetailIds,
    required Set<String> selectedVendorIds,
  }) async {
    final body = {
      'MaterialRequisitionId': materialRequisitionId.toString(),
      'MaterialRequisitionDetailId': materialRequisitionDetailIds.join(','),
      'VendorId': selectedVendorIds.join(','),
      'Uniquekey': uniqueKey,
      'ProjectId': projectId.toString(),
    };
    emit(state.copyWith(isLoading: true));

    final result = await _repository.addUpdateVendorForEnquiry(body: body);

    result.fold(
      (failure) {
        emit(state.copyWith(isLoading: false));
        showErrorMessage(context, "Error", failure.message);
      },
      (success) {
        emit(state.copyWith(isLoading: false));
        showSuccessMessage(context, subTitle: success['message']);
      },
    );
  }
}
