import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k3h_erp_app/core/route_authorization.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/data/model/material_requisition.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/presentation/cubit/material_requisition_cubit.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/presentation/pages/widgets/material_requisition_summary_card.dart';
import 'package:k3h_erp_app/routes/app_routes.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/widgets/app_bar/custom_app_bar_with_back_button.dart';
import 'package:k3h_erp_app/widgets/app_bar/search_widget.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_icon_button.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';

class MaterialRequisitionStagesSummaryScreen extends StatefulWidget {
  final MaterialRequisitionModel materialRequisitionModel;

  const MaterialRequisitionStagesSummaryScreen({
    super.key,
    required this.materialRequisitionModel,
  });

  @override
  State<MaterialRequisitionStagesSummaryScreen> createState() =>
      _MaterialRequisitionStagesSummaryScreenState();
}

class _MaterialRequisitionStagesSummaryScreenState
    extends State<MaterialRequisitionStagesSummaryScreen> {
  late TextEditingController _searchC;
  late MaterialRequisitionCubit _materialRequisitionCubit;
  late AuthorizationModel _routeAuthorizationModel;

  @override
  void initState() {
    super.initState();
    _searchC = TextEditingController();
    _routeAuthorizationModel =
        Authorization.routeAuthorizationMap[AppRoutes.getMaterialRequisition] ??
        AuthorizationModel();
    _materialRequisitionCubit = context.read<MaterialRequisitionCubit>();
    _materialRequisitionCubit.getMaterialRequisitionStagesSummaryList(
      context: context,
      materialRequisitionId:
          widget.materialRequisitionModel.materialRequisitionId,
      projectId: widget.materialRequisitionModel.projectId,
    );
  }

  @override
  void dispose() {
    _searchC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final requisition = widget.materialRequisitionModel;
    return Scaffold(
      appBar: CustomAppBarWithBackButton(
        screenTitle: "Material requisition",
        authorization: _routeAuthorizationModel,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Text.rich(
              TextSpan(
                text:
                    requisition.systemGeneratedCode.isEmpty
                        ? "-"
                        : requisition.systemGeneratedCode,
                children: [
                  TextSpan(
                    text:
                        "  >  ${requisition.projectName.isEmpty ? "-" : requisition.projectName}",
                    style: AppTextStyle.ts14M(color: AppColor.grey),
                  ),
                  TextSpan(
                    text: "  >  ${requisition.materialRequisitionType}",
                    style: AppTextStyle.ts14M(color: AppColor.grey),
                  ),
                ],
              ),
              style: AppTextStyle.ts14M(color: AppColor.black),
            ),
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: SearchWidget(
                    hintText: "Search By Material / Sub Material",
                    textController: _searchC,
                    onSubmit:
                        (searchText) => _materialRequisitionCubit.searchSummary(
                          context: context,
                          searchText: searchText,
                          materialRequisitionId:
                              requisition.materialRequisitionId,
                          projectId: requisition.projectId,
                        ),
                  ),
                ),
                if (_routeAuthorizationModel.isExport)
                  CustomIconButton(
                    icon: Icon(
                      Icons.file_download_outlined,
                      size: 16,
                      color: AppColor.darkGreen,
                    ),
                    backgroundColor: AppColor.lightGreen,
                    onPressed: () {
                      _materialRequisitionCubit
                          .exportMaterialRequisitionSummaryExcel(
                            context,
                            materialRequisitionId:
                                widget
                                    .materialRequisitionModel
                                    .materialRequisitionId,
                            projectId:
                                widget.materialRequisitionModel.projectId,
                          );
                    },
                  ),
              ],
            ),
            Expanded(
              child: BlocBuilder<
                MaterialRequisitionCubit,
                MaterialRequisitionState
              >(
                builder: (context, state) {
                  final materials = state.materialRequisitionStagesSummaryList;

                  if (materials.isEmpty) {
                    return Center(
                      child:
                          (state.isLoading ?? false)
                              ? loader()
                              : noDataWidget(
                                message: "No Material Requisition Stages Found",
                              ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: materials.length,
                    itemBuilder:
                        (context, index) => MaterialStageSummaryCard(
                          key: ValueKey(
                            materials[index].materialRequisitionDetailId,
                          ),
                          item: materials[index],
                          projectName: requisition.projectName,
                        ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
