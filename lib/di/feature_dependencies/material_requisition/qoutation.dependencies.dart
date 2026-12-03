import 'package:get_it/get_it.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/quotation/data/datasource/quotation.datasource.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/quotation/data/repository/quotation.repository.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/quotation/presentation/cubit/quotation_cubit.dart';

void registerQuotationDependencies(GetIt serviceLocator) {
  serviceLocator.registerSingleton<QuotationDatasource>(
    QuotationDatasourceImpl(),
  );
  serviceLocator.registerSingleton<QuotationRepository>(
    QuotationRepositoryImpl(
      quotationDatasource: serviceLocator<QuotationDatasource>(),
    ),
  );

  //- CUBITS -
  serviceLocator.registerSingleton<QuotationCubit>(QuotationCubit());
}
