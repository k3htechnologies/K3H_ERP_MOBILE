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
    int? projectId,
    String? uniquekey,
  });

  Future<Either<Failure, Map<String, dynamic>>> revokeFinalizationVendor({
    required Map<String, dynamic> body,
  });
}

class FinalizeVendorRepositoryImpl implements FinalizeVendorRepository {
  final FinalizeVendorDatasource finalizeVendorDatasource;

  FinalizeVendorRepositoryImpl({required this.finalizeVendorDatasource});

  // ADD FINALIZED VENDOR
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

  // PULL MATERIAL WISE QUOTATION
  @override
  Future<Either<Failure, Map<String, dynamic>>> getMaterialWiseQuotation({
    required int materialRequisitionId,
    int? projectId,
    String? uniquekey,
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

  // REVOKE FINALIZATION VENDOR
  @override
  Future<Either<Failure, Map<String, dynamic>>> revokeFinalizationVendor({
    required Map<String, dynamic> body,
  }) async {
    try {
      final result = await finalizeVendorDatasource
          .apiCallRevokeFinalizationVendor(body: body);

      return right(result);
    } catch (error) {
      return left(Failure(message: ErrorHandler.getErrorMessage(error)));
    }
  }
}
