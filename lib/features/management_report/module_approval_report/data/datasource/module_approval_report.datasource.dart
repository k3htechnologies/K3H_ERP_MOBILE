import 'package:k3h_erp_app/features/dashboard/data/model/module_approval.model.dart';
import 'package:k3h_erp_app/features/management_report/module_approval_report/data/model/module_approval_report.model.dart';
import 'package:k3h_erp_app/service/base_client.dart';
import 'package:k3h_erp_app/service/exceptions.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';

abstract interface class ModuleApprovalReportDatasource {
  Future<Map<String, dynamic>> apicallPullModuleApprovalReport({
    required int pageNumber,
    required int pageSize,
    Map<String, dynamic>? queryParams,
  });
  Future<Map<String, dynamic>> apicallPullModuleApproval({
    required int employeeId,
    Map<String, dynamic>? queryParams,
  });

  Future<Map<String, dynamic>> apicallPullModuleApprovalReportForExport({
    required int pageNumber,
    required int pageSize,
    Map<String, dynamic>? queryParams,
  });
}

class ModuleApprovalReportDatasourceImpl
    extends ModuleApprovalReportDatasource {
  final BaseClient baseClient = BaseClient();

  @override
  Future<Map<String, dynamic>> apicallPullModuleApprovalReport({
    required int pageNumber,
    required int pageSize,
    Map<String, dynamic>? queryParams,
  }) async {
    String pullChannelPartnerUrl({
      required int pageSize,
      required int pageNumber,
      Map<String, dynamic>? queryParams,
    }) {
      String url =
          "ManagementReport/PullModuleApprovalReport?PageSize=$pageSize&PageNumber=$pageNumber";
      url += queryParamsFormatter(queryParams: queryParams);
      return url;
    }

    try {
      var networkResponse = await baseClient.getRequestWithAuthentication(
        pullChannelPartnerUrl(
          pageSize: pageSize,
          pageNumber: pageNumber,
          queryParams: queryParams,
        ),
      );
      return {
        'data': List<ModuleApprovalReportModel>.from(
          networkResponse["data"].map(
            (e) => ModuleApprovalReportModel.fromJson(e),
          ),
        ),
        'totalNumberOfRecord': networkResponse['totalNumberOfRecord'],
      };
    } catch (error) {
      if (error is TokenExpiredException) {
        apicallPullModuleApprovalReport(
          pageNumber: pageNumber,
          pageSize: pageSize,
          queryParams: queryParams,
        );
      }
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> apicallPullModuleApproval({
    required int employeeId,
    Map<String, dynamic>? queryParams,
  }) async {
    String pullChannelPartnerUrl({
      required int employeeId,
      Map<String, dynamic>? queryParams,
    }) {
      String url = "Dashboard/PullModuleApproval?EmployeeId=$employeeId";
      url += queryParamsFormatter(queryParams: queryParams);
      return url;
    }

    try {
      var networkResponse = await baseClient.getRequestWithAuthentication(
        pullChannelPartnerUrl(employeeId: employeeId, queryParams: queryParams),
      );
      return {
        'data': List<ModuleApprovalModel>.from(
          networkResponse["data"].map((e) => ModuleApprovalModel.fromJson(e)),
        ),
        'totalNumberOfRecord': networkResponse['totalNumberOfRecord'],
      };
    } catch (error) {
      if (error is TokenExpiredException) {
        apicallPullModuleApproval(employeeId: employeeId);
      }
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> apicallPullModuleApprovalReportForExport({
    required int pageNumber,
    required int pageSize,
    Map<String, dynamic>? queryParams,
  }) async {
    String pullTermSheetExportUrl({
      required int pageSize,
      required int pageNumber,
      Map<String, dynamic>? queryParams,
    }) {
      String url =
          "ManagementReport/PullModuleApprovalReport?PageSize=$pageSize&PageNumber=$pageNumber";
      queryParams?.forEach((key, value) => url += "&$key=$value");
      return url;
    }

    try {
      var networkResponse = await baseClient.getRequestWithAuthentication(
        pullTermSheetExportUrl(
          pageSize: pageSize,
          pageNumber: pageNumber,
          queryParams: queryParams,
        ),
      );
      return {
        'data': networkResponse['data'],
        'totalNumberOfRecord': networkResponse['totalNumberOfRecord'],
      };
    } catch (error) {
      if (error is TokenExpiredException) {
        apicallPullModuleApprovalReportForExport(
          pageNumber: pageNumber,
          pageSize: pageSize,
          queryParams: queryParams,
        );
      }
      rethrow;
    }
  }
}
