import 'package:k3h_erp_app/core/error_handler.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/quotation/data/model/quotation.model.dart';
import 'package:k3h_erp_app/service/base_client.dart';
import 'package:k3h_erp_app/service/exceptions.dart';

abstract interface class QuotationDatasource {
  Future<Map<String, dynamic>> apiCallPullSelectedVendorForQuotation({
    required int projectId,
    required int materialRequisitionId,
    required String uniquekey,
  });
  Future<Map<String, dynamic>> apiCallAddUpdateMaterialRequisitionQuotation({
    required List<Map<String, dynamic>> fileList,
    required Map<String, String> body,
  });
  Future<Map<String, dynamic>> apiCallDeleteMaterialRequisitionQuotation({
    required int materialRequisitionQuotationTermsId,
    required String uniquekey,
    required int vendorId,
    required int projectId,
    required int materialRequisitionId,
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
          "MaterialRequisitionQuotation/PullSelectedVendorForQuotation?MaterialRequisitionId=$materialRequisitionId&Uniquekey=$uniquekey&ProjectId=$projectId";
      var networkResponse = await baseClient.getRequestWithAuthentication(
        pullSelectedVendorForQuotationUrl,
      );
      return {
        'data': List<VendorQuotationModel>.from(
          networkResponse["data"].map((e) => VendorQuotationModel.fromJson(e)),
        ),
        'totalNumberOfRecord': networkResponse['totalNumberOfRecord'],
      };
    } catch (e) {
      if (e is TokenExpiredException) {
        apiCallPullSelectedVendorForQuotation(
          projectId: projectId,
          materialRequisitionId: materialRequisitionId,
          uniquekey: uniquekey,
        );
      }
      throw Exception(ErrorHandler.getErrorMessage(e));
    }
  }

  @override
  Future<Map<String, dynamic>> apiCallAddUpdateMaterialRequisitionQuotation({
    required Map<String, String> body,
    required List<Map<String, dynamic>> fileList,
  }) async {
    try {
      String addVendorForQuotationUrl =
          "MaterialRequisitionQuotation/AddUpdateMaterialRequisitionQuotation";
      var networkResponse = await baseClient
          .multipartRequestWithAuthenticationBytes(
            addVendorForQuotationUrl,
            fileList,
            body,
          );
      return {
        'data': List<MaterialRequisitionQuotationTermsModel>.from(
          networkResponse["data"].map(
            (e) => MaterialRequisitionQuotationTermsModel.fromJson(e),
          ),
        ),
      };
    } catch (e) {
      if (e is TokenExpiredException) {
        apiCallAddUpdateMaterialRequisitionQuotation(
          body: body,
          fileList: fileList,
        );
      }
      throw Exception(ErrorHandler.getErrorMessage(e));
    }
  }

  @override
  Future<Map<String, dynamic>> apiCallDeleteMaterialRequisitionQuotation({
    required int materialRequisitionQuotationTermsId,
    required String uniquekey,
    required int vendorId,
    required int projectId,
    required int materialRequisitionId,
  }) async {
    try {
      String url =
          "MaterialRequisitionQuotation/DeleteMaterialRequisitionQuotation?MaterialRequisitionQuotationTermsId=$materialRequisitionQuotationTermsId&Uniquekey=$uniquekey&VendorId=$vendorId&ProjectId=$projectId&MaterialRequisitionId=$materialRequisitionId";
      var networkResponse = await baseClient.deleteRequestWithAuthentication(
        url,
      );
      return {"message": networkResponse['message']};
    } catch (error) {
      if (error is TokenExpiredException) {
        apiCallDeleteMaterialRequisitionQuotation(
          materialRequisitionQuotationTermsId:
              materialRequisitionQuotationTermsId,
          uniquekey: uniquekey,
          vendorId: vendorId,
          projectId: projectId,
          materialRequisitionId: materialRequisitionId,
        );
      }
      rethrow;
    }
  }
}
