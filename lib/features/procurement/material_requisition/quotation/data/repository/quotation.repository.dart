import 'package:fpdart/fpdart.dart';
import 'package:k3h_erp_app/core/error_handler.dart';
import 'package:k3h_erp_app/core/failure.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/quotation/data/datasource/quotation.datasource.dart';

abstract interface class QuotationRepository {
  Future<Either<Failure, Map<String, dynamic>>> getSelectedVendorForQuotation({
    required int materialRequisitionId,
    required String uniquekey,
    required int projectId,
  });
  Future<Either<Failure, Map<String, dynamic>>>
  addUpdateMaterialRequisitionQuotation({
    required Map<String, String> body,
    required List<Map<String, dynamic>> fileList,
  });
  Future<Either<Failure, Map<String, dynamic>>>
  deleteMaterialRequisitionQuotation({
    required int materialRequisitionQuotationTermsId,
    required String uniquekey,
    required int vendorId,
    required int projectId,
    required int materialRequisitionId,
  });
}

class QuotationRepositoryImpl implements QuotationRepository {
  final QuotationDatasource quotationDatasource;
  QuotationRepositoryImpl({required this.quotationDatasource});
  @override
  Future<Either<Failure, Map<String, dynamic>>> getSelectedVendorForQuotation({
    required int materialRequisitionId,
    required String uniquekey,
    required int projectId,
  }) async {
    try {
      var result = await quotationDatasource
          .apiCallPullSelectedVendorForQuotation(
            materialRequisitionId: materialRequisitionId,
            uniquekey: uniquekey,
            projectId: projectId,
          );
      return right(result);
    } catch (e) {
      return left(Failure(message: ErrorHandler.getErrorMessage(e)));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>>
  addUpdateMaterialRequisitionQuotation({
    required Map<String, String> body,
    required List<Map<String, dynamic>> fileList,
  }) async {
    try {
      var result = await quotationDatasource
          .apiCallAddUpdateMaterialRequisitionQuotation(
            body: body,
            fileList: fileList,
          );
      return right(result);
    } catch (e) {
      return left(Failure(message: ErrorHandler.getErrorMessage(e)));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>>
  deleteMaterialRequisitionQuotation({
    required int materialRequisitionQuotationTermsId,
    required String uniquekey,
    required int vendorId,
    required int projectId,
    required int materialRequisitionId,
  }) async {
    try {
      var result = await quotationDatasource
          .apiCallDeleteMaterialRequisitionQuotation(
            materialRequisitionQuotationTermsId:
                materialRequisitionQuotationTermsId,
            uniquekey: uniquekey,
            vendorId: vendorId,
            projectId: projectId,
            materialRequisitionId: materialRequisitionId,
          );
      return right(result);
    } catch (e) {
      return left(Failure(message: ErrorHandler.getErrorMessage(e)));
    }
  }
}
