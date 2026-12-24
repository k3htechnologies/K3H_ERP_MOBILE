import 'package:fpdart/fpdart.dart';
import 'package:k3h_erp_app/core/error_handler.dart';
import 'package:k3h_erp_app/core/failure.dart';
import 'package:k3h_erp_app/features/pre_sale/customer_info/data/datasource/customer_info.datasource.dart';

abstract interface class CustomerInfoRepository {
  Future<Either<Failure, Map<String, dynamic>>> getPreSaleEnquiryList({
    required int pageNumber,
    required int pageSize,
    Map<String, dynamic>? queryParams,
  });
  Future<Either<Failure, Map<String, dynamic>>> addUpdatePreSaleEnquiry({
    required Map<String, dynamic> body,
  });
  Future<Either<Failure, Map<String, dynamic>>> exportPreSaleEnquiry({
    required int pageNumber,
    required int pageSize,
    Map<String, dynamic>? queryParams,
  });
}

class CustomerInfoRepositoryImpl extends CustomerInfoRepository {
  final CustomerInfoDatasource customerInfoDatasource;

  CustomerInfoRepositoryImpl({required this.customerInfoDatasource});

  @override
  Future<Either<Failure, Map<String, dynamic>>> getPreSaleEnquiryList({
    required int pageNumber,
    required int pageSize,
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      var result = await customerInfoDatasource.apicallPullPreSaleEnquiry(
        pageNumber: pageNumber,
        pageSize: pageSize,
        queryParams: queryParams,
      );
      return right(result);
    } catch (error) {
      return left(Failure(message: ErrorHandler.getErrorMessage(error)));
    }
  }

  /// ADD OR UPDATE ENQUIRY
  @override
  Future<Either<Failure, Map<String, dynamic>>> addUpdatePreSaleEnquiry({
    required Map<String, dynamic> body,
  }) async {
    try {
      var result = await customerInfoDatasource.apicallAddUpdatePreSaleEnquiry(
        body: body,
      );
      return right(result);
    } catch (error) {
      return left(Failure(message: ErrorHandler.getErrorMessage(error)));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> exportPreSaleEnquiry({
    required int pageNumber,
    required int pageSize,
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      var result = await customerInfoDatasource
          .apicallPullPreSaleEnquiryForExport(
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
