import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:k3h_erp_app/core/encryption_manager.dart';
import 'package:k3h_erp_app/core/models/user.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/grn/presentation/pages/widgets/grn_material_card.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/data/model/material_requisition.model.dart';
import 'package:k3h_erp_app/routes/app_routes.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/app_assets.dart';
import 'package:k3h_erp_app/utils/dialog_helper.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/utils/functions/utility_function.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_icon_button.dart';
import 'package:k3h_erp_app/widgets/expansion_tile/custom_expansion_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/grn/presentation/cubit/grn_cubit.dart';
import 'package:k3h_erp_app/widgets/app_bar/search_widget.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_button.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/grn/data/model/grn.model.dart';

class GRNScreen extends StatefulWidget {
  final MaterialRequisitionModel overview;
  final VoidCallback loadOverview;
  const GRNScreen({
    super.key,
    required this.overview,
    required this.loadOverview,
  });
  @override
  State<GRNScreen> createState() => _GRNScreenState();
}

class _GRNScreenState extends State<GRNScreen> {
  late GrnCubit _grnCubit;
  late TextEditingController _searchC;
  late UserModel user;
  @override
  void initState() {
    super.initState();
    _grnCubit = context.read<GrnCubit>();
    _searchC = TextEditingController();
    user = getCurrentUser();
    _grnCubit.getGrnList(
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
  String _lineKey(MaterialRequisitionDetailGrnDatum m) =>
      '${m.materialName}|${m.subMaterialName}';
  Map<String, double> _buildCumulative(List<GRNModel> allGrns) {
    final sorted = [...allGrns]..sort(
      (a, b) =>
          a.materialRequisitionGrnId.compareTo(b.materialRequisitionGrnId),
    );
    final running = <String, double>{};
    final result = <String, double>{};
    for (final g in sorted) {
      for (final m in g.materialRequisitionDetailGrnData) {
        final line = _lineKey(m);
        final total = (running[line] ?? 0) + m.totalReceivedMaterialQuantity;
        running[line] = total;
        result['${g.materialRequisitionGrnId}|$line'] = total;
      }
    }
    return result;
  }

  bool get _canAction {
    final employeeDept = user.departmentMasterId;
    final requisitionDept = widget.overview.departmentMasterId;
    return employeeDept == requisitionDept;
  }

  bool get _isRequisitionClosed {
    final status = (widget.overview.materialRequisitionStatus).toUpperCase();
    return status == 'COMPLETED' || status == 'CLOSED';
  }

  bool get _isAllQuantityReceived {
    final details = widget.overview.materialRequisitionDetailData;
    if (details.isEmpty) return false;
    return details.every((item) {
      final required = item.materialQuantity;
      final received = item.materialReceivedQuantityTillDate;
      return received >= required;
    });
  }

  bool get _hasPurchaseOrder {
    final details = widget.overview.materialRequisitionDetailData;
    if (details.isEmpty) return false;
    return details.any((item) => (item.purchaseOrderURL).trim().isNotEmpty);
  }

  bool get _canAdd =>
      _canAction &&
      !_isRequisitionClosed &&
      !_isAllQuantityReceived &&
      _hasPurchaseOrder;
  bool _isFirstRow(GRNModel grn, List<GRNModel> grnList) {
    final first = grnList.firstWhere(
      (g) => g.vendorId == grn.vendorId,
      orElse: () => grn,
    );
    return first.materialRequisitionGrnId == grn.materialRequisitionGrnId;
  }

  bool _canEditDelete(GRNModel grn, List<GRNModel> grnList) =>
      _canAction &&
      !_isRequisitionClosed &&
      _isFirstRow(grn, grnList) &&
      !(grn.isInvoiceCreated ?? false);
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
      final success = await _grnCubit.deleteGRN(
        context: context,
        grnModel: grnModel,
        projectId: grnModel.projectId,
        index: index,
      );
      if (success == true) {
        widget.loadOverview();
      }
    }
  }

