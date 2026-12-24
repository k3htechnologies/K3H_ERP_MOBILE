import 'package:get_it/get_it.dart';
import 'package:k3h_erp_app/features/management_report/module_approval_report/data/datasource/module_approval_report.datasource.dart';
import 'package:k3h_erp_app/features/management_report/module_approval_report/data/repository/module_approval_report.repository.dart';
import 'package:k3h_erp_app/features/management_report/module_approval_report/presentation/cubit/module_approval_report_cubit.dart';

void registerModuleApprovalReportDependencies(GetIt serviceLocator) {
  serviceLocator.registerSingleton<ModuleApprovalReportDatasource>(
    ModuleApprovalReportDatasourceImpl(),
  );
  serviceLocator.registerSingleton<ModuleApprovalReportRepository>(
    ModuleApprovalReportRepositoryImpl(
      moduleApprovalReportDatasource:
          serviceLocator<ModuleApprovalReportDatasource>(),
    ),
  );

  //- CUBITS -
  serviceLocator.registerSingleton<ModuleApprovalReportCubit>(
    ModuleApprovalReportCubit(),
  );
}
