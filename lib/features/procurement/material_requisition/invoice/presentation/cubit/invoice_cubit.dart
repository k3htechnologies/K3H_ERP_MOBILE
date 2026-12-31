import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k3h_erp_app/core/base_state.dart';
import 'package:k3h_erp_app/core/models/file_picker.model.dart';
import 'package:k3h_erp_app/di/app_dependencies.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/grn/data/model/grn.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/grn/data/repository/grn.repository.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/data/model/invoice.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/data/model/invoice_payment.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/data/model/invoice_summary.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/data/repository/invoice.repository.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/utils/dialog_helper.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';

part 'invoice_state.dart';

class InvoiceCubit extends Cubit<InvoiceState> {
  static const int _invoicePageSize = 1;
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

  Future clearGrnList() async {
    emit(state.copyWith(grnList: []));
  }

  Future getGrnList({
    required BuildContext context,
    required int materialRequisitionId,
    required String uniquekey,
    required int projectId,
    bool showLoader = false,
  }) async {
    if (showLoader) emit(state.copyWith(isLoading: true));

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
        emit(
          state.copyWith(
            grnList: newData,
            isLoading: false,
            invoicesByGrn: {},
            loadingGrnIds: {},
          ),
        );
      },
    );
  }

  /// Call when a challan tile expands. Loaded challans are served from state
  /// unless [forceRefresh] is true.
  Future<void> getInvoiceList({
    required BuildContext context,
    required int projectId,
    required int materialRequisitionId,
    required int materialRequisitionGRNId,
    Map<String, dynamic>? queryParams,
    bool forceRefresh = false,
  }) async {
    final grnId = materialRequisitionGRNId;
    if (!forceRefresh &&
        (state.loadingGrnIds.contains(grnId) ||
            state.invoicesByGrn.containsKey(grnId))) {
      return;
    }
    emit(state.copyWith(loadingGrnIds: {...state.loadingGrnIds, grnId}));
    final result = await invoiceRepository.getRequisitionInvoice(
      pageNumber: 1,
      pageSize: _invoicePageSize,
      projectId: projectId,
      materialRequisitionId: materialRequisitionId,
      materialRequisitionGRNId: grnId,
      queryParams: queryParams,
    );
    if (isClosed) return;
    // Read state after the await: other tiles may have changed it meanwhile.
    final loading = {...state.loadingGrnIds}..remove(grnId);
    result.fold(
      (failure) {
        emit(state.copyWith(loadingGrnIds: loading));
      },
      (response) {
        emit(
          state.copyWith(
            loadingGrnIds: loading,
            invoicesByGrn: {
              ...state.invoicesByGrn,
              grnId: List<InvoiceModel>.from(response['data'] ?? []),
            },
          ),
        );
      },
    );
  }

  /// Handles both add and update; the id inside [body] decides which.
  Future<bool> addUpdateInvoice({
    required BuildContext context,
    required MultiFilePickerModel invoiceAttachments,
    MultiFilePickerModel? performaInvoiceAttachments,
    MultiFilePickerModel? measurementReportAttachments,
    MultiFilePickerModel? debitNoteAttachments,
    MultiFilePickerModel? creditNoteAttachments,
    required int projectId,
    required int materialRequisitionId,
    required int materialRequisitionGRNId,
    required String uniqueKey,
    required int vendorId,
    required String poSystemGeneratedCode,
    required String invoiceNumber,
    required DateTime invoiceDate,
    required DateTime invoiceDueDate,
    required double invoiceAmount,
    int materialRequisitionInvoiceId = 0,
    String remarks = '',
    String debitNoteNumber = '',
    DateTime? debitNoteDate,
    double debitNoteAmount = 0,
    String creditNoteNumber = '',
    DateTime? creditNoteDate,
    double creditNoteAmount = 0,
    double retentionAmount = 0,
  }) async {
    final Map<String, String> body = {
      "MaterialRequisitionInvoiceId": materialRequisitionInvoiceId.toString(),
      "MaterialRequisitionId": materialRequisitionId.toString(),
      if (uniqueKey.isNotEmpty) "Uniquekey": uniqueKey,
      "ProjectId": projectId.toString(),
      "VendorId": vendorId.toString(),
      "POSystemGeneratedCode": poSystemGeneratedCode,
      "InvoiceNumber": invoiceNumber.trim(),
      "InvoiceDate": invoiceDate.apiDate ?? "",
      "InvoiceDueDate": invoiceDueDate.apiDate ?? "",
      "InvoiceAmount": invoiceAmount.toString(),
      "Remarks": remarks.trim(),
      "MaterialRequisitionGRNId": materialRequisitionGRNId.toString(),
      "DebitNoteNumber": debitNoteNumber.trim(),
      "DebitNoteDate": debitNoteDate.apiDate ?? "",
      "DebitNoteAmount": debitNoteAmount.toString(),
      "CreditNoteNumber": creditNoteNumber.trim(),
      "CreditNoteDate": creditNoteDate.apiDate ?? "",
      "CreditNoteAmount": creditNoteAmount.toString(),
      "RetentionAmount": retentionAmount.toString(),
      "RemoveUploadInvoiceURL": invoiceAttachments.deletedFileList,
      "RemovePerformaInvoiceURL":
          performaInvoiceAttachments?.deletedFileList ?? '',
      "RemoveMeasurementReportURL":
          measurementReportAttachments?.deletedFileList ?? '',
      "RemoveDebitNoteURL": debitNoteAttachments?.deletedFileList ?? '',
      "RemoveCreditNoteURL": creditNoteAttachments?.deletedFileList ?? '',
    };

    final fileList = [
      ..._buildFileList(invoiceAttachments, 'UploadInvoiceURL'),
      if (performaInvoiceAttachments != null)
        ..._buildFileList(performaInvoiceAttachments, 'PerformaInvoiceURL'),
      if (measurementReportAttachments != null)
        ..._buildFileList(measurementReportAttachments, 'MeasurementReportURL'),
      if (debitNoteAttachments != null)
        ..._buildFileList(debitNoteAttachments, 'DebitNoteURL'),
      if (creditNoteAttachments != null)
        ..._buildFileList(creditNoteAttachments, 'CreditNoteURL'),
    ];

    DialogHelper.showProcessingOverlay(context);
    final result = await invoiceRepository.addUpdateRequisitionInvoice(
      body: body,
      fileList: fileList,
    );
    goRouter.pop(); // loader

    return result.fold(
      (failure) {
        showErrorMessage(context, 'Error', failure.message);
        return false;
      },
      (response) {
        goRouter.pop(true); // form
        showSuccessMessage(context, subTitle: response['message']);
        return true;
      },
    );
  }

  Future<bool> deleteInvoice({
    required BuildContext context,
    required int materialRequisitionGRNId,
    required int index,
    required int projectId,
    required int materialRequisitionInvoiceId,
    required String uniquekey,
    required int materialRequisitionId,
  }) async {
    var result = await invoiceRepository.deleteRequisitionInvoice(
      projectId: projectId,
      materialRequisitionInvoiceId: materialRequisitionInvoiceId,
      uniquekey: uniquekey,
      materialRequisitionId: materialRequisitionId,
    );
    return result.fold(
      (failure) {
        showErrorMessage(context, 'Error', failure.message);
        return false;
      },
      (response) {
        final updatedList = List<InvoiceModel>.from(
          state.invoicesByGrn[materialRequisitionGRNId] ?? [],
        )..removeAt(index);
        emit(
          state.copyWith(
            invoicesByGrn: {
              ...state.invoicesByGrn,
              materialRequisitionGRNId: updatedList,
            },
          ),
        );
        showSuccessMessage(context, subTitle: response['message']);
        return true;
      },
    );
  }

  Future getPaymentList({
    required BuildContext context,
    required int projectId,
    required int materialRequisitionInvoiceId,
    required int materialRequisitionId,
  }) async {
    emit(state.copyWith(isLoading: true, paymentList: []));
    var result = await invoiceRepository.getRequisitionPayment(
      projectId: projectId,
      materialRequisitionInvoiceId: materialRequisitionInvoiceId,
      materialRequisitionId: materialRequisitionId,
    );
    result.fold(
      (failure) {
        emit(state.copyWith(isLoading: false));
        showErrorMessage(context, 'Error', failure.message);
      },
      (response) {
        final List<MaterialRequisitionPaymentModel> newData =
            List<MaterialRequisitionPaymentModel>.from(response['data'] ?? []);
        emit(state.copyWith(paymentList: newData, isLoading: false));
      },
    );
  }

  Future<bool> addUpdatePayment({
    required BuildContext context,
    required Map<String, String> body,
    required MultiFilePickerModel attachments,
    required int projectId,
    required int materialRequisitionInvoiceId,
    required int materialRequisitionId,
  }) async {
    DialogHelper.showProcessingOverlay(context);
    var result = await invoiceRepository.addUpdateRequisitionPayment(
      body: {...body, "RemoveAttachmentsURL": attachments.deletedFileList},
      fileList: _buildFileList(attachments, "AttachmentsURL"),
    );
    goRouter.pop(); // loader
    return result.fold(
      (failure) {
        showErrorMessage(context, 'Error', failure.message);
        return false;
      },
      (response) {
        goRouter.pop(); // form
        showSuccessMessage(context, subTitle: response['message']);
        getPaymentList(
          context: context,
          projectId: projectId,
          materialRequisitionInvoiceId: materialRequisitionInvoiceId,
          materialRequisitionId: materialRequisitionId,
        );
        return true;
      },
    );
  }

  /// Returns the response data so the form can prefill the vendor.
  Future<dynamic> getFinalisedVendor({
    required BuildContext context,
    required int projectId,
    required int materialRequisitionId,
    required String uniquekey,
  }) async {
    var result = await invoiceRepository.getFinalisedVendor(
      projectId: projectId,
      materialRequisitionId: materialRequisitionId,
      uniquekey: uniquekey,
    );
    return result.fold((failure) {
      showErrorMessage(context, 'Error', failure.message);
      return null;
    }, (response) => response['data']);
  }

  List<Map<String, dynamic>> _buildFileList(
    MultiFilePickerModel attachments,
    String key,
  ) {
    return [
      for (int i = 0; i < attachments.fileBytesList.length; i++)
        if (!attachments.fileNameList[i].contains("http"))
          {
            "key": key,
            "value": attachments.fileBytesList[i],
            "fileName": attachments.fileNameList[i],
          },
    ];
  }

  Future<GRNModel?> getGrnById({
    required BuildContext context,
    required int projectId,
    required int materialRequisitionId,
    required int materialRequisitionGrnId,
    required String uniquekey,
  }) async {
    final result = await grnRepository.pullGrnList(
      projectId: projectId,
      materialRequisitionId: materialRequisitionId,
      uniqueyKey: uniquekey,
      queryParams: {"MaterialRequisitionGRNId": materialRequisitionGrnId},
    );
    if (isClosed) return null;

    return result.fold(
      (failure) {
        showErrorMessage(context, 'Error', failure.message);
        return null;
      },
      (response) {
        GRNModel? grn;
        for (final item in List<GRNModel>.from(response['data'] ?? [])) {
          if (item.materialRequisitionGrnId == materialRequisitionGrnId) {
            grn = item;
            break;
          }
        }
        if (grn == null) return null;

        return grn;
      },
    );
  }

  Future<InvoiceSummaryModel?> getVendorInvoiceSummary({
    required BuildContext context,
    required int materialRequisitionId,
    required int vendorId,
    required String poSystemGeneratedCode,
  }) async {
    final result = await invoiceRepository.getInvoiceSummary(
      materialRequisitionId: materialRequisitionId,
      queryParams: {"VendorId": vendorId},
    );
    if (isClosed) return null;

    return result.fold(
      (failure) {
        showErrorMessage(context, 'Error', failure.message);
        return null;
      },
      (response) {
        InvoiceSummaryModel? summary;
        for (final item in List<InvoiceSummaryModel>.from(
          response['data'] ?? [],
        )) {
          if (item.poSystemGeneratedCode == poSystemGeneratedCode) {
            summary = item;
            break;
          }
        }
        if (summary == null) return null;

        return summary;
      },
    );
  }
}