  void _editGrn(GRNModel grn, int index) async {
    final success = await goRouter.pushNamed(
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
    if (success == true) {
      widget.loadOverview();
    }
  }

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
                onSubmit: _grnCubit.search,
                hintText: "Search By Challan Number",
                textController: _searchC,
              ),
            ),
            if (_canAdd)
              CustomIconButton.add(
                onPressed: () async {
                  await _grnCubit.clearMaterialList();
                  final success = await goRouter.pushNamed(
                    AppRoutes.addGrn,
                    queryParameters: {
                      "materialRequisitionId": _enc(
                        widget.overview.materialRequisitionId.toString(),
                      ),
                      "projectId": _enc(widget.overview.projectId.toString()),
                      "uniquekey": _enc(widget.overview.uniquekey),
                    },
                  );
                  if (success == true) {
                    widget.loadOverview();
                  }
                },
              ),
            if (context.select(
              (GrnCubit c) => c.state.filteredGRNList.isNotEmpty,
            )) ...[
              CustomButton(
                leading: Image.asset(AppAssets.pdfLogo, height: 20, width: 20),
                backgroundColor: AppColor.white,
                borderColor: AppColor.primary,
                textColor: AppColor.primary,
                text: "PDF",
                padding: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                onPressed: () {
                  _grnCubit.exportPdf(
                    context,
                    projectId: widget.overview.projectId,
                    materialRequisitionId:
                        widget.overview.materialRequisitionId,
                    uniquekey: widget.overview.uniquekey,
                  );
                },
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Expanded(
          child: BlocBuilder<GrnCubit, GrnState>(
            builder: (context, state) {
              if (state.isLoading ?? true) {
                return Center(child: loader());
              }
              if (state.filteredGRNList.isEmpty) {
                return Center(
                  child: noDataWidget(message: 'No data available'),
                );
              }
              final cumulative = _buildCumulative(state.grnList);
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
                    grnList: state.filteredGRNList,
                    cumulative: cumulative,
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
    required List<GRNModel> grnList,
    required Map<String, double> cumulative,
  }) {
    final canEditDelete = _canEditDelete(grn, grnList);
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
                  spacing: 4,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(grn.companyName, style: AppTextStyle.ts14SB()),
                    vendorNameTile(companyName: grn.vendorName),
                  ],
                ),
              ),
              CustomIconButton.edit(
                isDisabled: !canEditDelete,
                onPressed: () => _editGrn(grn, index),
              ),
              CustomIconButton.delete(
                isDisabled: !canEditDelete,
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
                      GrnMaterialCard(
                        material: m,
                        cumulativeReceived:
                            cumulative['${grn.materialRequisitionGrnId}|${_lineKey(m)}'],
                      ),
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
        buildRowTitleValue(
          fixesWidth: 120,
          titleTextStyle: AppTextStyle.ts12M(color: AppColor.grey),
          title: "GRN Code",
          value: grn.systemGeneratedCode,
        ),
        buildRowTitleValue(
          fixesWidth: 120,
          titleTextStyle: AppTextStyle.ts12M(color: AppColor.grey),
          title: "PO Code",
          value: grn.poSystemGeneratedCode,
        ),
        Divider(height: 10.h, color: AppColor.dividerColor),
        buildRowTitleValue(
          fixesWidth: 120,
          titleTextStyle: AppTextStyle.ts12M(color: AppColor.grey),
          title: "Challan Number",
          value: grn.challanNumber,
        ),
        buildRowTitleValue(
          fixesWidth: 120,
          titleTextStyle: AppTextStyle.ts12M(color: AppColor.grey),
          title: "Vehicle Number",
          value: grn.vehicleNumber,
        ),

        Divider(height: 10.h, color: AppColor.dividerColor),
        buildRowTitleValue(
          fixesWidth: 120,
          titleTextStyle: AppTextStyle.ts12M(color: AppColor.grey),
          title: "Remark",
          value: grn.remarks,
          customValueWidget:
              grn.remarks.isEmpty
                  ? null
                  : GestureDetector(
                    onTap: () {
                      DialogHelper.showNoteDialog(
                        context,
                        note: grn.remarks,
                        title: "Remark",
                      );
                    },
                    child: Padding(
                      padding: EdgeInsets.only(left: 5.sp),
                      child: Icon(
                        Icons.info_outline,
                        size: 18,
                        color: AppColor.primary,
                      ),
                    ),
                  ),
        ),
        Divider(height: 10.h, color: AppColor.dividerColor),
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
        Divider(height: 20.h, color: AppColor.dividerColor),
        buildColumnTitleValue(
          titleTextStyle: AppTextStyle.ts12M(color: AppColor.grey),
          title: "Last Modified By / Date",
          value:
              "${grn.modifiedBy.isEmpty ? grn.createdBy : grn.modifiedBy} - ${grn.modifiedDate != null ? formatDate(grn.modifiedDate!) : formatDate(grn.createdDate)}",
          removeExpanded: true,
        ),
      ],
    ),
  );
}
