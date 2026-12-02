import 'package:fpdart/fpdart.dart';
import 'package:k3h_erp_app/core/error_handler.dart';
import 'package:k3h_erp_app/core/failure.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/quotation/data/datasource/quotation.datasource.dart';

abstract interface class QuotationRepository {
  Future<Either<Failure, Map<String, dynamic>>> getVendorForEnquiry({
    required int materialRequisitionId,
    required String uniqueKey,
    required int projectId,
  });
  Future<Either<Failure, Map<String, dynamic>>> addUpdateVendorForEnquiry({
    required Map<String, String> body,
  });
}

class QuotationRepositoryImpl implements QuotationRepository {
  final QuotationDatasource quotationDatasource;

  QuotationRepositoryImpl({required this.quotationDatasource});

  @override
  Future<Either<Failure, Map<String, dynamic>>> getVendorForEnquiry({
    required int materialRequisitionId,
    required String uniqueKey,
    required int projectId,
  }) async {
    try {
      var result = await quotationDatasource
          .apiCallPullSelectedVendorForQuotation(
            materialRequisitionId: materialRequisitionId,
            uniquekey: uniqueKey,
            projectId: projectId,
          );

      return right(result);
    } catch (e) {
      return left(Failure(message: ErrorHandler.getErrorMessage(e)));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> addUpdateVendorForEnquiry({
    required Map<String, String> body,
  }) async {
    try {
      var result = await quotationDatasource.apiCallAddVendorForQuotation(
        body: body,
      );

      return right(result);
    } catch (e) {
      return left(Failure(message: ErrorHandler.getErrorMessage(e)));
    }
  }
}
