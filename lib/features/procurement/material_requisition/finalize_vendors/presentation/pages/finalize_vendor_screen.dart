// ignore_for_file: use_build_context_synchronously
import 'dart:convert';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:k3h_erp_app/core/cubit/utils_cubit.dart';
import 'package:k3h_erp_app/core/encryption_manager.dart';
import 'package:k3h_erp_app/core/route_authorization.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/finalize_vendors/data/model/material_wise_quotation.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/finalize_vendors/presentation/cubit/finalize_vendor_cubit.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/data/model/material_requisition.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/presentation/cubit/material_requisition_cubit.dart';
import 'package:k3h_erp_app/routes/app_routes.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/dialog_helper.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/widgets/approve_reject_widget.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_button.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_icon_button.dart';
import 'package:k3h_erp_app/widgets/checkbox/custom_checkbox.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class FinalizeVendorScreen extends StatefulWidget {
  final MaterialRequisitionModel overview;
  final VoidCallback loadOverview;
  const FinalizeVendorScreen({
    super.key,
    required this.overview,
    required this.loadOverview,
  });
  @override
  State<FinalizeVendorScreen> createState() => _FinalizeVendorScreenState();
}

class _FinalizeVendorScreenState extends State<FinalizeVendorScreen> {
  static const String _approvalModule = 'FINALIZE VENDOR APPROVAL';
  late FinalizeVendorCubit _finalizeVendorCubit;
  late UtilsCubit _utilsCubit;
  late AuthorizationModel _routeAuthorizationModel;
  final ValueNotifier<Map<int, int>> _selectedVendors = ValueNotifier({});
  final ValueNotifier<bool> _isCompareMode = ValueNotifier(false);
  final ValueNotifier<Set<int>> _compareSelected = ValueNotifier({});
  final Map<int, ScrollController> _vendorScrollControllers = {};
  int get _projectId => widget.overview.projectId;
  int get _requisitionId => widget.overview.materialRequisitionId;
  String get _uniquekey => widget.overview.uniquekey;
  List<MaterialWiseQuotationModel> get _materials =>
      _finalizeVendorCubit.state.materialWiseQuotationList;
  bool get _isAllSelected =>
      _compareSelected.value.isNotEmpty &&
      _compareSelected.value.length == _materials.length;
  @override
  void initState() {
    super.initState();
    _finalizeVendorCubit = context.read<FinalizeVendorCubit>();
    _utilsCubit = context.read<UtilsCubit>();
    _routeAuthorizationModel =
        Authorization.routeAuthorizationMap[AppRoutes.finalizedVendor] ??
        AuthorizationModel();
    _loadData();
  }

  @override
  void dispose() {
    for (final controller in _vendorScrollControllers.values) {
      controller.dispose();
    }
    _selectedVendors.dispose();
    _isCompareMode.dispose();
    _compareSelected.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    await _finalizeVendorCubit.getMaterialWiseQuotation(
      context: context,
      materialRequisitionId: _requisitionId,
      projectId: _projectId,
      uniquekey: _uniquekey,
    );
    if (!mounted) return;
    _preselectFinalizedVendors();
  }

  void _preselectFinalizedVendors() {
    _selectedVendors.value = {
      for (final item in _materials)
        for (final vendor in item.materialWiseVendorQuotationData)
          if (vendor.isFinalized)
            item.materialRequisitionDetailId: vendor.vendorId,
    };
  }

  bool get _isEditDisabled {
    final overview = widget.overview;
    final status = overview.materialRequisitionStatus.trim().toUpperCase();
    final approval = overview.approvalStatus.trim().toUpperCase();
    return status == 'CLOSED' ||
        status == 'COMPLETED' ||
        approval != 'APPROVED' ||
        !_routeAuthorizationModel.isAction;
  }

