import 'package:fpdart/fpdart.dart';
import 'package:k3h_erp_app/core/error_handler.dart';
import 'package:k3h_erp_app/core/failure.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/finalize_vendors/data/datasource/finalize_vendor.datasource.dart';

abstract interface class FinalizeVendorRepository {
  Future<Either<Failure, Map<String, dynamic>>> addFinalizedVendor({
    required Map<String, dynamic> body,
  });
  Future<Either<Failure, Map<String, dynamic>>> getMaterialWiseQuotation({
    required int materialRequisitionId,
    required int projectId,
    required String uniquekey,
  });
  Future<Either<Failure, Map<String, dynamic>>>
  getSelectedVendorForQuotationForExport({
    required int materialRequisitionId,
    required int projectId,
    required String uniquekey,
    Map<String, dynamic>? queryParams,
  });
  Future<Either<Failure, Map<String, dynamic>>> revokeFinalizedVendor({
    required Map<String, dynamic> body,
  });
}

class FinalizeVendorRepositoryImpl implements FinalizeVendorRepository {
  final FinalizeVendorDatasource finalizeVendorDatasource;
  FinalizeVendorRepositoryImpl({required this.finalizeVendorDatasource});
  @override
  Future<Either<Failure, Map<String, dynamic>>> addFinalizedVendor({
    required Map<String, dynamic> body,
  }) async {
    try {
      final result = await finalizeVendorDatasource.apiCallAddFinalizedVendor(
        body: body,
      );
      return right(result);
    } catch (error) {
      return left(Failure(message: ErrorHandler.getErrorMessage(error)));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getMaterialWiseQuotation({
    required int materialRequisitionId,
    required int projectId,
    required String uniquekey,
  }) async {
    try {
      final result = await finalizeVendorDatasource
          .apiCallPullMaterialWiseQuotation(
            materialRequisitionId: materialRequisitionId,
            projectId: projectId,
            uniquekey: uniquekey,
          );
      return right(result);
    } catch (error) {
      return left(Failure(message: ErrorHandler.getErrorMessage(error)));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>>
  getSelectedVendorForQuotationForExport({
    required int materialRequisitionId,
    required int projectId,
    required String uniquekey,
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      final result = await finalizeVendorDatasource
          .apiCallPullSelectedVendorForQuotationForExport(
            materialRequisitionId: materialRequisitionId,
            projectId: projectId,
            uniquekey: uniquekey,
            queryParams: queryParams,
          );
      return right(result);
    } catch (error) {
      return left(Failure(message: ErrorHandler.getErrorMessage(error)));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> revokeFinalizedVendor({
    required Map<String, dynamic> body,
  }) async {
    try {
      final result = await finalizeVendorDatasource
          .apiCallRevokeFinalizedVendor(body: body);
      return right(result);
    } catch (error) {
      return left(Failure(message: ErrorHandler.getErrorMessage(error)));
    }
  }
}
