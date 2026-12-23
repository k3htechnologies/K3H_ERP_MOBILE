import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k3h_erp_app/core/encryption_manager.dart';
import 'package:k3h_erp_app/core/route_authorization.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/data/model/material_requisition.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/presentation/cubit/material_requisition_cubit.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/purchase_order/presentation/cubit/purchase_order_cubit.dart';
import 'package:k3h_erp_app/routes/app_routes.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/dialog_helper.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_button.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_icon_button.dart';
import 'package:k3h_erp_app/widgets/checkbox/custom_checkbox.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';

class PurchaseOrderScreen extends StatefulWidget {
  final MaterialRequisitionModel overview;
  final VoidCallback loadOverview;
  const PurchaseOrderScreen({
    super.key,
    required this.overview,
    required this.loadOverview,
  });
  @override
  State<PurchaseOrderScreen> createState() => _PurchaseOrderScreenState();
}

class _PurchaseOrderScreenState extends State<PurchaseOrderScreen> {
  late PurchaseOrderCubit _purchaseOrderCubit;
  late AuthorizationModel _routeAuthorizationModel;
  final _selected = ValueNotifier<Set<String>>({});
  @override
  void initState() {
    super.initState();
    _purchaseOrderCubit = context.read<PurchaseOrderCubit>();
    _routeAuthorizationModel =
        Authorization.routeAuthorizationMap[AppRoutes
            .generatePurchaseOrderTab] ??
        AuthorizationModel();
  }

  @override
  void dispose() {
    _selected.dispose();
    super.dispose();
  }

  void _toggle(Iterable<String> ids, bool add) {
    final next = {..._selected.value};
    add ? next.addAll(ids) : next.removeAll(ids);
    _selected.value = next;
  }

  void _generatePo(Set<String> selected) => _openPoScreen(selected, 'Generate');
  void _uploadPo(Set<String> selected) => _openPoScreen(selected, 'Upload');
  Future<void> _openPoScreen(Set<String> selected, String type) async {
    String encrypt(String value) =>
        Uri.encodeQueryComponent(EncryptionManager.encryptData(value));
    final result = await goRouter.pushNamed(
      AppRoutes.addPurchaseOrder,
      queryParameters: {
        "materialRequisitionId": encrypt(
          widget.overview.materialRequisitionId.toString(),
        ),
        "projectId": encrypt(widget.overview.projectId.toString()),
        "uniquekey": encrypt(widget.overview.uniquekey),
        "materialRequisitionDetailId": encrypt(selected.join(',')),
        "type": encrypt(type),
      },
    );
    if (result == true && mounted) {
      widget.loadOverview();
    }
  }

