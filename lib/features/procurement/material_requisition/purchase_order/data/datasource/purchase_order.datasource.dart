import 'package:k3h_erp_app/service/base_client.dart';

abstract class PurchaseOrderDatasource {
  Future<Map<String, dynamic>> apiCallToAddUpdateMaterialPurchaseOrder({
    required Map<String, String> body,
    required List<Map<String, dynamic>> fileList,
  });
  Future<Map<String, dynamic>> apiCallToDeleteMaterialPurchaseOrder({
    required int projectId,
    required int materialRequisitionPOId,
    required String uniqueKey,
    required int materialRequisitionId,
  });
  Future<Map<String, dynamic>>
  apicallGenerateMaterialRequisitionPurchaseOrderPdf({
    required Map<String, String> body,
    required List<Map<String, dynamic>> fileList,
  });
}

class PurchaseOrderDatasourceImpl implements PurchaseOrderDatasource {
  final baseClient = BaseClient();
  @override
  Future<Map<String, dynamic>> apiCallToAddUpdateMaterialPurchaseOrder({
    required Map<String, String> body,
    required List<Map<String, dynamic>> fileList,
  }) async {
    try {
      String addUpdateMaterialPurchaseOrderUrl =
          "MaterialRequisitionPurchaseOrder/AddUpdateMaterialRequisitionPurchaseOrder";
      var networkResponse = await baseClient
          .multipartRequestWithAuthenticationBytes(
            addUpdateMaterialPurchaseOrderUrl,
            fileList,
            body,
          );
      return {'message': networkResponse['message']};
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> apiCallToDeleteMaterialPurchaseOrder({
    required int projectId,
    required int materialRequisitionPOId,
    required String uniqueKey,
    required int materialRequisitionId,
  }) async {
    try {
      String generateMaterialRequisitionPurchaseOrderPdf =
          "MaterialRequisitionPurchaseOrder/DeleteMaterialRequisitionPurchaseOrder?ProjectId=$projectId&MaterialRequisitionPurchaseOrderId=$materialRequisitionPOId&Uniquekey=$uniqueKey&MaterialRequisitionId=$materialRequisitionId";
      var networResponse = await baseClient.deleteRequestWithAuthentication(
        generateMaterialRequisitionPurchaseOrderPdf,
      );
      return {'message': networResponse['message']};
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>>
  apicallGenerateMaterialRequisitionPurchaseOrderPdf({
    required Map<String, String> body,
    required List<Map<String, dynamic>> fileList,
  }) async {
    try {
      String generateMaterialRequisitionPurchaseOrderPdf =
          "MaterialRequisitionPurchaseOrder/GenerateMaterialRequisitionPurchaseOrderPdf";
      var networkResponse = await baseClient
          .multipartRequestWithAuthenticationBytes(
            generateMaterialRequisitionPurchaseOrderPdf,
            fileList,
            body,
          );
      return {'totalNumberOfRecord': networkResponse['totalNumberOfRecord']};
    } catch (error) {
      rethrow;
    }
  }
}
