import 'package:get_it/get_it.dart';
import 'package:k3h_erp_app/features/pre_sale/customer_info/data/datasource/customer_info.datasource.dart';
import 'package:k3h_erp_app/features/pre_sale/customer_info/data/repository/customer_info.repository.dart';
import 'package:k3h_erp_app/features/pre_sale/customer_info/presentation/cubit/customer_info_cubit.dart';

void registerCustomerInfoDependencies(GetIt serviceLocator) {
  serviceLocator.registerSingleton<CustomerInfoDatasource>(
    CustomerInfoDatasourceImpl(),
  );
  serviceLocator.registerSingleton<CustomerInfoRepository>(
    CustomerInfoRepositoryImpl(
      customerInfoDatasource: serviceLocator<CustomerInfoDatasource>(),
    ),
  );

  //- CUBITS -
  serviceLocator.registerSingleton<CustomerInfoCubit>(CustomerInfoCubit());
}
