import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/data/model/material_requisition.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/presentation/cubit/material_requisition_cubit.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/procurement_enquiry/presentation/cubit/procurement_enquiry_cubit.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/procurement_enquiry/presentation/cubit/procurement_enquiry_state.dart';
import 'package:k3h_erp_app/features/vendor_management/data/model/vendor.model.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/functions/common_date_function.dart';
import 'package:k3h_erp_app/utils/functions/common_extension_helpers.dart';
import 'package:k3h_erp_app/widgets/app_bar/search_widget.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_button.dart';
import 'package:k3h_erp_app/widgets/checkbox/custom_checkbox.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';
import 'package:k3h_erp_app/widgets/expansion_tile/custom_expansion_tile.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';

// ---------------------------------------------------------------------------
// Colors
// ---------------------------------------------------------------------------
class _C {
  static const Color white = AppColor.white;
  static const Color primary = AppColor.primary;
  static const Color primarySoft = AppColor.lightBlueBg2;
  static const Color primaryChipBg = AppColor.lightBlue;
  static const Color text = AppColor.black;
  static const Color textMuted = AppColor.textSecondary;
  static const Color border = AppColor.dividerColor;
  static const Color purpleBg = AppColor.lightPurpleBg2;
  static const Color purple = AppColor.purple700;
  static const Color tealBg = AppColor.lightGreen100;
  static const Color teal = AppColor.darkGreen50;
  static const Color greyChip = AppColor.lightGrey;
}

// ---------------------------------------------------------------------------
// Screen (used as the "Enquiry" tab inside MaterialRequisitionViewScreen)
// ---------------------------------------------------------------------------
class ProcurementEnquiryScreen extends StatefulWidget {
  final int materialRequisitionId;
  final String uniqueKey;
  final int projectId;

  const ProcurementEnquiryScreen({
    super.key,
    required this.materialRequisitionId,
    required this.uniqueKey,
    required this.projectId,
  });

  @override
  State<ProcurementEnquiryScreen> createState() =>
      _ProcurementEnquiryScreenState();
}