  /// VENDOR CAN CHANGE ONLY IF NOTHING IS FINALIZED OR IT IS STILL PENDING
  bool _canChangeVendor(MaterialWiseQuotationModel item) => item
      .materialWiseVendorQuotationData
      .where((v) => v.isFinalized)
      .every((v) => v.approvalStatus.trim().toUpperCase() == 'PENDING');
  bool _isMaterialApproved(MaterialWiseQuotationModel item) =>
      item.materialWiseVendorQuotationData.any(
        (v) =>
            v.isFinalized &&
            const [
              'APPROVED',
              'PARTIAL APPROVED',
            ].contains(v.approvalStatus.trim().toUpperCase()),
      );
  bool _hasQuotedSelection(
    List<MaterialWiseQuotationModel> list,
    Map<int, int> selected,
  ) => list.any(
    (m) => m.materialWiseVendorQuotationData.any(
      (v) =>
          v.vendorId == selected[m.materialRequisitionDetailId] && v.amount > 0,
    ),
  );
  void _toggleVendor(int detailId, int vendorId) {
    final updated = Map<int, int>.of(_selectedVendors.value);
    if (updated[detailId] == vendorId) {
      updated.remove(detailId);
    } else {
      updated[detailId] = vendorId;
    }
    _selectedVendors.value = updated;
  }

  void _toggleMaterial(int detailId) {
    final updated = Set<int>.of(_compareSelected.value);
    if (!updated.remove(detailId)) updated.add(detailId);
    _compareSelected.value = updated;
  }

  void _toggleSelectAll() {
    _compareSelected.value =
        _isAllSelected
            ? {}
            : _materials.map((e) => e.materialRequisitionDetailId).toSet();
  }

  void _exitCompareMode() {
    _compareSelected.value = {};
    _isCompareMode.value = false;
  }

  Future<void> _generateCompare() async {
    await _finalizeVendorCubit.exportExcel(
      context: context,
      materialRequisitionId: _requisitionId,
      projectId: _projectId,
      uniquekey: _uniquekey,
      materialRequisitionDetailId: _compareSelected.value.join(','),
    );
  }

  Future<void> _onFinalize() async {
    final success = await _finalizeVendorCubit.addFinalizedVendor(
      context: context,
      materialRequisitionId: _requisitionId,
      uniquekey: _uniquekey,
      projectId: _projectId,
      selectedVendors: _selectedVendors.value,
    );
    if (!mounted) return;
    if (success) {
      widget.loadOverview();
    }
  }

  Future<void> _submitApproval({
    required MaterialWiseQuotationModel item,
    required MaterialWiseVendorQuotationModel vendor,
    required bool isApproved,
    required String remark,
  }) async {
    final success = await _utilsCubit.updateModulesWorkflowApproval(
      context: context,
      moduleName: _approvalModule,
      projectId: _projectId,
      id: _requisitionId,
      subId: item.materialRequisitionDetailId,
      subSubId: vendor.vendorId,
      isApproved: isApproved,
      remark: remark.trim(),
    );
    if (!mounted || !success) return;
    await _loadData();
    widget.loadOverview();
  }

  Future<void> _openApprovalHistory(
    MaterialWiseQuotationModel item,
    MaterialWiseVendorQuotationModel vendor,
  ) async {
    final history = await _utilsCubit.getApprovalLogHistory(
      context: context,
      projectId: _projectId,
      id: _requisitionId,
      subId: item.materialRequisitionDetailId,
      subSubId: vendor.vendorId,
      moduleName: _approvalModule,
    );
    if (!mounted) return;
    String encode(String value) =>
        Uri.encodeComponent(EncryptionManager.encryptData(value));
    goRouter.pushNamed(
      AppRoutes.approvalLogHistory,
      queryParameters: {
        'subTitle': encode(_vendorSubTitle(vendor)),
        'title': encode('Finalize Vendor Log History'),
        'approvalList': encode(
          jsonEncode(history.map((e) => e.toJson()).toList()),
        ),
      },
    );
  }

