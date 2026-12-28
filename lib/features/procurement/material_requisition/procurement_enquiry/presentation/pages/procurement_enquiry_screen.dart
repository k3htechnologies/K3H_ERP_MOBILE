import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:k3h_erp_app/core/route_authorization.dart';
import 'package:k3h_erp_app/features/payroll/leave/presentation/pages/leave_screen.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/data/model/material_requisition.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/presentation/cubit/material_requisition_cubit.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/procurement_enquiry/presentation/cubit/procurement_enquiry_cubit.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/procurement_enquiry/presentation/cubit/procurement_enquiry_state.dart';
import 'package:k3h_erp_app/features/vendor_management/data/model/vendor.model.dart';
import 'package:k3h_erp_app/routes/app_routes.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/widgets/app_bar/search_widget.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_button.dart';
import 'package:k3h_erp_app/widgets/checkbox/custom_checkbox.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';
import 'package:k3h_erp_app/widgets/expansion_tile/custom_expansion_tile.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';
part 'widgets/procurement_enquiry_components.dart';

class ProcurementEnquiryScreen extends StatefulWidget {
  const ProcurementEnquiryScreen({super.key});
  @override
  State<ProcurementEnquiryScreen> createState() =>
      _ProcurementEnquiryScreenState();
}

class _ProcurementEnquiryScreenState extends State<ProcurementEnquiryScreen> {
  late ProcurementEnquiryCubit _enquiryCubit;
  late AuthorizationModel _routeAuthorizationModel;
  late TextEditingController _searchC;
  final ValueNotifier<Set<String>> _selectedMaterials = ValueNotifier({});
  final ValueNotifier<Set<String>> _selectedVendors = ValueNotifier({});
  @override
  void initState() {
    super.initState();
    _searchC = TextEditingController();
    _routeAuthorizationModel =
        Authorization.routeAuthorizationMap[AppRoutes.getEnquiry] ??
        AuthorizationModel();
    _enquiryCubit = context.read<ProcurementEnquiryCubit>();
    _enquiryCubit.reset();
  }

  @override
  void dispose() {
    _searchC.dispose();
    _selectedMaterials.dispose();
    _selectedVendors.dispose();
    super.dispose();
  }

  String _idOf(MaterialRequisitionDetailModel m) =>
      m.materialRequisitionDetailId.toString();
  bool get _isEditDisabled {
    final overview =
        context
            .read<MaterialRequisitionCubit>()
            .state
            .materialRequisitionOverview;
    final status =
        overview?.materialRequisitionStatus.trim().toUpperCase() ?? '';
    return !_routeAuthorizationModel.isAction ||
        status == 'CLOSED' ||
        status == 'COMPLETED';
  }

  void _select(
    ValueNotifier<Set<String>> notifier,
    Iterable<String> ids,
    bool add,
  ) {
    final next = {...notifier.value};
    add ? next.addAll(ids) : next.removeAll(ids);
    notifier.value = next;
  }

  void _onMaterialsToggled(Iterable<String> ids, bool add) {
    _select(_selectedMaterials, ids, add);
    _selectedVendors.value = {};
    _enquiryCubit.reset();
  }

