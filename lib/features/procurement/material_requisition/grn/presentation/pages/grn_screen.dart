import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:k3h_erp_app/core/encryption_manager.dart';
import 'package:k3h_erp_app/features/channel_partner_module/dar_allocation/presentation/pages/widgets/expandable_text_column.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/grn/presentation/pages/widgets/grn_material_card.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/data/model/material_requisition.model.dart';
import 'package:k3h_erp_app/routes/app_routes.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/dialog_helper.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_icon_button.dart';
import 'package:k3h_erp_app/widgets/expansion_tile/custom_expansion_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/grn/presentation/cubit/grn_cubit.dart';
import 'package:k3h_erp_app/widgets/app_bar/custom_export_button.dart';
import 'package:k3h_erp_app/widgets/app_bar/search_widget.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_button.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/grn/data/model/grn.model.dart';

class GRNScreen extends StatefulWidget {
  final MaterialRequisitionModel overview;
  const GRNScreen({super.key, required this.overview});
  @override
  State<GRNScreen> createState() => _GRNScreenState();
}

class _GRNScreenState extends State<GRNScreen> {
  late GrnCubit _grnCubit;
  late TextEditingController _searchC;

  @override
  void initState() {
    super.initState();
    _grnCubit = context.read<GrnCubit>();
    _searchC = TextEditingController();
    _grnCubit.getAllGRNList(
      context: context,
      materialRequisitionId: widget.overview.materialRequisitionId,
      uniqueKey: widget.overview.uniquekey,
      projectId: widget.overview.projectId,
    );
  }

  @override
  void dispose() {
    _searchC.dispose();
    super.dispose();
  }

  String _enc(String value) =>
      Uri.encodeQueryComponent(EncryptionManager.encryptData(value));

  void showDeleteDialogForGrn({
    required GRNModel grnModel,
    required int index,
  }) async {
    final result = await DialogHelper.deleteDialog(
      context,
      'You are about to delete a Material Requisition GRN ?',
      'Deleting this Material Requisition GRN will permanently remove all associated data.',
    );
    if (result && mounted) {
      _grnCubit.deleteGRN(
        context: context,
        grnModel: grnModel,
        projectId: grnModel.projectId,
        index: index,
      );
    }
  }

  void _editGrn(GRNModel grn, int index) => goRouter.pushNamed(
    AppRoutes.addGrn,
    queryParameters: {
      "grnMaterial": _enc(jsonEncode(grn.toJson())),
      "index": index.toString(),
      "materialRequisitionId": _enc(
        widget.overview.materialRequisitionId.toString(),
      ),
      "projectId": _enc(widget.overview.projectId.toString()),
      "uniquekey": _enc(widget.overview.uniquekey),
    },
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: SearchWidget(
                onSubmit: (val) {},
                hintText: "Search By Challan Number",
                textController: _searchC,
              ),
            ),
            CustomIconButton.add(
              onPressed: () async {
                await _grnCubit.clearMaterialList();
                await goRouter.pushNamed(
                  AppRoutes.addGrn,
                  queryParameters: {
                    "materialRequisitionId": _enc(
                      widget.overview.materialRequisitionId.toString(),
                    ),
                    "projectId": _enc(widget.overview.projectId.toString()),
                    "uniquekey": _enc(widget.overview.uniquekey),
                  },
                );
              },
            ),
            CustomExportButton(onExport: (v) {}),
          ],
        ),
        const SizedBox(height: 10),
        Expanded(
          child: BlocBuilder<GrnCubit, GrnState>(
            builder: (context, state) {
              if (state.isLoading ?? true) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state.filteredGRNList.isEmpty) {
                return Center(child: noDataWidget());
              }
              return ListView.separated(
                itemCount: state.filteredGRNList.length,
                separatorBuilder:
                    (context, index) => verticalSpacing(height: 8),
                itemBuilder: (context, index) {
                  final grn = state.filteredGRNList[index];
                  return _buildGrnItem(
                    key: ValueKey(grn.materialRequisitionGrnId),
                    grn: grn,
                    index: index,
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildGrnItem({
    required Key key,
    required GRNModel grn,
    required int index,
  }) {
    final isPaid = grn.isInvoicePaymentCompleted ?? false;
    final materials = grn.materialRequisitionDetailGrnData;

    return CustomExpandableCard(
      key: key,
      padding: EdgeInsets.all(10.w),
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8.w,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(grn.vendorName, style: AppTextStyle.ts14SB()),
                    vendorCompanyTile(companyName: grn.companyName),
                  ],
                ),
              ),
              CustomIconButton.edit(
                isDisabled: isPaid,
                onPressed: () => _editGrn(grn, index),
              ),
              CustomIconButton.delete(
                isDisabled: isPaid,
                onPressed:
                    () => showDeleteDialogForGrn(grnModel: grn, index: index),
              ),
            ],
          ),
        ],
      ),
      headerBottom: _buildGrnSummary(grn),
      body:
          materials.isEmpty
              ? const SizedBox.shrink()
              : Container(
                width: double.infinity,
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: AppColor.lightBlue.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Material Details", style: AppTextStyle.ts12SB()),
                    for (final m in materials) ...[
                      Divider(height: 20.h, color: AppColor.dividerColor),
                      GrnMaterialCard(material: m),
                    ],
                  ],
                ),
              ),
    );
  }

  Widget _buildGrnSummary(GRNModel grn) => Container(
    width: double.infinity,
    margin: EdgeInsets.only(top: 10.h),
    padding: EdgeInsets.all(10.w),
    decoration: BoxDecoration(
      color: AppColor.grey2.withValues(alpha: 0.2),
      borderRadius: BorderRadius.circular(4),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: 10.w,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildColumnTitleValue(
              titleTextStyle: AppTextStyle.ts12M(color: AppColor.grey),
              title: "Challan Number",
              value: grn.challanNumber,
            ),
            buildColumnTitleValue(
              titleTextStyle: AppTextStyle.ts12M(color: AppColor.grey),
              title: "Vehicle Number",
              value: grn.vehicleNumber,
            ),
          ],
        ),
        Divider(height: 20.h, color: AppColor.dividerColor),
        ExpandableTextColumn(
          titleTextStyle: AppTextStyle.ts12M(color: AppColor.grey),
          title: "Remark",
          value: grn.remarks,
        ),
        Divider(height: 20.h, color: AppColor.dividerColor),
        Row(
          spacing: 10.w,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildColumnTitleValue(
              titleTextStyle: AppTextStyle.ts12M(color: AppColor.grey),
              title: "Challan",
              value: grn.uploadChallanUrl,
              customValueWidget: CustomButton.documentOutline(
                isDisable: grn.uploadChallanUrl.isEmpty,
                onPressed: () {
                  if (grn.uploadChallanUrl.isNotEmpty) {
                    showFilePreviewDialog(
                      title: "Challan Document",
                      context,
                      grn.uploadChallanUrl.split(","),
                    );
                  }
                },
              ),
            ),
            buildColumnTitleValue(
              titleTextStyle: AppTextStyle.ts12M(color: AppColor.grey),
              title: "Proof Of Document",
              value: grn.proofOfDocumentUrl,
              customValueWidget: CustomButton.documentOutline(
                isDisable: grn.proofOfDocumentUrl.isEmpty,
                onPressed: () {
                  if (grn.proofOfDocumentUrl.isNotEmpty) {
                    showFilePreviewDialog(
                      title: "Proof Of Document",
                      context,
                      grn.proofOfDocumentUrl.split(","),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