  Future<void> _onRevoke({
    required MaterialWiseQuotationModel item,
    required MaterialWiseVendorQuotationModel vendor,
  }) async {
    final confirmed = await DialogHelper.showConfirmationDialog(
      context: context,
      title: 'Are you sure you want to revoke finalization?',
      message:
          'Revoking this Vendor Finalization will permanently remove all associated data.',
      confirmText: 'Revoke',
      icon: LucideIcons.undo2,
      iconSize: 24,
      crossAxisAlignmentForIcon: CrossAxisAlignment.start,
    );
    if (!confirmed || !mounted) return;

    final success = await _finalizeVendorCubit.revokeFinalizedVendor(
      context: context,
      materialRequisitionId: _requisitionId,
      materialRequisitionDetailId: item.materialRequisitionDetailId,
      projectId: _projectId,
      uniquekey: _uniquekey,
      vendorId: vendor.vendorId,
    );
    if (!mounted || !success) return;
    _preselectFinalizedVendors();
    widget.loadOverview();
  }

  @override
  Widget build(BuildContext context) {
    context.watch<MaterialRequisitionCubit>();
    return Column(
      children: [
        _buildHeader(),
        verticalSpacing(height: 10),
        _buildCompareBar(),
        verticalSpacing(height: 12),
        Expanded(child: _buildMaterialList()),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      spacing: 10,
      children: [
        Expanded(
          child: Text(
            'Material Wise Vendor Finalization',
            style: AppTextStyle.ts14M(color: AppColor.grey),
          ),
        ),
        BlocBuilder<FinalizeVendorCubit, FinalizeVendorState>(
          builder: (context, state) {
            return ValueListenableBuilder<bool>(
              valueListenable: _isCompareMode,
              builder: (context, isCompare, _) {
                final disable =
                    isCompare || state.materialWiseQuotationList.isEmpty;
                return CustomIconButton(
                  backgroundColor: AppColor.lightBlue,
                  onPressed:
                      disable ? () {} : () => _isCompareMode.value = true,
                  isDisable: disable,
                  icon: Icon(
                    Icons.balance_outlined,
                    size: 18,
                    color: disable ? AppColor.grey2 : AppColor.primary,
                  ),
                );
              },
            );
          },
        ),
        _buildFinalizeButton(),
      ],
    );
  }

  Widget _buildFinalizeButton() {
    return BlocBuilder<FinalizeVendorCubit, FinalizeVendorState>(
      builder:
          (context, state) => ValueListenableBuilder<Map<int, int>>(
            valueListenable: _selectedVendors,
            builder: (context, selected, _) {
              final list = state.materialWiseQuotationList;
              final canFinalize =
                  !(state.isLoading ?? false) &&
                  _hasQuotedSelection(list, selected) &&
                  !list.every(_isMaterialApproved) &&
                  !_isEditDisabled;
              return CustomButton(
                text: 'Finalize Vendor',
                onPressed: canFinalize ? _onFinalize : () {},
                textColor: AppColor.white,
                backgroundColor: AppColor.green,
                isDisable: !canFinalize,
              );
            },
          ),
    );
  }

  Widget _buildCompareBar() {
    return ListenableBuilder(
      listenable: Listenable.merge([_isCompareMode, _compareSelected]),
      builder: (context, _) {
        if (!_isCompareMode.value) return const SizedBox.shrink();
        final count = _compareSelected.value.length;
        return Row(
          spacing: 10,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CustomCheckBox(
              isSelected: _isAllSelected,
              title: 'Select All',
              onChanged: (_) => _toggleSelectAll(),
            ),
            Row(
              spacing: 10,
              children: [
                CustomButton.cancel(onPressed: _exitCompareMode),
                CustomButton(
                  text: 'Generate Compare${count == 0 ? '' : ' ($count)'}',
                  onPressed: count > 0 ? _generateCompare : () {},
                  isDisable: count == 0,
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildMaterialList() {
    return BlocBuilder<FinalizeVendorCubit, FinalizeVendorState>(
      builder: (context, state) {
        if ((state.isLoading ?? false) &&
            state.materialWiseQuotationList.isEmpty) {
          return loader();
        }
        if (state.materialWiseQuotationList.isEmpty) {
          return Center(
            child: noDataWidget(
              iconSize: 160.w,
              message: 'No Material Wise Quotation Found',
            ),
          );
        }
        return ListenableBuilder(
          listenable: Listenable.merge([
            _isCompareMode,
            _compareSelected,
            _selectedVendors,
          ]),
          builder:
              (context, _) => ListView.separated(
                padding: EdgeInsets.only(bottom: 15),
                itemCount: state.materialWiseQuotationList.length,
                separatorBuilder: (_, __) => verticalSpacing(height: 12),
                itemBuilder:
                    (_, index) => _buildMaterialCard(
                      state.materialWiseQuotationList[index],
                    ),
              ),
        );
      },
    );
  }

  Widget _buildMaterialCard(MaterialWiseQuotationModel item) {
    final detailId = item.materialRequisitionDetailId;
    final isDirect = item.materialRequisitionType.toUpperCase() == 'DIRECT';
    final vendors = [
      ...item.materialWiseVendorQuotationData.where((v) => v.isFinalized),
      ...item.materialWiseVendorQuotationData.where((v) => !v.isFinalized),
    ];
    final controller = _vendorScrollControllers.putIfAbsent(
      detailId,
      ScrollController.new,
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: commonCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 10,
            children: [
              if (_isCompareMode.value)
                CustomCheckBox(
                  isSelected: _compareSelected.value.contains(detailId),
                  onChanged: (_) => _toggleMaterial(detailId),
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
                      color: AppColor.lightBlue.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      isDirect ? item.level4Name : item.materialName,
                      style: AppTextStyle.ts12SB(color: AppColor.primary),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (!isDirect) ...[
            verticalSpacing(height: 10),
            Text(item.subMaterialName, style: AppTextStyle.ts14M()),
          ],
          verticalSpacing(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              buildColumnTitleValue(
                titleTextStyle: AppTextStyle.ts12M(color: AppColor.grey),
                valueTextStyle: AppTextStyle.ts12SB(),
                title: 'Required Qty',
                value:
                    '${item.materialQuantity.addCommas()} ${isDirect ? item.level4SubMaterialUomCode : item.uomCode}',
              ),
              buildColumnTitleValue(
                titleTextStyle: AppTextStyle.ts12M(color: AppColor.grey),
                valueTextStyle: AppTextStyle.ts12SB(),
                title: 'Required Date',
                value: formatDateTimeAsDDMMMYYYY(item.requiredDate),
              ),
            ],
          ),
          verticalSpacing(height: 5),
          _divider(),
          verticalSpacing(height: 5),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 330),
            child: Scrollbar(
              controller: controller,
              thumbVisibility: vendors.length > 2,
              child: ListView.separated(
                controller: controller,
                shrinkWrap: true,
                padding: const EdgeInsets.only(right: 10),
                physics: const ClampingScrollPhysics(),
                itemCount: vendors.length,
                separatorBuilder: (_, __) => verticalSpacing(height: 10),
                itemBuilder:
                    (_, index) => _buildVendorCard(item, vendors[index]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVendorCard(
    MaterialWiseQuotationModel item,
    MaterialWiseVendorQuotationModel vendor,
  ) {
    final detailId = item.materialRequisitionDetailId;
    final isQuoted = vendor.amount > 0;
    final isSelected = _selectedVendors.value[detailId] == vendor.vendorId;
    final canSelect = isQuoted && !_isEditDisabled && _canChangeVendor(item);
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: canSelect ? () => _toggleVendor(detailId, vendor.vendorId) : null,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColor.lightBlue.withValues(alpha: isSelected ? 0.4 : 0.3),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color:
                isSelected
                    ? AppColor.primary.withValues(alpha: 0.4)
                    : AppColor.lightBlue,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildVendorTitle(vendor, isSelected, canSelect),
            _divider(),
            if (isQuoted) ...[
              _buildQuoteDetails(vendor),
              if (vendor.isFinalized) ...[
                _divider(),
                _buildApproval(item, vendor),
              ],
            ] else
              DottedBorder(
                options: RoundedRectDottedBorderOptions(
                  color: AppColor.grey2,
                  strokeWidth: 1,
                  dashPattern: const [5, 4],
                  radius: const Radius.circular(14),
                ),
                child: Container(
                  width: double.infinity,
                  height: 120,
                  color: AppColor.lightGreyBackground,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 10,
                    children: [
                      const Icon(Icons.block, color: AppColor.grey, size: 24),
                      Text(
                        'Not Quoted',
                        style: AppTextStyle.ts14M(color: AppColor.grey),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildVendorTitle(
    MaterialWiseVendorQuotationModel vendor,
    bool isSelected,
    bool canSelect,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        if (vendor.amount > 0)
          Icon(
            isSelected
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
            size: 22,
            color: canSelect ? AppColor.primary : AppColor.grey2,
          ),
        Expanded(
          child: Column(
            spacing: 4,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(vendor.companyName, style: AppTextStyle.ts14M()),
              vendorNameTile(companyName: vendor.vendorName),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuoteDetails(MaterialWiseVendorQuotationModel vendor) {
    final titleStyle = AppTextStyle.ts12M(color: AppColor.grey);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildRowTitleValue(
          title: 'Total Quote',
          fixesWidth: 90,
          titleTextStyle: titleStyle,
          value: vendor.amount.toIndianCurrency(),
          customValueWidget: RichText(
            text: TextSpan(
              text: vendor.amount.toIndianCurrency(),
              style: AppTextStyle.ts14M(color: AppColor.primary),
              children: [TextSpan(text: ' Incl. GST', style: titleStyle)],
            ),
          ),
        ),
        _divider(),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            buildColumnTitleValue(
              titleTextStyle: titleStyle,
              title: 'Per Piece Installation',
              value: vendor.installation.toIndianCurrency(),
            ),
            buildColumnTitleValue(
              titleTextStyle: titleStyle,
              title: 'Per Piece Amount',
              value: vendor.perPieceAmount.toIndianCurrency(),
            ),
          ],
        ),
        _divider(),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            buildColumnTitleValue(
              titleTextStyle: titleStyle,
              title: 'Total GST Amount',
              value: vendor.gstAmount.toIndianCurrency(),
            ),
            buildColumnTitleValue(
              titleTextStyle: titleStyle,
              title: 'Per Piece Initial Amount',
              value: vendor.initialQuotationAmount.toIndianCurrency(),
            ),
          ],
        ),
        _divider(),
        buildColumnTitleValue(
          removeExpanded: true,
          titleTextStyle: titleStyle,
          title: 'Delivery Days',
          value: vendor.expectedDeliveryInDays.addCommas(),
        ),
      ],
    );
  }

  Widget _buildApproval(
    MaterialWiseQuotationModel item,
    MaterialWiseVendorQuotationModel vendor,
  ) {
    return Padding(
      padding: const EdgeInsets.only(top: 6.0),
      child: Row(
        spacing: 10,
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {},
              child: ApproveRejectWidget(
                actionTitle: vendor.approvalStatus,
                showApproval: vendor.isApproval,
                popupTitle: 'Finalize Vendor',
                subTitle: _vendorSubTitle(vendor),
                onApprove:
                    (value) => _submitApproval(
                      item: item,
                      vendor: vendor,
                      isApproved: true,
                      remark: value,
                    ),
                onReject:
                    (value) => _submitApproval(
                      item: item,
                      vendor: vendor,
                      isApproved: false,
                      remark: value,
                    ),
                onThirdTap:
                    vendor.approvalStatus.trim().isEmpty
                        ? null
                        : () => _openApprovalHistory(item, vendor),
              ),
            ),
          ),
          if (vendor.approvalStatus.trim().toUpperCase() == 'APPROVED' &&
              _routeAuthorizationModel.isAction)
            CustomIconButton(
              onPressed: () => _onRevoke(item: item, vendor: vendor),
              isDisable: _isEditDisabled || !_routeAuthorizationModel.isAction,
              backgroundColor: AppColor.mediumBlue,
              icon: const Icon(
                LucideIcons.undo2,
                size: 18,
                color: AppColor.white,
              ),
            ),
        ],
      ),
    );
  }

  String _vendorSubTitle(MaterialWiseVendorQuotationModel vendor) =>
      '${vendor.vendorName}${vendor.amount > 0 ? ' > ${vendor.amount.toIndianCurrency()}' : ''}';
  Widget _divider() => const Padding(
    padding: EdgeInsets.symmetric(vertical: 6),
    child: Divider(height: 1, color: AppColor.dividerColor),
  );
}