  void _openVendorSheet(MaterialRequisitionModel o) {
    if (_selectedMaterials.value.isEmpty) return;
    _selectedVendors.value = {};
    _searchC.clear();
    _enquiryCubit.getVendor(
      context: context,
      materialRequisitionId: o.materialRequisitionId,
      uniquekey: o.uniquekey,
      projectId: o.projectId,
      materialRequisitionDetailIds: _selectedMaterials.value,
    );
    final materialCount = _selectedMaterials.value.length;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColor.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder:
          (sheetContext) => _buildVendorSheet(sheetContext, materialCount, o),
    );
  }

  void _searchVendors(MaterialRequisitionModel overview, String value) {
    _enquiryCubit.searchVendor(
      context: context,
      materialRequisitionId: overview.materialRequisitionId,
      uniquekey: overview.uniquekey,
      projectId: overview.projectId,
      materialRequisitionDetailIds: _selectedMaterials.value,
      value: value,
    );
  }

  void _sendEnquiry({
    required MaterialRequisitionModel overview,
    required bool canSend,
  }) async {
    if (!canSend) {
      showErrorMessage(
        context,
        "Error",
        "Please select at least one vendor to send enquiry.",
      );
    }
    if (!canSend) return;
    await _enquiryCubit.addUpdateVendor(
      context: context,
      materialRequisitionId: overview.materialRequisitionId,
      uniquekey: overview.uniquekey,
      projectId: overview.projectId,
      materialRequisitionDetailIds: _selectedMaterials.value,
      selectedVendorIds: _selectedVendors.value,
    );
    if (!mounted) return;
    goRouter.pop();
    _selectedMaterials.value = {};
    _selectedVendors.value = {};
    _enquiryCubit.reset();
  }

  @override
  Widget build(BuildContext context) {
    final overview = context
        .select<MaterialRequisitionCubit, MaterialRequisitionModel?>(
          (c) => c.state.materialRequisitionOverview,
        );
    final hasPendingMaterials =
        overview?.materialRequisitionDetailData
            .where((m) => m.approvalStatus == 'Pending')
            .isEmpty;
    return (hasPendingMaterials ?? false)
        ? _centeredNoData(
          iconSize: 160.w,
          message: "No Pending Materials are available for Vendor Enquiry",
        )
        : BlocConsumer<MaterialRequisitionCubit, MaterialRequisitionState>(
          listener: (context, state) {
            final validIds =
                (state
                            .materialRequisitionOverview
                            ?.materialRequisitionDetailData ??
                        const <MaterialRequisitionDetailModel>[])
                    .map((e) => e.materialRequisitionDetailId.toString())
                    .toSet();
            final cleaned =
                _selectedMaterials.value.where(validIds.contains).toSet();
            if (cleaned.length != _selectedMaterials.value.length) {
              _selectedMaterials.value = cleaned;
              _selectedVendors.value = {};
              _enquiryCubit.reset();
            }
          },
          builder: (context, state) {
            final materials =
                state
                    .materialRequisitionOverview
                    ?.materialRequisitionDetailData ??
                const <MaterialRequisitionDetailModel>[];
            return ValueListenableBuilder<Set<String>>(
              valueListenable: _selectedMaterials,
              builder: (context, selectedMaterials, _) {
                final visibleMaterials =
                    materials.where((m) => m.vendorId == 0).toList();

                final selectedCount =
                    visibleMaterials
                        .where((m) => selectedMaterials.contains(_idOf(m)))
                        .length;

                final allMaterialsSelected =
                    visibleMaterials.isNotEmpty &&
                    selectedCount == visibleMaterials.length;

                final sortedMaterials = [
                  ...visibleMaterials.where(
                    (m) => selectedMaterials.contains(_idOf(m)),
                  ),
                  ...visibleMaterials.where(
                    (m) => !selectedMaterials.contains(_idOf(m)),
                  ),
                ];

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _sectionHeader(
                      title: 'Select Material',
                      value: allMaterialsSelected,
                      selectedCount: selectedCount,
                      onChanged:
                          (v) => _onMaterialsToggled(
                            visibleMaterials.map(_idOf),
                            v == true,
                          ),
                      trailing:
                          (selectedCount == 0 || overview == null)
                              ? null
                              : CustomButton(
                                onPressed: () => _openVendorSheet(overview),
                                text: 'View Vendor',
                                backgroundColor: AppColor.white,
                                textColor: AppColor.primary,
                                borderColor: AppColor.primary,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                              ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child:
                          sortedMaterials.isEmpty
                              ? _centeredNoData(message: 'No materials found')
                              : ListView.separated(
                                itemCount: sortedMaterials.length,
                                separatorBuilder:
                                    (_, __) => verticalSpacing(height: 12),
                                itemBuilder: (context, index) {
                                  final m = sortedMaterials[index];
                                  return _materialCard(
                                    m,
                                    selectedMaterials.contains(_idOf(m)),
                                  );
                                },
                              ),
                    ),
                    const SizedBox(height: 12),
                  ],
                );
              },
            );
          },
        );
  }
}
