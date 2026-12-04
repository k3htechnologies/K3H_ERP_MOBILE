import 'package:k3h_erp_app/core/error_handler.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/quotation/data/model/quotation.model.dart';
import 'package:k3h_erp_app/service/base_client.dart';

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
      throw Exception(ErrorHandler.getErrorMessage(e));
    }
  }
}
