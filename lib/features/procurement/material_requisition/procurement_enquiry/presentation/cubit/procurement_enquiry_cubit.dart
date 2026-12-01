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

  Future getVendor({
    required BuildContext context,
    required int materialRequisitionId,
    required String uniqueKey,
    required int projectId,
    required Set<String> materialRequisitionDetailIds,
  }) async {
    var result = await _repository.getVendorForEnquiry(
      materialRequisitionId: materialRequisitionId,
      materialRequisitionDetailId: materialRequisitionDetailIds.join(','),
      uniqueKey: uniqueKey,
      projectId: projectId,
    );
    result.fold(
      (failure) {
        showErrorMessage(context, "Error", failure.message);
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

  void reset() => emit(ProcurementEnquiryState.initial());
}
