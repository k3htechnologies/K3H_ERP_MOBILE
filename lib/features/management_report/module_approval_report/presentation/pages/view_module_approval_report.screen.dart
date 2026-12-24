import 'dart:convert';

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
import 'package:k3h_erp_app/widgets/app_bar/custom_app_bar_with_back_button.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ViewModuleApprovalReportScreen extends StatefulWidget {
  final int employeeId;
  const ViewModuleApprovalReportScreen({super.key, required this.employeeId});

  @override
  State<ViewModuleApprovalReportScreen> createState() =>
      _ViewModuleApprovalReportScreenState();
}

class _ViewModuleApprovalReportScreenState
    extends State<ViewModuleApprovalReportScreen> {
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
    _moduleApprovalReportCubit.getModuleApprovalList(
      context,
      employeeId: widget.employeeId,
    );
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
      appBar: CustomAppBarWithBackButton(
        screenTitle: "Module Approval Report",
        authorization: _routeAuthorizationModel,
      ),
      body: BlocBuilder<ModuleApprovalReportCubit, ModuleApprovalReportState>(
        builder: (context, state) {
          if (state.isLoading == true && state.moduleApprovalList.isEmpty) {
            return Center(child: loader());
          }
          if (state.moduleApprovalList.isEmpty) {
            return Center(
              child: noDataWidget(message: "No Module Approval Data Found"),
            );
          }

          final groupedApprovals = _moduleApprovalReportCubit
              .groupApprovalsByModule(state.moduleApprovalList);
          final moduleEntries = groupedApprovals.entries.toList();

          return RefreshIndicator(
            onRefresh: () async {
              _moduleApprovalReportCubit.getModuleApprovalList(
                context,
                employeeId: widget.employeeId,
              );
            },
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.all(12.sp),
                child: Column(
                  children: [
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: "Approval Report",
                            style: AppTextStyle.ts12M(color: AppColor.grey),
                          ),
                          TextSpan(
                            text: " : ",
                            style: AppTextStyle.ts14M(color: AppColor.grey),
                          ),
                          TextSpan(
                            text: state.moduleApprovalList.first.moduleName,
                            style: AppTextStyle.ts12M(color: AppColor.black),
                          ),
                        ],
                      ),
                    ),
                    verticalSpacing(),
                    Expanded(
                      child: ListView.builder(
                        itemCount: moduleEntries.length,
                        itemBuilder: (context, index) {
                          final entry = moduleEntries[index];

                          final moduleName = entry.key;
                          final moduleDocuments = entry.value;

                          final totalCount = moduleDocuments.length;
                          return _buildModuleApprovalCard(
                            title: moduleName,
                            totalCount: totalCount,
                            onTap: () {
                              goRouter.pushNamed(
                                AppRoutes.viewPerModuleReport,
                                queryParameters: {
                                  "moduleApprovalModel":
                                      Uri.encodeQueryComponent(
                                        EncryptionManager.encryptData(
                                          jsonEncode(
                                            moduleDocuments
                                                .map((e) => e.toJson())
                                                .toList(),
                                          ),
                                        ),
                                      ),
                                },
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildModuleApprovalCard({
    required String title,
    required int totalCount,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 20.0),
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: AppColor.primary, width: 4)),
          borderRadius: BorderRadius.circular(8.0),
          boxShadow: [
            BoxShadow(
              color: AppColor.white.withValues(alpha: 0.5),
              spreadRadius: 0,
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        padding: EdgeInsets.symmetric(vertical: 16.0, horizontal: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyle.ts14M(
                      color: AppColor.greyTitleAndValueColor,
                    ),
                  ),
                ),
                horizontalSpacing(width: 20),
                Container(
                  constraints: const BoxConstraints(minWidth: 32),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xffF0DEFF),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6.0,
                    vertical: 4.0,
                  ),
                  child: Text(
                    '$totalCount',
                    style: AppTextStyle.ts12SB(color: const Color(0xff7E22CE)),
                  ),
                ),

                horizontalSpacing(),
                Icon(LucideIcons.chevronRight, size: 20, color: AppColor.black),
              ],
            ),
            verticalSpacing(height: 12.0),
            Divider(
              height: 1,
              thickness: 0.2,
              color: AppColor.primary.withValues(alpha: 0.50),
            ),
          ],
        ),
      ),
    );
  }
}