  Future<void> _showPopupToDeletePurchaseOrder({
    required BuildContext context,
    required int materialRequisitionPOId,
    required List<String> detailIds,
  }) async {
    var result = await DialogHelper.deleteDialog(
      context,
      'You are about to delete a Purchase Order?',
      'Deleting this Purchase Order will permanently remove all associated data.',
    );
    if (result && context.mounted) {
      final deleteResult = await _purchaseOrderCubit.deletePurchaseOrder(
        context: context,
        materialRequisitionPOId: materialRequisitionPOId,
        materialRequisitionId: widget.overview.materialRequisitionId,
        projectId: widget.overview.projectId,
        uniqueKey: widget.overview.uniquekey,
      );
      if (deleteResult == true && mounted) {
        _toggle(detailIds, false);
        widget.loadOverview();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MaterialRequisitionCubit, MaterialRequisitionState>(
      builder: (context, state) {
        final overview = state.materialRequisitionOverview ?? widget.overview;
        final isStatusLocked = const [
          'COMPLETED',
          'CLOSED',
        ].contains(overview.materialRequisitionStatus.trim().toUpperCase());
        final items =
            overview.materialRequisitionDetailData
                .where(
                  (e) => e.approvalStatus.trim().toUpperCase() == 'APPROVED',
                )
                .toList();
        if (items.isEmpty) {
          return Center(
            child: noDataWidget(
              message: "No Material Requisition Details Found",
            ),
          );
        }
        final ids =
            items
                .where((e) => e.purchaseOrderURL.trim().isEmpty)
                .map((e) => e.materialRequisitionDetailId.toString())
                .toSet();
        final chip = BoxDecoration(
          color: AppColor.grey20.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(4),
        );
        const chipPadding = EdgeInsets.symmetric(horizontal: 8, vertical: 3);
        // GROUP PO BY PO CODE
        final groups = <String, List<int>>{};
        for (var i = 0; i < items.length; i++) {
          final item = items[i];
          final key =
              item.purchaseOrderURL.trim().isNotEmpty
                  ? 'po_${item.poSystemGeneratedCode}'
                  : 'item_${item.materialRequisitionDetailId}';
          groups.putIfAbsent(key, () => []).add(i);
        }
        final groupList = groups.values.toList();
        return ValueListenableBuilder<Set<String>>(
          valueListenable: _selected,
          builder: (context, value, _) {
            // IGNORE SELECTIONS THAT ARE NO LONGER SELECTABLE
            final selected = value.intersection(ids);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomCheckBox(
                        isDisabled:
                            ids.isEmpty || !_routeAuthorizationModel.isAction,
                        isSelected: selected.length == ids.length,
                        onChanged: (v) => _toggle(ids, v),
                        title: 'Select All Materials',
                      ),
                      if (selected.isNotEmpty)
                        Container(
                          padding: chipPadding,
                          decoration: BoxDecoration(
                            color: AppColor.grey20.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            "${selected.length} Items",
                            style: AppTextStyle.ts12M(),
                          ),
                        ),
                    ],
                  ),
                  verticalSpacing(),
                  Expanded(
                    child: ListView.separated(
                      itemCount: groupList.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, g) {
                        final group = [for (final i in groupList[g]) items[i]];
                        final po = group.first;
                        final hasPo = po.purchaseOrderURL.trim().isNotEmpty;
                        final isGroupSelected = group.any(
                          (e) => selected.contains(
                            e.materialRequisitionDetailId.toString(),
                          ),
                        );
                        final hasAnyGrn = group.any(
                          (e) =>
                              (num.tryParse(
                                    e.materialReceivedQuantityTillDate
                                        .toString(),
                                  ) ??
                                  0) >
                              0,
                        );
                        final canDeletePo =
                            _routeAuthorizationModel.isAction &&
                            hasPo &&
                            !hasAnyGrn &&
                            !isStatusLocked;
                        final greyTitle = AppTextStyle.ts12M(
                          color: AppColor.grey,
                        );
                        final darkValue = AppTextStyle.ts12M(
                          color: AppColor.black.withValues(alpha: 0.8),
                        );
                        final chipText = AppTextStyle.ts12SB(
                          color: AppColor.black.withValues(alpha: 0.9),
                        );
                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color:
                                hasPo
                                    ? const Color(0xFFF9FAFB)
                                    : AppColor.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color:
                                  isGroupSelected
                                      ? AppColor.primary
                                      : AppColor.dividerColor,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final (index, item) in group.indexed) ...[
                                if (index > 0)
                                  const Divider(
                                    height: 28,
                                    thickness: 1.5,
                                    color: AppColor.dividerColor,
                                  ),
                                Row(
                                  spacing: 10,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CustomCheckBox(
                                      isSelected:
                                          hasPo ||
                                          selected.contains(
                                            item.materialRequisitionDetailId
                                                .toString(),
                                          ),
                                      isDisabled:
                                          hasPo ||
                                          !_routeAuthorizationModel.isAction,
                                      onChanged:
                                          (v) => _toggle([
                                            item.materialRequisitionDetailId
                                                .toString(),
                                          ], v),
                                    ),
                                    Expanded(
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColor.lightBlue
                                                .withValues(alpha: 0.5),
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                          child: Text(
                                            item.materialRequisitionType ==
                                                    'Direct'
                                                ? item.level4Name
                                                : item.materialName,
                                            style: AppTextStyle.ts12SB(
                                              color: AppColor.primary,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: chipPadding,
                                      decoration: chip,
                                      child: Text(
                                        "${item.materialQuantity.addCommas()} ${item.materialRequisitionType == 'Direct' ? item.level4SubMaterialUomCode : item.uomCode}",
                                        style: chipText,
                                      ),
                                    ),
                                  ],
                                ),
                                if (item.materialRequisitionType != 'Direct' &&
                                    item.subMaterialName.isNotEmpty)
                                  Text(
                                    item.subMaterialName,
                                    style: AppTextStyle.ts12SB(
                                      color: AppColor.grey,
                                    ),
                                  ),
                                const Divider(
                                  height: 18,
                                  color: AppColor.dividerColor,
                                ),
                                Row(
                                  children: [
                                    buildColumnTitleValue(
                                      title: 'Amount',
                                      value: item.amount.toIndianCurrency(),
                                      valueTextStyle: AppTextStyle.ts12SB(),
                                      titleTextStyle: greyTitle,
                                    ),
                                    buildColumnTitleValue(
                                      title: 'Service Charges',
                                      value:
                                          item.totalVendorServicesExtraCharges
                                              .toIndianCurrency(),
                                      valueTextStyle: AppTextStyle.ts12SB(),
                                      titleTextStyle: greyTitle,
                                    ),
                                  ],
                                ),
                                const Divider(
                                  height: 18,
                                  color: AppColor.dividerColor,
                                ),
                                buildColumnTitleValue(
                                  removeExpanded: true,
                                  title: 'Received (GRN)',
                                  value: '',
                                  titleTextStyle: greyTitle,
                                  customValueWidget: Container(
                                    padding: chipPadding,
                                    decoration: chip,
                                    child: Text(
                                      "${item.materialReceivedQuantityTillDate.addCommas()} ${item.materialRequisitionType == 'Direct' ? item.level4SubMaterialUomCode : item.uomCode}",
                                      style: chipText,
                                    ),
                                  ),
                                ),
                              ],
                              verticalSpacing(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColor.lightBlue.withValues(
                                    alpha: 0.5,
                                  ),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    buildColumnTitleValue(
                                      title: po.vendorCompanyName,
                                      value: po.vendorName,
                                      titleTextStyle: AppTextStyle.ts12SB(),
                                      valueTextStyle: greyTitle,
                                      customValueWidget: vendorNameTile(
                                        companyName: po.vendorName,
                                      ),
                                      removeExpanded: true,
                                    ),
                                    const Divider(
                                      height: 18,
                                      color: AppColor.dividerColor,
                                    ),
                                    Row(
                                      spacing: 10,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        buildColumnTitleValue(
                                          title: 'PO Created By',
                                          value: po.purchaseOrderCreatedBy,
                                          titleTextStyle: greyTitle,
                                          valueTextStyle: darkValue,
                                        ),
                                        buildColumnTitleValue(
                                          title: 'PO Created Date',
                                          value: formatDate(
                                            po.purchaseOrderCreatedDate,
                                          ),
                                          titleTextStyle: greyTitle,
                                          valueTextStyle: darkValue,
                                        ),
                                      ],
                                    ),
                                    const Divider(
                                      height: 18,
                                      color: AppColor.dividerColor,
                                    ),
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        buildColumnTitleValue(
                                          title: 'PO Code',
                                          value: po.poSystemGeneratedCode,
                                          titleTextStyle: greyTitle,
                                          customValueWidget: Container(
                                            padding: chipPadding,
                                            decoration: chip,
                                            child: Text(
                                              po.poSystemGeneratedCode.isEmpty
                                                  ? "-"
                                                  : po.poSystemGeneratedCode,
                                              style: chipText,
                                            ),
                                          ),
                                        ),
                                        Row(
                                          spacing: 10,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            buildColumnTitleValue(
                                              title: "PO Document",
                                              titleTextStyle: greyTitle,
                                              removeExpanded: true,
                                              value: po.purchaseOrderURL,
                                              customValueWidget:
                                                  CustomButton.documentOutline(
                                                    onPressed: () {
                                                      if (hasPo) {
                                                        showFilePreviewDialog(
                                                          title:
                                                              "Purchase Order Document",
                                                          context,
                                                          po.purchaseOrderURL
                                                              .split(","),
                                                        );
                                                      }
                                                    },
                                                    isDisable: !hasPo,
                                                  ),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                bottom: 8.0,
                                              ),
                                              child: CustomIconButton.delete(
                                                isDisabled: !canDeletePo,
                                                onPressed:
                                                    () => _showPopupToDeletePurchaseOrder(
                                                      context: context,
                                                      materialRequisitionPOId:
                                                          po.materialRequisitionPurchaseOrderId,
                                                      detailIds:
                                                          group
                                                              .map(
                                                                (e) =>
                                                                    e.materialRequisitionDetailId
                                                                        .toString(),
                                                              )
                                                              .toList(),
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const Divider(
                                      height: 18,
                                      color: AppColor.dividerColor,
                                    ),
                                    buildColumnTitleValue(
                                      removeExpanded: true,
                                      title: "Supporting Document",
                                      titleTextStyle: greyTitle,
                                      value: "",
                                      customValueWidget: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          CustomButton.documentOutline(
                                            onPressed: () {
                                              if (po
                                                  .supportingDocumentURL
                                                  .isNotEmpty) {
                                                showFilePreviewDialog(
                                                  title: "Supporting Document",
                                                  context,
                                                  po.supportingDocumentURL
                                                      .split(","),
                                                );
                                              }
                                            },
                                            isDisable:
                                                po
                                                    .supportingDocumentURL
                                                    .isEmpty,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.lightBlue.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColor.lightBlue),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.info, size: 18, color: Color(0xFF2563EB)),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Note: ',
                                    style: AppTextStyle.ts12B(),
                                  ),
                                  TextSpan(
                                    text:
                                        '\n1. Selected materials from the same vendor can be combined into a single Purchase Order or generated as seperate Purchase Orders.'
                                        '\n2. Service charges may vary from one Purchase Order to another and from vendor to vendor.'
                                        '\n3. Material Amount, Service Charges Amount and PO Amount is including GST.',
                                  ),
                                ],
                              ),
                              style: AppTextStyle.ts10R(
                                color: AppColor.darkBlue,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Row(
                    spacing: 10,
                    children: [
                      Expanded(
                        child: CustomButton(
                          isDisable:
                              !_routeAuthorizationModel.isAction ||
                              selected.isEmpty,
                          onPressed: () => _generatePo(selected),
                          backgroundColor: AppColor.red,
                          text: 'Generate PO',
                        ),
                      ),
                      Expanded(
                        child: CustomButton(
                          isDisable:
                              !_routeAuthorizationModel.isAction ||
                              selected.isEmpty,
                          onPressed: () => _uploadPo(selected),
                          text: 'Upload PO',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
