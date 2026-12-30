import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/data/model/invoice.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/data/model/invoice_payment.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/data/model/invoice_summary.model.dart';
import 'package:k3h_erp_app/service/base_client.dart';
import 'package:k3h_erp_app/service/exceptions.dart';

abstract interface class InvoiceDatasource {
  Future<Map<String, dynamic>> apicallGetMaterialRequisitionInvoice({
    required int projectId,
    required int materialRequisitionId,
    required int materialRequisitionGRNId,
    required int pageNumber,
    required int pageSize,
    Map<String, dynamic>? queryParams,
  });
  Future<Map<String, dynamic>> apicallAddUpdateMaterialRequisitionInvoice({
    required Map<String, String> body,
    required List<Map<String, dynamic>> fileList,
  });
  Future<Map<String, dynamic>> apicallDeleteMaterialRequisitionInvoice({
    required int projectId,
    required int materialRequisitionInvoiceId,
    required String uniquekey,
    required int materialRequisitionId,
  });
  Future<Map<String, dynamic>> apicallAddUpdateMaterialRequisitionPayment({
    required Map<String, String> body,
    required List<Map<String, dynamic>> fileList,
  });
  Future<Map<String, dynamic>> apicallGetMaterialRequisitionPayment({
    required int projectId,
    required int materialRequisitionInvoiceId,
    required int materialRequisitionId,
  });
  Future<Map<String, dynamic>> apicallPullFinalizedVendor({
    required int projectId,
    required int materialRequisitionId,
    required String uniquekey,
  });

  Future<Map<String, dynamic>> apiCallpullMaterialRequisitionInvoiceSummary({
    required int materialRequisitionId,
    Map<String, dynamic>? queryParams,
  });
}

