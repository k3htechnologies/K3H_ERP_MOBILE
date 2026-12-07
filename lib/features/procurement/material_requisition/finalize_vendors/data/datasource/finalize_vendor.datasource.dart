import 'package:k3h_erp_app/features/procurement/material_requisition/finalize_vendors/data/model/material_wise_quotation.model.dart';
import 'package:k3h_erp_app/service/base_client.dart';
import 'package:k3h_erp_app/service/exceptions.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';

abstract interface class FinalizeVendorDatasource {
  Future<Map<String, dynamic>> apiCallAddFinalizedVendor({
    required Map<String, dynamic> body,
  });

  Future<Map<String, dynamic>> apiCallPullMaterialWiseQuotation({
    required int materialRequisitionId,
    int? projectId,
    String? uniquekey,
    Map<String, dynamic>? queryParams,
  });

  Future<Map<String, dynamic>> apiCallRevokeFinalizationVendor({
    required Map<String, dynamic> body,
  });
}

class FinalizeVendorDatasourceImpl implements FinalizeVendorDatasource {
  final baseClient = BaseClient();

  // ADD FINALIZED VENDOR
  @override
  Future<Map<String, dynamic>> apiCallAddFinalizedVendor({
    required Map<String, dynamic> body,
  }) async {
    String addFinalizedVendorUrl =
        'MaterialRequisitionFinalizedVendor/AddFinalizedVendor';

    try {
      var networkResponse = await baseClient.postRequestWithAuthentication(
        addFinalizedVendorUrl,
        body,
      );

      return {
        'message': networkResponse['message'],
        'totalNumberOfRecord': networkResponse['totalNumberOfRecord'],
      };
    } catch (error) {
      if (error is TokenExpiredException) {
        return await apiCallAddFinalizedVendor(body: body);
      }
      rethrow;
    }
  }

  // PULL MATERIAL WISE QUOTATION
  @override
  Future<Map<String, dynamic>> apiCallPullMaterialWiseQuotation({
    required int materialRequisitionId,
    int? projectId,
    String? uniquekey,
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      String pullMaterialWiseQuotationUrl({
        required int materialRequisitionId,
        int? projectId,
        String? uniquekey,
        Map<String, dynamic>? queryParams,
      }) {
        String url =
            'MaterialRequisitionFinalizedVendor/PullMaterialWiseQuotation'
            '?MaterialRequisitionId=$materialRequisitionId';

        if (projectId != null && projectId != 0) {
          url += '&ProjectId=$projectId';
        }

        if (uniquekey != null && uniquekey.trim().isNotEmpty) {
          url += '&Uniquekey=${Uri.encodeQueryComponent(uniquekey.trim())}';
        }

        url += queryParamsFormatter(queryParams: queryParams);
        return url;
      }

      var networkResponse = await baseClient.getRequestWithAuthentication(
        pullMaterialWiseQuotationUrl(
          materialRequisitionId: materialRequisitionId,
          projectId: projectId,
          uniquekey: uniquekey,
          queryParams: queryParams,
        ),
      );

      return {
        'data': List<MaterialWiseQuotationModel>.from(
          networkResponse["data"].map(
            (e) => MaterialWiseQuotationModel.fromJson(e),
          ),
        ),
        'totalNumberOfRecord': networkResponse['totalNumberOfRecord'],
      };
    } catch (error) {
      if (error is TokenExpiredException) {
        return await apiCallPullMaterialWiseQuotation(
          materialRequisitionId: materialRequisitionId,
          projectId: projectId,
          uniquekey: uniquekey,
          queryParams: queryParams,
        );
      }
      rethrow;
    }
  }

  // REVOKE FINALIZATION VENDOR
  @override
  Future<Map<String, dynamic>> apiCallRevokeFinalizationVendor({
    required Map<String, dynamic> body,
  }) async {
    String revokeFinalizationVendorUrl =
        'MaterialRequisitionFinalizedVendor/revokeFinalizationVendor';

    try {
      var networkResponse = await baseClient.postRequestWithAuthentication(
        revokeFinalizationVendorUrl,
        body,
      );

      return {
        'message': networkResponse['message'],
        'totalNumberOfRecord': networkResponse['totalNumberOfRecord'],
      };
    } catch (error) {
      if (error is TokenExpiredException) {
        return await apiCallRevokeFinalizationVendor(body: body);
      }
      rethrow;
    }
  }
}
