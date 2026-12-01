import 'package:get_it/get_it.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/procurement_enquiry/data/datasource/procurement_enquiry.datasource.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/procurement_enquiry/data/repository/procurement_enquiry.repository.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/procurement_enquiry/presentation/cubit/procurement_enquiry_cubit.dart';

void registerProcurementEnquiryDependencies(GetIt serviceLocator) {
  serviceLocator.registerSingleton<ProcurementEnquiryDatasource>(
    ProcurementEnquiryDatasourceImpl(),
  );
  serviceLocator.registerSingleton<ProcurementEnquiryRepository>(
    ProcurementEnquiryRepositoryImpl(
      procurementEnquiryDatasource:
          serviceLocator<ProcurementEnquiryDatasource>(),
    ),
  );

  //- CUBITS -
  serviceLocator.registerSingleton<ProcurementEnquiryCubit>(
    ProcurementEnquiryCubit(),
  );
}
