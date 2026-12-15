import 'package:fpdart/fpdart.dart';
import 'package:k3h_erp_app/core/error_handler.dart';
import 'package:k3h_erp_app/core/failure.dart';
import 'package:k3h_erp_app/features/management_report/module_approval_report/data/datasource/module_approval_report.datasource.dart';

abstract interface class ModuleApprovalReportRepository {
  Future<Either<Failure, Map<String, dynamic>>> getModuleApprovalReportList({
    required int pageNumber,
    required int pageSize,
    Map<String, dynamic>? queryParams,
  });
  Future<Either<Failure, Map<String, dynamic>>> getModuleApprovalList({
    required int employeeId,
    Map<String, dynamic>? queryParams,
  });
  Future<Either<Failure, Map<String, dynamic>>> exportModuleApprovalReport({
    required int pageNumber,
    required int pageSize,
    Map<String, dynamic>? queryParams,
  });
}

class ModuleApprovalReportRepositoryImpl
    extends ModuleApprovalReportRepository {
  final ModuleApprovalReportDatasource moduleApprovalReportDatasource;

  ModuleApprovalReportRepositoryImpl({
    required this.moduleApprovalReportDatasource,
  });

  @override
  Future<Either<Failure, Map<String, dynamic>>> getModuleApprovalReportList({
    required int pageNumber,
    required int pageSize,
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      var result = await moduleApprovalReportDatasource
          .apicallPullModuleApprovalReport(
            pageNumber: pageNumber,
            pageSize: pageSize,
            queryParams: queryParams,
          );
      return right(result);
    } catch (error) {
      return left(Failure(message: ErrorHandler.getErrorMessage(error)));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getModuleApprovalList({
    required int employeeId,
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      var result = await moduleApprovalReportDatasource
          .apicallPullModuleApproval(
            employeeId: employeeId,
            queryParams: queryParams,
          );
      return right(result);
    } catch (error) {
      return left(Failure(message: ErrorHandler.getErrorMessage(error)));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> exportModuleApprovalReport({
    required int pageNumber,
    required int pageSize,
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      var result = await moduleApprovalReportDatasource
          .apicallPullModuleApprovalReportForExport(
            pageNumber: pageNumber,
            pageSize: pageSize,
            queryParams: queryParams,
          );
      return right(result);
    } catch (error) {
      return left(Failure(message: ErrorHandler.getErrorMessage(error)));
    }
  }
}
