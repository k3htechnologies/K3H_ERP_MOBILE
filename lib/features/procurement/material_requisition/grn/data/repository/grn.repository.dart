import 'package:fpdart/fpdart.dart';
import 'package:k3h_erp_app/core/error_handler.dart';
import 'package:k3h_erp_app/core/failure.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/grn/data/datasource/grn.datasource.dart';

abstract interface class GrnRepository {
  Future<Either<Failure, Map<String, dynamic>>> pullGrnList({
    required int materialRequisitionId,
    required String uniqueyKey,
    required int projectId,
    Map<String, dynamic>? queryParams,
  });
  Future<Either<Failure, Map<String, dynamic>>> addUpdateGrn({
    required Map<String, String> body,
    required List<Map<String, dynamic>> fileList,
  });
  Future<Either<Failure, Map<String, dynamic>>> deleteGrn({
    required int materialRequisitionGRNId,
    required String uniqueKey,
    required int materialRequisitionId,
    required int projectId,
  });
  Future<Either<Failure, Map<String, dynamic>>>
  generateMaterialRequisitionGrnPDF({
    required int materialRequisitionId,
    required String uniqueyKey,
    required int projectId,
    Map<String, dynamic>? queryParams,
  });
}

class GrnRepositoryImpl implements GrnRepository {
  final GrnDatasource grnDatasource;
  GrnRepositoryImpl({required this.grnDatasource});
  @override
  Future<Either<Failure, Map<String, dynamic>>> pullGrnList({
    required int materialRequisitionId,
    required String uniqueyKey,
    required int projectId,
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      var result = await grnDatasource.apiCallToPullGrn(
        materialRequisitionId: materialRequisitionId,
        uniqueyKey: uniqueyKey,
        projectId: projectId,
        queryParams: queryParams,
      );
      return right(result);
    } catch (e) {
      return left(Failure(message: ErrorHandler.getErrorMessage(e)));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> addUpdateGrn({
    required Map<String, String> body,
    required List<Map<String, dynamic>> fileList,
  }) async {
    try {
      var result = await grnDatasource.apiCallToAddUpdateGrn(
        body: body,
        fileList: fileList,
      );
      return right(result);
    } catch (error) {
      return left(Failure(message: ErrorHandler.getErrorMessage(error)));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> deleteGrn({
    required int materialRequisitionGRNId,
    required String uniqueKey,
    required int materialRequisitionId,
    required int projectId,
  }) async {
    try {
      var result = await grnDatasource.apiCallToDeleteGrn(
        materialRequisitionGRNId: materialRequisitionGRNId,
        uniqueKey: uniqueKey,
        materialRequisitionId: materialRequisitionId,
        projectId: projectId,
      );
      return right(result);
    } catch (error) {
      return left(Failure(message: ErrorHandler.getErrorMessage(error)));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>>
  generateMaterialRequisitionGrnPDF({
    required int materialRequisitionId,
    required String uniqueyKey,
    required int projectId,
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      var result = await grnDatasource
          .apiCallToGenerateMaterialRequisitionGrnPDF(
            materialRequisitionId: materialRequisitionId,
            uniqueyKey: uniqueyKey,
            projectId: projectId,
            queryParams: queryParams,
          );
      return right(result);
    } catch (e) {
      return left(Failure(message: ErrorHandler.getErrorMessage(e)));
    }
  }
}
