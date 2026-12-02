import 'package:k3h_erp_app/core/error_handler.dart';
import 'package:k3h_erp_app/service/base_client.dart';

abstract interface class QuotationDatasource {
  Future<Map<String, dynamic>> apiCallPullSelectedVendorForQuotation({
    required int projectId,
    required int materialRequisitionId,
    required String uniquekey,
  });
  Future<Map<String, dynamic>> apiCallAddVendorForQuotation({
    required Map<String, dynamic> body,
  });
}

class QuotationDatasourceImpl implements QuotationDatasource {
  final baseClient = BaseClient();
  @override
  Future<Map<String, dynamic>> apiCallPullSelectedVendorForQuotation({
    required int projectId,
    required int materialRequisitionId,
    required String uniquekey,
  }) async {
    try {
      String pullSelectedVendorForQuotationUrl =
          "MaterialRequisitionForEnquiry/PullSelectedVendorForEnquiry?MaterialRequisitionId=$materialRequisitionId&Uniquekey=$uniquekey&ProjectId=$projectId";

      var networkResponse = await baseClient.getRequestWithAuthentication(
        pullSelectedVendorForQuotationUrl,
      );
      return {
        // 'data': List<RequisitionVendorModel>.from(
        //   networkResponse["data"].map(
        //     (e) => RequisitionVendorModel.fromJson(e),
        //   ),
        // ),
        'totalNumberOfRecord': networkResponse['totalNumberOfRecord'],
      };
    } catch (e) {
      throw Exception(ErrorHandler.getErrorMessage(e));
    }
  }

  @override
  Future<Map<String, dynamic>> apiCallAddVendorForQuotation({
    required Map<String, dynamic> body,
  }) async {
    try {
      String addVendorForQuotationUrl =
          "MaterialRequisitionForEnquiry/AddVendorForEnquiry";

      var networkResponse = await baseClient.postRequestWithAuthentication(
        addVendorForQuotationUrl,
        body,
      );
      return networkResponse;
    } catch (e) {
      throw Exception(ErrorHandler.getErrorMessage(e));
    }
  }
}
