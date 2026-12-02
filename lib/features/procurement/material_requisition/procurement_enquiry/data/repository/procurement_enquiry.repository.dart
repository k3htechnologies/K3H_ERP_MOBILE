import 'package:fpdart/fpdart.dart';
import 'package:k3h_erp_app/core/error_handler.dart';
import 'package:k3h_erp_app/core/failure.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/procurement_enquiry/data/datasource/procurement_enquiry.datasource.dart';

abstract interface class ProcurementEnquiryRepository {
  Future<Either<Failure, Map<String, dynamic>>> getVendorForEnquiry({
    required int materialRequisitionId,
    required String materialRequisitionDetailId,
    required String uniqueKey,
    required int projectId,
    Map<String, dynamic>? queryParams,
  });
  Future<Either<Failure, Map<String, dynamic>>> addUpdateVendorForEnquiry({
    required Map<String, String> body,
  });
}

class ProcurementEnquiryRepositoryImpl implements ProcurementEnquiryRepository {
  final ProcurementEnquiryDatasource procurementEnquiryDatasource;

  ProcurementEnquiryRepositoryImpl({
    required this.procurementEnquiryDatasource,
  });

  @override
  Future<Either<Failure, Map<String, dynamic>>> getVendorForEnquiry({
    required int materialRequisitionId,
    required String materialRequisitionDetailId,
    required String uniqueKey,
    required int projectId,
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      var result = await procurementEnquiryDatasource
          .apiCallToPullVendorForEnquiry(
            materialRequisitionId: materialRequisitionId,
            materialRequisitionDetailId: materialRequisitionDetailId,
            uniqueKey: uniqueKey,
            projectId: projectId,
            queryParams: queryParams,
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
      var result = await procurementEnquiryDatasource
          .apicallAddVendorForEnquiry(body: body);

      return right(result);
    } catch (e) {
      return left(Failure(message: ErrorHandler.getErrorMessage(e)));
    }
  }
}
