import 'package:k3h_erp_app/features/procurement/material_requisition/grn/data/model/grn.model.dart';
import 'package:k3h_erp_app/service/base_client.dart';
import 'package:k3h_erp_app/service/exceptions.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';

abstract interface class GrnDatasource {
  Future<Map<String, dynamic>> apiCallToPullGrn({
    required int materialRequisitionId,
    required String uniqueyKey,
    required int projectId,
    Map<String, dynamic>? queryParams,
  });
  Future<Map<String, dynamic>> apiCallToAddUpdateGrn({
    required Map<String, String> body,
    required List<Map<String, dynamic>> fileList,
  });
  Future<Map<String, dynamic>> apiCallToDeleteGrn({
    required int materialRequisitionGRNId,
    required String uniqueKey,
    required int materialRequisitionId,
    required int projectId,
  });
  Future<Map<String, dynamic>> apiCallToGenerateMaterialRequisitionGrnPDF({
    required int materialRequisitionId,
    required String uniqueyKey,
    required int projectId,
    Map<String, dynamic>? queryParams,
  });
}

class GrnDatasourceImpl implements GrnDatasource {
  final baseClient = BaseClient();
  @override
  Future<Map<String, dynamic>> apiCallToPullGrn({
    required int materialRequisitionId,
    required String uniqueyKey,
    required int projectId,
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      String pullGrnUrl({
        required int materialRequisitionId,
        required String uniqueyKey,
        required int projectId,
        Map<String, dynamic>? queryParams,
      }) {
        String url =
            "MaterialRequisitionGRN/PullMaterialRequisitionGRN?MaterialRequisitionId=$materialRequisitionId&Uniquekey=$uniqueyKey&ProjectId=$projectId";
        url += queryParamsFormatter(queryParams: queryParams);
        return url;
      }

      var networkResponse = await baseClient.getRequestWithAuthentication(
        pullGrnUrl(
          materialRequisitionId: materialRequisitionId,
          uniqueyKey: uniqueyKey,
          projectId: projectId,
          queryParams: queryParams,
        ),
      );
      return {
        'data': List<GRNModel>.from(
          networkResponse["data"].map((e) => GRNModel.fromJson(e)),
        ),
        'totalNumberOfRecord': networkResponse['totalNumberOfRecord'],
      };
    } catch (error) {
      if (error is TokenExpiredException) {
        return apiCallToPullGrn(
          materialRequisitionId: materialRequisitionId,
          uniqueyKey: uniqueyKey,
          projectId: projectId,
          queryParams: queryParams,
        );
      }
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> apiCallToAddUpdateGrn({
    required Map<String, String> body,
    required List<Map<String, dynamic>> fileList,
  }) async {
    try {
      String addUpdateGRN =
          "MaterialRequisitionGRN/AddUpdateMaterialRequisitionGRN";
      var networkResponse = await baseClient
          .multipartRequestWithAuthenticationBytes(
            addUpdateGRN,
            fileList,
            body,
          );
      return {
        'data': List<GRNModel>.from(
          networkResponse["data"].map((e) => GRNModel.fromJson(e)),
        ),
        "message": networkResponse['message'],
        'totalNumberOfRecord': networkResponse['totalNumberOfRecord'],
      };
    } catch (error) {
      if (error is TokenExpiredException) {
        return apiCallToAddUpdateGrn(body: body, fileList: fileList);
      }
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> apiCallToDeleteGrn({
    required int materialRequisitionGRNId,
    required String uniqueKey,
    required int materialRequisitionId,
    required int projectId,
  }) async {
    try {
      String deleteGRNUrl =
          "MaterialRequisitionGRN/DeleteMaterialRequisitionGRN?MaterialRequisitionGRNId=$materialRequisitionGRNId&Uniquekey=$uniqueKey&MaterialRequisitionId=$materialRequisitionId&ProjectId=$projectId";
      var networkResponse = await baseClient.deleteRequestWithAuthentication(
        deleteGRNUrl,
      );
      return {
        "message": networkResponse['message'],

        'totalNumberOfRecord': networkResponse['totalNumberOfRecord'],
      };
    } catch (error) {
      if (error is TokenExpiredException) {
        return apiCallToDeleteGrn(
          materialRequisitionGRNId: materialRequisitionGRNId,
          uniqueKey: uniqueKey,
          materialRequisitionId: materialRequisitionGRNId,
          projectId: projectId,
        );
      }
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> apiCallToGenerateMaterialRequisitionGrnPDF({
    required int materialRequisitionId,
    required String uniqueyKey,
    required int projectId,
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      String generateMaterialRequisitionGrnPDFUrl({
        required int materialRequisitionId,
        required String uniqueyKey,
        required int projectId,
        Map<String, dynamic>? queryParams,
      }) {
        String url =
            "MaterialRequisitionGRN/GenerateMaterialRequisitionGRNPDF?MaterialRequisitionId=$materialRequisitionId&Uniquekey=$uniqueyKey&ProjectId=$projectId";
        url += queryParamsFormatter(queryParams: queryParams);
        return url;
      }

      var networkResponse = await baseClient.getRequestWithAuthentication(
        generateMaterialRequisitionGrnPDFUrl(
          materialRequisitionId: materialRequisitionId,
          uniqueyKey: uniqueyKey,
          projectId: projectId,
          queryParams: queryParams,
        ),
      );
      return {
        'data': networkResponse["data"],
        'totalNumberOfRecord': networkResponse['totalNumberOfRecord'],
      };
    } catch (error) {
      if (error is TokenExpiredException) {
        return apiCallToGenerateMaterialRequisitionGrnPDF(
          materialRequisitionId: materialRequisitionId,
          uniqueyKey: uniqueyKey,
          projectId: projectId,
          queryParams: queryParams,
        );
      }
      rethrow;
    }
  }
}
