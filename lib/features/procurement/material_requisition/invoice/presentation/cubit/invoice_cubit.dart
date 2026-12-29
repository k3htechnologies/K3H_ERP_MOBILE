import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k3h_erp_app/core/base_state.dart';
import 'package:k3h_erp_app/di/app_dependencies.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/grn/data/model/grn.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/grn/data/repository/grn.repository.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/data/model/invoice.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/data/model/invoice_payment.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/data/model/invoice_summary.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/data/repository/invoice.repository.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';

part 'invoice_state.dart';

class InvoiceCubit extends Cubit<InvoiceState> {
  InvoiceCubit() : super(InvoiceState.initial());
  final InvoiceRepository invoiceRepository =
      serviceLocator<InvoiceRepository>();
  GrnRepository grnRepository = serviceLocator<GrnRepository>();
  Future getInvoiceSummaryList(
    BuildContext context,
    int materialRequisitionId,
  ) async {
    emit(state.copyWith(isLoading: true));
    Map<String, dynamic> queryParams = {};
    var result = await invoiceRepository.getInvoiceSummary(
      materialRequisitionId: materialRequisitionId,
      queryParams: queryParams,
    );
    result.fold(
      (failure) {
        emit(state.copyWith(isLoading: false));
        showErrorMessage(context, 'Error', failure.message);
      },
      (response) {
        final List<InvoiceSummaryModel> newData =
            List<InvoiceSummaryModel>.from(response['data'] ?? []);

        emit(
          state.copyWith(
            invoiceSummaryList: newData,
            isLoading: false,
            totalNumberOfRecord: response['totalNumberOfRecord'],
          ),
        );
      },
    );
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
}
