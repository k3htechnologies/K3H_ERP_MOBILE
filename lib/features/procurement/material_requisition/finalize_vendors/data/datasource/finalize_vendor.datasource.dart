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
    required int projectId,
    required String uniquekey,
    Map<String, dynamic>? queryParams,
  });
  Future<Map<String, dynamic>> apiCallPullSelectedVendorForQuotationForExport({
    required int materialRequisitionId,
    required int projectId,
    required String uniquekey,
    Map<String, dynamic>? queryParams,
  });
  Future<Map<String, dynamic>> apiCallRevokeFinalizedVendor({
    required Map<String, dynamic> body,
  });
}

class FinalizeVendorDatasourceImpl implements FinalizeVendorDatasource {
  final baseClient = BaseClient();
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
        'data': List<MaterialWiseQuotationModel>.from(
          networkResponse["data"].map(
            (e) => MaterialWiseQuotationModel.fromJson(e),
          ),
        ),
        'totalNumberOfRecord': networkResponse['totalNumberOfRecord'],
      };
    } catch (error) {
      if (error is TokenExpiredException) {
        return await apiCallAddFinalizedVendor(body: body);
      }
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> apiCallPullMaterialWiseQuotation({
    required int materialRequisitionId,
    required int projectId,
    required String uniquekey,
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      String pullMaterialWiseQuotationUrl({
        required int materialRequisitionId,
        required int projectId,
        required String uniquekey,
        Map<String, dynamic>? queryParams,
      }) {
        String url =
            'MaterialRequisitionFinalizedVendor/PullMaterialWiseQuotation'
            '?MaterialRequisitionId=$materialRequisitionId'
            '&ProjectId=$projectId'
            '&Uniquekey=${Uri.encodeQueryComponent(uniquekey.trim())}';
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

  @override
  Future<Map<String, dynamic>> apiCallPullSelectedVendorForQuotationForExport({
    required int materialRequisitionId,
    required int projectId,
    required String uniquekey,
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      String pullMaterialWiseQuotationForExportUrl({
        required int materialRequisitionId,
        required int projectId,
        required String uniquekey,
        Map<String, dynamic>? queryParams,
      }) {
        String url =
            'MaterialRequisitionQuotation/PullSelectedVendorForQuotation'
            '?MaterialRequisitionId=$materialRequisitionId'
            '&ProjectId=$projectId'
            '&Uniquekey=${Uri.encodeQueryComponent(uniquekey.trim())}';
        url += queryParamsFormatter(queryParams: queryParams);
        return url;
      }

      var networkResponse = await baseClient.getRequestWithAuthentication(
        pullMaterialWiseQuotationForExportUrl(
          materialRequisitionId: materialRequisitionId,
          projectId: projectId,
          uniquekey: uniquekey,
          queryParams: queryParams,
        ),
      );
      return {
        'data': networkResponse["data"],
        'totalNumberOfRecord': networkResponse['totalNumberOfRecord'],
      };
    } catch (error) {
      if (error is TokenExpiredException) {
        return await apiCallPullSelectedVendorForQuotationForExport(
          materialRequisitionId: materialRequisitionId,
          projectId: projectId,
          uniquekey: uniquekey,
          queryParams: queryParams,
        );
      }
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> apiCallRevokeFinalizedVendor({
    required Map<String, dynamic> body,
  }) async {
    String revokeFinalizedVendorUrl =
        'MaterialRequisitionFinalizedVendor/revokeFinalizationVendor';
    try {
      var networkResponse = await baseClient.postRequestWithAuthentication(
        revokeFinalizedVendorUrl,
        body,
      );
      return {'message': networkResponse['message']};
    } catch (error) {
      if (error is TokenExpiredException) {
        return await apiCallRevokeFinalizedVendor(body: body);
      }
      rethrow;
    }
  }
}
