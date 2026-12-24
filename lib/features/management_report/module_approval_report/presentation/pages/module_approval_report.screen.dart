import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:k3h_erp_app/core/encryption_manager.dart';
import 'package:k3h_erp_app/core/route_authorization.dart';
import 'package:k3h_erp_app/features/management_report/module_approval_report/presentation/cubit/module_approval_report_cubit.dart';
import 'package:k3h_erp_app/routes/app_routes.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/widgets/app_bar/custom_app_bar.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';

class ModuleApprovalReportScreen extends StatefulWidget {
  const ModuleApprovalReportScreen({super.key});

  @override
  State<ModuleApprovalReportScreen> createState() =>
      _ModuleApprovalReportScreenState();
}

class _ModuleApprovalReportScreenState
    extends State<ModuleApprovalReportScreen> {
  // CUBIT
  late ModuleApprovalReportCubit _moduleApprovalReportCubit;
  // TEXT EDITING CONTROLLERS
  late TextEditingController _searchC;
  // AUTHORIZATION
  late AuthorizationModel _routeAuthorizationModel;
  @override
  void initState() {
    _moduleApprovalReportCubit = context.read<ModuleApprovalReportCubit>();
    _initialiseControllers();
    _routeAuthorizationModel =
        Authorization.routeAuthorizationMap[AppRoutes.moduleApprovalReport]!;
    _moduleApprovalReportCubit.getModuleApprovalReportList(context, 1);
    super.initState();
  }

  void _initialiseControllers() {
    _searchC = TextEditingController();
  }

  @override
  void dispose() {
    _searchC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        screenTitle: "Module Approval Report",
        authorization: _routeAuthorizationModel,
        searchHintText: "Search By Employee Name",
        textController: _searchC,
        onSearchSubmit: (value) {
          _moduleApprovalReportCubit.searchModuleApprovalReport(context, value);
        },
        onExportCallback: (value) {
          _moduleApprovalReportCubit.exportExcelPdf(context, value);
        },
      ),
      body: BlocBuilder<ModuleApprovalReportCubit, ModuleApprovalReportState>(
        builder: (context, state) {
          if (state.isLoading == true &&
              state.moduleApprovalReportList.isEmpty) {
            return Center(child: loader());
          }
          if (state.moduleApprovalReportList.isEmpty) {
            return Center(
              child: noDataWidget(
                message: "No Module Approval Report Data Found",
              ),
            );
          }
          return ListView.builder(
            itemCount: state.moduleApprovalReportList.length,
            shrinkWrap: true,
            physics: AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 10.sp),
            itemBuilder: (context, index) {
              final moduleApprovalReport =
                  state.moduleApprovalReportList[index];

              return Container(
                margin: EdgeInsets.only(bottom: 10.sp),
                padding: EdgeInsets.all(12.sp),
                decoration: commonCardDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              goRouter.pushNamed(
                                AppRoutes.viewModuleApprovalReport,
                                queryParameters: {
                                  "employeeId": Uri.encodeQueryComponent(
                                    EncryptionManager.encryptData(
                                      moduleApprovalReport.employeeId
                                          .toString(),
                                    ),
                                  ),
                                },
                              );
                            },
                            child: Text(
                              moduleApprovalReport.employeeName,
                              style: AppTextStyle.ts14M(
                                color: AppColor.primary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    buildRowTitleValue(
                      title: "Email Id",
                      value: moduleApprovalReport.emailId,
                      singleLine: false,
                    ),
                    buildRowTitleValue(
                      title: "Mobile Number",
                      value: "+91 ${moduleApprovalReport.mobileNumber}",
                      singleLine: false,
                    ),
                    buildRowTitleValue(
                      title: "Number Of Approval",
                      value: moduleApprovalReport.myApprovalCount.toString(),
                      singleLine: false,
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