class InvoiceDatasourceImpl implements InvoiceDatasource {
  final baseClient = BaseClient();
  @override
  Future<Map<String, dynamic>> apicallGetMaterialRequisitionInvoice({
    required int projectId,
    required int materialRequisitionId,
    required int materialRequisitionGRNId,
    required int pageNumber,
    required int pageSize,
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      String pullGetMaterialRequisitionInvoiceUrl({
        required int projectId,
        required int materialRequisitionId,
        required int materialRequisitionGRNId,
        required int pageNumber,
        required int pageSize,
        Map<String, dynamic>? queryParams,
      }) {
        String url =
            "MaterialRequisitionInvoice/PullMaterialRequisitionInvoice?PageSize=$pageSize&PageNumber=$pageNumber&ProjectId=$projectId&MaterialRequisitionId=$materialRequisitionId&MaterialRequisitionGRNId=$materialRequisitionGRNId";
        queryParams?.forEach((key, value) => url += "&$key=$value");
        return url;
      }

      var networkResponse = await baseClient.getRequestWithAuthentication(
        pullGetMaterialRequisitionInvoiceUrl(
          pageNumber: pageNumber,
          pageSize: pageSize,
          projectId: projectId,
          materialRequisitionId: materialRequisitionId,
          materialRequisitionGRNId: materialRequisitionGRNId,
          queryParams: queryParams,
        ),
      );
      return {
        'data': List<InvoiceModel>.from(
          networkResponse["data"].map((e) => InvoiceModel.fromJson(e)),
        ),
        'totalNumberOfRecord': networkResponse['totalNumberOfRecord'],
      };
    } catch (error) {
      if (error is TokenExpiredException) {
        return await apicallGetMaterialRequisitionInvoice(
          pageNumber: pageNumber,
          pageSize: pageSize,
          materialRequisitionId: materialRequisitionId,
          projectId: projectId,
          materialRequisitionGRNId: materialRequisitionGRNId,
          queryParams: queryParams,
        );
      }
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> apicallAddUpdateMaterialRequisitionInvoice({
    required Map<String, String> body,
    required List<Map<String, dynamic>> fileList,
  }) async {
    try {
      String addUpdateMaterialRequisitionInvoiceUrl =
          "MaterialRequisitionInvoice/AddUpdateMaterialRequisitionInvoice";
      var networkResponse = await baseClient
          .multipartRequestWithAuthenticationBytes(
            addUpdateMaterialRequisitionInvoiceUrl,
            fileList,
            body,
          );
      return networkResponse;
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> apicallDeleteMaterialRequisitionInvoice({
    required int projectId,
    required int materialRequisitionInvoiceId,
    required String uniquekey,
    required int materialRequisitionId,
  }) async {
    try {
      String deleteMaterialRequisitionInvoiceUrl({
        required int projectId,
        required int materialRequisitionInvoiceId,
        required String uniquekey,
        required int materialRequisitionId,
        Map<String, dynamic>? queryParams,
      }) {
        String url =
            "MaterialRequisitionInvoice/DeleteMaterialRequisitionInvoice?MaterialRequisitionInvoiceId=$materialRequisitionInvoiceId&Uniquekey=$uniquekey&MaterialRequisitionId=$materialRequisitionId&ProjectId=$projectId";
        queryParams?.forEach((key, value) => url += "&$key=$value");
        return url;
      }

      var networkResponse = await baseClient.deleteRequestWithAuthentication(
        deleteMaterialRequisitionInvoiceUrl(
          projectId: projectId,
          materialRequisitionInvoiceId: materialRequisitionInvoiceId,
          uniquekey: uniquekey,
          materialRequisitionId: materialRequisitionId,
        ),
      );
      return networkResponse;
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> apicallAddUpdateMaterialRequisitionPayment({
    required Map<String, String> body,
    required List<Map<String, dynamic>> fileList,
  }) async {
    try {
      String addUpdateMaterialRequisitionPayment =
          "MaterialRequisitionPayment/AddUpdateMaterialRequisitionPayment";
      var networkResponse = await baseClient
          .multipartRequestWithAuthenticationBytes(
            addUpdateMaterialRequisitionPayment,
            fileList,
            body,
          );
      return networkResponse;
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> apicallGetMaterialRequisitionPayment({
    required int projectId,
    required int materialRequisitionInvoiceId,
    required int materialRequisitionId,
  }) async {
    try {
      String pullGetMaterialRequisitionPaymentUrl({
        required int projectId,
        required int materialRequisitionInvoiceId,
        required int materialRequisitionId,
        Map<String, dynamic>? queryParams,
      }) {
        String url =
            "MaterialRequisitionPayment/PullMaterialRequisitionPayment?MaterialRequisitionInvoiceId=$materialRequisitionInvoiceId&MaterialRequisitionId=$materialRequisitionId&ProjectId=$projectId";
        queryParams?.forEach((key, value) => url += "&$key=$value");
        return url;
      }

      var networkResponse = await baseClient.getRequestWithAuthentication(
        pullGetMaterialRequisitionPaymentUrl(
          projectId: projectId,
          materialRequisitionInvoiceId: materialRequisitionInvoiceId,
          materialRequisitionId: materialRequisitionId,
        ),
      );
      return {
        'data': List<MaterialRequisitionPaymentModel>.from(
          networkResponse["data"].map(
            (e) => MaterialRequisitionPaymentModel.fromJson(e),
          ),
        ),
        'totalNumberOfRecord': networkResponse['totalNumberOfRecord'],
      };
    } catch (error) {
      if (error is TokenExpiredException) {
        return await apicallGetMaterialRequisitionPayment(
          projectId: projectId,
          materialRequisitionInvoiceId: materialRequisitionInvoiceId,
          materialRequisitionId: materialRequisitionId,
        );
      }
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> apicallPullFinalizedVendor({
    required int projectId,
    required int materialRequisitionId,
    required String uniquekey,
  }) async {
    try {
      String pullFinalizedVendorUrl({
        required int projectId,
        required int materialRequisitionId,
        required String uniquekey,
        Map<String, dynamic>? queryParams,
      }) {
        String url =
            "MaterialRequisitionForEnquiry/PullFinalizedVendor?MaterialRequisitionId=$materialRequisitionId&Uniquekey=$uniquekey&ProjectId=$projectId";
        queryParams?.forEach((key, value) => url += "&$key=$value");
        return url;
      }

      var networkResponse = await baseClient.getRequestWithAuthentication(
        pullFinalizedVendorUrl(
          projectId: projectId,
          materialRequisitionId: materialRequisitionId,
          uniquekey: uniquekey,
        ),
      );
      return networkResponse;
    } catch (error) {
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> apiCallpullMaterialRequisitionInvoiceSummary({
    required int materialRequisitionId,
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      String pullMaterialRequisitionInvoiceSummaryUrl({
        required int materialRequisitionId,
        Map<String, dynamic>? queryParams,
      }) {
        String url =
            "MaterialRequisitionInvoice/PullMaterialRequisitionInvoiceSummary?MaterialRequisitionId=$materialRequisitionId";
        queryParams?.forEach((key, value) => url += "&$key=$value");
        return url;
      }

      var networkResponse = await baseClient.getRequestWithAuthentication(
        pullMaterialRequisitionInvoiceSummaryUrl(
          materialRequisitionId: materialRequisitionId,
          queryParams: queryParams,
        ),
      );
      return {
        'data': List<InvoiceSummaryModel>.from(
          networkResponse["data"].map((e) => InvoiceSummaryModel.fromJson(e)),
        ),
        'totalNumberOfRecord': networkResponse['totalNumberOfRecord'],
      };
    } catch (error) {
      if (error is TokenExpiredException) {
        return await apiCallpullMaterialRequisitionInvoiceSummary(
          materialRequisitionId: materialRequisitionId,
        );
      }
      rethrow;
    }
  }
}
