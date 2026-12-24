import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:k3h_erp_app/core/route_authorization.dart';
import 'package:k3h_erp_app/features/dashboard/data/model/module_approval.model.dart';

import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/widgets/app_bar/custom_app_bar_with_back_button.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';

class ViewPerModuleScreen extends StatefulWidget {
  final List<ModuleApprovalModel> moduleApprovalModel;
  const ViewPerModuleScreen({super.key, required this.moduleApprovalModel});

  @override
  State<ViewPerModuleScreen> createState() => _ViewPerModuleScreenState();
}

class _ViewPerModuleScreenState extends State<ViewPerModuleScreen> {
  @override
  Widget build(BuildContext context) {
    final documents = widget.moduleApprovalModel;

    return Scaffold(
      appBar: CustomAppBarWithBackButton(
        screenTitle: "Module Approval Report",
        authorization: AuthorizationModel(),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20.sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: documents.length,
                  itemBuilder: (context, index) {
                    final item = documents[index];
                    return Container(
                      margin: EdgeInsets.only(bottom: 12.sp),
                      padding: EdgeInsets.all(12.sp),
                      decoration: commonCardDecoration(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          buildRowTitleValue(
                            title: "Project Name",
                            value: item.projectName,
                          ),
                          buildRowTitleValue(
                            title: "Building",
                            value: item.buildingNumber,
                          ),
                          buildRowTitleValue(title: "Wing", value: item.wing),
                          buildRowTitleValue(title: "Floor", value: item.floor),
                          buildRowTitleValue(title: "Flat", value: item.flat),
                          buildRowTitleValue(
                            title: "Applicant Name",
                            value: item.applicantName,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