class _ProcurementEnquiryScreenState extends State<ProcurementEnquiryScreen>
    with AutomaticKeepAliveClientMixin {
  final _enquiryCubit = ProcurementEnquiryCubit();

  /// Selected ids (stored as String so it works whatever the model's id type
  /// is). Sets are replaced (never mutated) so listeners always fire.
  final ValueNotifier<Set<String>> _selectedMaterials = ValueNotifier({});
  final ValueNotifier<Set<String>> _selectedVendors = ValueNotifier({});

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _enquiryCubit.close();
    _selectedMaterials.dispose();
    _selectedVendors.dispose();
    super.dispose();
  }

  String _idOf(MaterialRequisitionDetailModel m) =>
      m.materialRequisitionDetailId.toString();

  void _select(
    ValueNotifier<Set<String>> notifier,
    Iterable<String> ids,
    bool add,
  ) {
    final next = {...notifier.value};
    add ? next.addAll(ids) : next.removeAll(ids);
    notifier.value = next;
  }

  // ---- Material selection -------------------------------------------------

  void _onMaterialsToggled(Iterable<String> ids, bool add) {
    _select(_selectedMaterials, ids, add);
    // Vendors depend on the selected materials, so old data is stale.
    _selectedVendors.value = {};
    _enquiryCubit.reset();
  }

  // ---- Vendor bottom sheet ------------------------------------------------

  void _openVendorSheet() {
    if (_selectedMaterials.value.isEmpty) return;

    // Fresh load every time the sheet opens.
    _selectedVendors.value = {};
    _enquiryCubit.getVendor(
      context: context,
      materialRequisitionId: widget.materialRequisitionId,
      uniqueKey: widget.uniqueKey,
      projectId: widget.projectId,
      materialRequisitionDetailIds: _selectedMaterials.value,
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: _C.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder:
          (_) => _VendorSheet(
            cubit: _enquiryCubit,
            selectedVendors: _selectedVendors,
            selectedMaterialCount: _selectedMaterials.value.length,
            onSearch: _searchVendors,
            onSend: _sendEnquiry,
            onToggle: (ids, add) => _select(_selectedVendors, ids, add),
          ),
    );
  }

  void _searchVendors(String value) {
    _enquiryCubit.searchVendor(
      context: context,
      materialRequisitionId: widget.materialRequisitionId,
      uniqueKey: widget.uniqueKey,
      projectId: widget.projectId,
      materialRequisitionDetailIds: _selectedMaterials.value,
      value: value,
    );
  }

  void _sendEnquiry() {
    // TODO: call your cubit here with:
    //  - _selectedMaterials.value (materialRequisitionDetailIds)
    //  - _selectedVendors.value   (vendor ids)

    final messenger = ScaffoldMessenger.of(context);
    final materialCount = _selectedMaterials.value.length;
    final vendorCount = _selectedVendors.value.length;

    Navigator.of(context).pop(); // close the bottom sheet

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'Enquiry sent for $materialCount material(s) to $vendorCount vendor(s)',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return BlocConsumer<MaterialRequisitionCubit, MaterialRequisitionState>(
      // Drop selections for materials that no longer exist in state.
      listener: (context, state) {
        final validIds =
            (state.materialRequisitionOverview?.materialRequisitionDetailData ??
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
            state.materialRequisitionOverview?.materialRequisitionDetailData ??
            const <MaterialRequisitionDetailModel>[];

        return ValueListenableBuilder<Set<String>>(
          valueListenable: _selectedMaterials,
          builder: (context, selectedMaterials, _) {
            final allMaterialsSelected =
                materials.isNotEmpty &&
                materials.every((m) => selectedMaterials.contains(_idOf(m)));

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SectionHeader(
                  title: 'Select Material',
                  value: allMaterialsSelected,
                  selectedCount: selectedMaterials.length,
                  onChanged:
                      (v) =>
                          _onMaterialsToggled(materials.map(_idOf), v == true),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child:
                      materials.isEmpty
                          ? const _EmptyHint('No materials found')
                          : ListView.separated(
                            padding: const EdgeInsets.only(right: 8),
                            itemCount: materials.length,
                            separatorBuilder:
                                (_, __) => const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final m = materials[index];
                              final isSelected = selectedMaterials.contains(
                                _idOf(m),
                              );
                              return _MaterialCard(
                                item: m,
                                selected: isSelected,
                                onChanged:
                                    (v) => _onMaterialsToggled([
                                      _idOf(m),
                                    ], v == true),
                                onViewVendor: _openVendorSheet,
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

// ---------------------------------------------------------------------------
// Vendor bottom sheet
// ---------------------------------------------------------------------------
class _VendorSheet extends StatefulWidget {
  final ProcurementEnquiryCubit cubit;
  final ValueNotifier<Set<String>> selectedVendors;
  final int selectedMaterialCount;
  final ValueChanged<String> onSearch;
  final VoidCallback onSend;
  final void Function(Iterable<String> ids, bool add) onToggle;

  const _VendorSheet({
    required this.cubit,
    required this.selectedVendors,
    required this.selectedMaterialCount,
    required this.onSearch,
    required this.onSend,
    required this.onToggle,
  });

  @override
  State<_VendorSheet> createState() => _VendorSheetState();
}

class _VendorSheetState extends State<_VendorSheet> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Widget _centeredNoData(String message) => LayoutBuilder(
    builder:
        (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(child: noDataWidget(iconSize: 120, message: message)),
          ),
        ),
  );

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * 0.85;

    return Padding(
      // Lift the sheet above the keyboard while searching.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: height,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drag handle
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 10, bottom: 6),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: _C.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Title + close
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Vendors for ${widget.selectedMaterialCount} material(s)',
                      style: AppTextStyle.ts14SB(color: _C.text),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: _C.textMuted),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            // Body
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: BlocBuilder<
                  ProcurementEnquiryCubit,
                  ProcurementEnquiryState
                >(
                  bloc: widget.cubit,
                  builder: (context, enquiryState) {
                    final vendors = enquiryState.vendorList;
                    final isLoading = enquiryState.isLoading ?? false;

                    return ValueListenableBuilder<Set<String>>(
                      valueListenable: widget.selectedVendors,
                      builder: (context, selected, _) {
                        final allSelected =
                            vendors.isNotEmpty &&
                            vendors.every(
                              (v) => selected.contains(v.vendorId.toString()),
                            );

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 8),
                            _SectionHeader(
                              title: 'Select Vendor',
                              value: allSelected,
                              selectedCount: selected.length,
                              onChanged:
                                  (v) => widget.onToggle(
                                    vendors.map((e) => e.vendorId.toString()),
                                    v == true,
                                  ),
                            ),
                            const SizedBox(height: 12),
                            SearchWidget(
                              hintText:
                                  'Search vendor by name, company or mobile number',
                              textController: _searchController,
                              onSubmit: widget.onSearch,
                            ),
                            const SizedBox(height: 12),
                            Expanded(
                              child:
                                  isLoading
                                      ? Center(child: loader())
                                      : vendors.isEmpty
                                      ? _centeredNoData(
                                        'No vendors available for selected materials.',
                                      )
                                      : ListView.separated(
                                        controller: _scrollController,
                                        padding: const EdgeInsets.only(
                                          bottom: 12,
                                        ),
                                        itemCount: vendors.length,
                                        separatorBuilder:
                                            (_, __) =>
                                                const SizedBox(height: 10),
                                        itemBuilder: (context, index) {
                                          final v = vendors[index];
                                          final id = v.vendorId.toString();
                                          return _VendorCard(
                                            key: ValueKey(v.vendorId),
                                            vendor: v,
                                            selected: selected.contains(id),
                                            onSelected:
                                                (val) => widget.onToggle([
                                                  id,
                                                ], val == true),
                                          );
                                        },
                                      ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ),

            // ============ Sticky Send button ============
            SafeArea(
              top: false,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: const BoxDecoration(
                  color: _C.white,
                  border: Border(top: BorderSide(color: _C.border)),
                ),
                child: ValueListenableBuilder<Set<String>>(
                  valueListenable: widget.selectedVendors,
                  builder: (context, selected, _) {
                    final canSend =
                        widget.selectedMaterialCount > 0 && selected.isNotEmpty;
                    return FilledButton(
                      onPressed: canSend ? widget.onSend : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: _C.primary,
                        disabledBackgroundColor: _C.primary.withValues(
                          alpha: 0.4,
                        ),
                        foregroundColor: _C.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Send Enquiry',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Widgets
// ---------------------------------------------------------------------------
class _EmptyHint extends StatelessWidget {
  final String text;
  const _EmptyHint(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Center(
      child: Text(
        text,
        style: const TextStyle(color: _C.textMuted, fontSize: 13),
      ),
    ),
  );
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final bool value;
  final int selectedCount;
  final ValueChanged<bool?> onChanged;

  const _SectionHeader({
    required this.title,
    required this.value,
    required this.selectedCount,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CustomCheckBox(isSelected: value, onChanged: onChanged),
        const SizedBox(width: 8),
        Text(title, style: AppTextStyle.ts14SB(color: _C.text)),
        const Spacer(),
        _Chip(
          label: '$selectedCount Selected',
          background: _C.purpleBg,
          foreground: _C.purple,
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;
  final Color? borderColor;
  final TextStyle? textStyle;

  const _Chip({
    required this.label,
    required this.background,
    required this.foreground,
    this.borderColor,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(5),
        border: borderColor != null ? Border.all(color: borderColor!) : null,
      ),
      child: Text(
        label,
        style:
            textStyle?.copyWith(color: foreground) ??
            AppTextStyle.ts12SB(color: foreground),
      ),
    );
  }
}

class _MaterialCard extends StatelessWidget {
  final MaterialRequisitionDetailModel item;
  final bool selected;
  final ValueChanged<bool?> onChanged;
  final VoidCallback onViewVendor;

  const _MaterialCard({
    required this.item,
    required this.selected,
    required this.onChanged,
    required this.onViewVendor,
  });

  bool get _isDirect => item.materialRequisitionType == 'Direct';

  @override
  Widget build(BuildContext context) {
    final category = _isDirect ? item.level1Name : item.materialName;
    final name = _isDirect ? item.level4Name : item.subMaterialName;
    final uom = _isDirect ? item.level4SubMaterialUomCode : item.uomCode;
    final qty = '${item.materialQuantity.addCommas()} $uom';

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => onChanged(!selected),
      child: Container(
        decoration: BoxDecoration(
          color: selected ? _C.primarySoft : _C.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: selected ? _C.primaryChipBg : _C.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 3, color: _C.primary),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        spacing: 10,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                CustomCheckBox(
                                  isSelected: selected,
                                  onChanged: onChanged,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: _Chip(
                                    label: category,
                                    background:
                                        selected
                                            ? _C.white.withValues(alpha: 0.5)
                                            : _C.primaryChipBg,
                                    foreground: _C.primary,
                                    textStyle: AppTextStyle.ts12SB(
                                      color: _C.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _Chip(
                            label: qty,
                            background: selected ? _C.white : _C.greyChip,
                            foreground: _C.text,
                            borderColor: _C.border,
                            textStyle: AppTextStyle.ts10SB(color: _C.text),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(name, style: AppTextStyle.ts12M(color: _C.text)),
                      buildRowTitleValue(
                        title: "Required Date",
                        fixesWidth: 110,
                        singleLine: false,
                        valueTextStyle: AppTextStyle.ts12M(color: _C.text),
                        titleTextStyle: AppTextStyle.ts12M(color: _C.textMuted),
                        value: formatDateTimeAsDDMMMYYYY(item.requiredDate),
                      ),

                      // "View Vendor" only appears for selected materials
                      if (selected) ...[
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              CustomButton(
                                onPressed: onViewVendor,
                                text: 'View Vendor',
                                backgroundColor: _C.white,
                                textColor: _C.primary,
                                borderColor: _C.primary,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VendorCard extends StatelessWidget {
  final VendorModel vendor;
  final bool selected;
  final ValueChanged<bool?> onSelected;

  const _VendorCard({
    super.key,
    required this.vendor,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return CustomExpandableCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _C.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: selected ? _C.primary : _C.border),
      ),
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomCheckBox(isSelected: selected, onChanged: onSelected),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        vendor.vendorName,
                        style: AppTextStyle.ts14SB(color: _C.text),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _Chip(
                      label: vendor.ownershipType,
                      background: _C.tealBg,
                      foreground: _C.teal,
                      textStyle: AppTextStyle.ts12M(color: _C.teal),
                    ),
                  ],
                ),
              ),
              horizontalSpacing(width: 40),
              _Chip(
                label: vendor.vendorBusinessType,
                background: _C.greyChip,
                foreground: _C.textMuted,
                textStyle: AppTextStyle.ts12M(color: _C.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            vendor.companyName,
            style: AppTextStyle.ts12M(color: _C.textMuted),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(height: 1, color: _C.border),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildColumnTitleValue(
                title: 'Mobile Number',
                titleTextStyle: AppTextStyle.ts12M(color: _C.textMuted),
                value: vendor.mobileNumber,
              ),
              buildColumnTitleValue(
                title: 'E-Mail ID',
                titleTextStyle: AppTextStyle.ts12M(color: _C.textMuted),
                value: vendor.emailId,
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: _C.border),
          const SizedBox(height: 10),
          buildColumnTitleValue(
            title: 'GST Number',
            removeExpanded: true,
            titleTextStyle: AppTextStyle.ts12M(color: _C.textMuted),
            value: vendor.gstNumber,
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: _C.border),
          const SizedBox(height: 10),
          buildColumnTitleValue(
            title: 'Address',
            removeExpanded: true,
            titleTextStyle: AppTextStyle.ts12M(color: _C.textMuted),
            value: vendor.address,
          ),
        ],
      ),
    );
  }
}
