import 'package:k3h_erp_app/features/vendor_management/data/model/vendor.model.dart';
import 'package:k3h_erp_app/service/base_client.dart';
import 'package:k3h_erp_app/service/exceptions.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';

abstract interface class ProcurementEnquiryDatasource {
  Future<Map<String, dynamic>> apiCallToPullVendorForEnquiry({
    required int materialRequisitionId,
    required String materialRequisitionDetailId,
    required String uniquekey,
    required int projectId,
    Map<String, dynamic>? queryParams,
  });
  Future<Map<String, dynamic>> apicallAddVendorForEnquiry({
    required Map<String, String> body,
  });
}

class ProcurementEnquiryDatasourceImpl implements ProcurementEnquiryDatasource {
  final baseClient = BaseClient();
  @override
  Future<Map<String, dynamic>> apiCallToPullVendorForEnquiry({
    required int materialRequisitionId,
    required String materialRequisitionDetailId,
    required String uniquekey,
    required int projectId,
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      String pullVendorForEnquiryUrl({
        required int materialRequisitionId,
        required String materialRequisitionDetailId,
        required String uniquekey,
        required int projectId,
        Map<String, dynamic>? queryParams,
      }) {
        String url =
            "MaterialRequisitionForEnquiry/PullVendorForEnquiry"
            "?MaterialRequisitionId=$materialRequisitionId"
            "&MaterialRequisitionDetailId=$materialRequisitionDetailId"
            "&Uniquekey=$uniquekey"
            "&ProjectId=$projectId";
        url += queryParamsFormatter(queryParams: queryParams);
        return url;
      }

      var networkResponse = await baseClient.getRequestWithAuthentication(
        pullVendorForEnquiryUrl(
          materialRequisitionId: materialRequisitionId,
          materialRequisitionDetailId: materialRequisitionDetailId,
          uniquekey: uniquekey,
          projectId: projectId,
          queryParams: queryParams,
        ),
      );
      return {
        'data': List<VendorModel>.from(
          networkResponse["data"].map((e) => VendorModel.fromJson(e)),
        ),
        'totalNumberOfRecord': networkResponse['totalNumberOfRecord'],
      };
    } catch (e) {
      if (e is TokenExpiredException) {
        apiCallToPullVendorForEnquiry(
          materialRequisitionId: materialRequisitionId,
          materialRequisitionDetailId: materialRequisitionDetailId,
          uniquekey: uniquekey,
          projectId: projectId,
          queryParams: queryParams,
        );
      }
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> apicallAddVendorForEnquiry({
    required Map<String, String> body,
  }) async {
    String addVendorForEnquiryUrl =
        "MaterialRequisitionForEnquiry/AddVendorForEnquiry";
    try {
      var networkResponse = await baseClient.postRequestWithAuthentication(
        addVendorForEnquiryUrl,
        body,
      );
      return {
        'message': networkResponse['message'],
        'totalNumberOfRecord': networkResponse['totalNumberOfRecord'],
      };
    } catch (error) {
      if (error is TokenExpiredException) {
        apicallAddVendorForEnquiry(body: body);
      }
      rethrow;
    }
  }
}
