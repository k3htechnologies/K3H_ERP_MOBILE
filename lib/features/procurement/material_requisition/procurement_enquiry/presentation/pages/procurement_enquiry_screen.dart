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
  final _searchController = TextEditingController();
  final _materialScrollController = ScrollController();
  final _enquiryCubit = ProcurementEnquiryCubit();

  /// Selected ids (stored as String so it works whatever the model's id type
  /// is). Sets are replaced (never mutated) so listeners always fire.
  final ValueNotifier<Set<String>> _selectedMaterials = ValueNotifier({});
  final ValueNotifier<Set<String>> _selectedVendors = ValueNotifier({});
  final ValueNotifier<String> _query = ValueNotifier('');

  late final Listenable _rebuild = Listenable.merge([
    _selectedMaterials,
    _selectedVendors,
    _query,
  ]);

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _enquiryCubit.close();
    _searchController.dispose();
    _materialScrollController.dispose();
    _selectedMaterials.dispose();
    _selectedVendors.dispose();
    _query.dispose();
    super.dispose();
  }

  String _idOf(MaterialRequisitionDetailModel m) =>
      m.materialRequisitionDetailId.toString();

  List<VendorModel> _filteredVendors(List<VendorModel> all) {
    final query = _query.value.trim().toLowerCase();
    if (query.isEmpty) return all;
    return all
        .where(
          (v) =>
              v.vendorName.toLowerCase().contains(query) ||
              v.companyName.toLowerCase().contains(query) ||
              v.mobileNumber.contains(query),
        )
        .toList();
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

  // ---- Material selection -> vendor API -----------------------------------

  void _onMaterialsToggled(Iterable<String> ids, bool add) {
    _select(_selectedMaterials, ids, add);
    _loadVendors();
  }

  void _loadVendors() {
    final selected = _selectedMaterials.value;

    // Nothing selected -> clear vendors and vendor selection.
    if (selected.isEmpty) {
      _enquiryCubit.reset();
      _selectedVendors.value = {};
      return;
    }

    _enquiryCubit.getVendor(
      context: context,
      materialRequisitionId: widget.materialRequisitionId,
      uniqueKey: widget.uniqueKey,
      projectId: widget.projectId,
      materialRequisitionDetailIds: selected,
    );
  }

  bool get _canSend =>
      _selectedMaterials.value.isNotEmpty && _selectedVendors.value.isNotEmpty;

  void _sendEnquiry() {
    // TODO: call your cubit here with:
    //  - _selectedMaterials.value (materialRequisitionDetailIds)
    //  - _selectedVendors.value   (vendor ids)
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Enquiry sent for ${_selectedMaterials.value.length} material(s) '
          'to ${_selectedVendors.value.length} vendor(s)',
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
          _loadVendors();
        }
      },
      builder: (context, state) {
        final materials =
            state.materialRequisitionOverview?.materialRequisitionDetailData ??
            const <MaterialRequisitionDetailModel>[];

        return ListenableBuilder(
          listenable: _rebuild,
          builder: (context, _) {
            // Computed here so it recalculates whenever selection changes.
            final allMaterialsSelected =
                materials.isNotEmpty &&
                materials.every(
                  (m) => _selectedMaterials.value.contains(_idOf(m)),
                );

            return BlocConsumer<
              ProcurementEnquiryCubit,
              ProcurementEnquiryState
            >(
              bloc: _enquiryCubit,
              // Drop selected vendors that are no longer in the returned list.
              listener: (context, enquiryState) {
                final validIds =
                    enquiryState.vendorList
                        .map((e) => e.vendorId.toString())
                        .toSet();
                final cleaned =
                    _selectedVendors.value.where(validIds.contains).toSet();
                if (cleaned.length != _selectedVendors.value.length) {
                  _selectedVendors.value = cleaned;
                }
              },
              builder: (context, enquiryState) {
                final vendors = _filteredVendors(enquiryState.vendorList);
                final allVendorsSelected =
                    vendors.isNotEmpty &&
                    vendors.every(
                      (v) => _selectedVendors.value.contains(
                        v.vendorId.toString(),
                      ),
                    );

                return Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.only(bottom: 16),
                        children: [
                          _SectionHeader(
                            title: 'Select Material',
                            value: allMaterialsSelected,
                            selectedCount: _selectedMaterials.value.length,
                            onChanged:
                                (v) => _onMaterialsToggled(
                                  materials.map(_idOf),
                                  v == true,
                                ),
                          ),
                          const SizedBox(height: 12),
                          if (materials.isEmpty)
                            const _EmptyHint('No materials found')
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 16,
                              ),
                              decoration: BoxDecoration(
                                color: _C.white,
                                border: Border.all(color: _C.border),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: ConstrainedBox(
                                // Materials scroll inside this box; the rest
                                // of the screen scrolls with the outer list.
                                constraints: const BoxConstraints(
                                  maxHeight: 320,
                                ),
                                child: Scrollbar(
                                  controller: _materialScrollController,
                                  thumbVisibility: materials.length > 3,
                                  radius: const Radius.circular(10),
                                  thickness: 3,
                                  child: ListView.separated(
                                    controller: _materialScrollController,
                                    shrinkWrap: true,
                                    padding: const EdgeInsets.only(right: 8),
                                    itemCount: materials.length,
                                    separatorBuilder:
                                        (_, __) => const SizedBox(height: 10),
                                    itemBuilder: (context, index) {
                                      final m = materials[index];
                                      return _MaterialCard(
                                        item: m,
                                        selected: _selectedMaterials.value
                                            .contains(_idOf(m)),
                                        onChanged:
                                            (v) => _onMaterialsToggled([
                                              _idOf(m),
                                            ], v == true),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                          const SizedBox(height: 16),
                          _SectionHeader(
                            title: 'Select Vendor',
                            value: allVendorsSelected,
                            selectedCount: _selectedVendors.value.length,
                            onChanged:
                                (v) => _select(
                                  _selectedVendors,
                                  vendors.map((e) => e.vendorId.toString()),
                                  v == true,
                                ),
                          ),
                          const SizedBox(height: 12),
                          SearchWidget(
                            textController: _searchController,
                            onSubmit: (v) => _query.value = v,
                          ),
                          const SizedBox(height: 12),
                          if ((enquiryState.isLoading ?? false) &&
                              vendors.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 24),
                              child: Center(child: loader()),
                            )
                          else if (_selectedMaterials.value.isEmpty)
                            const _EmptyHint('Select a material to see vendors')
                          else if (vendors.isEmpty)
                            const _EmptyHint('No vendors found')
                          else
                            for (final v in vendors) ...[
                              _VendorCard(
                                // Key keeps each card's expanded state stable
                                // when the list is filtered.
                                key: ValueKey(v.vendorId),
                                vendor: v,
                                selected: _selectedVendors.value.contains(
                                  v.vendorId.toString(),
                                ),
                                onSelected:
                                    (val) => _select(_selectedVendors, [
                                      v.vendorId.toString(),
                                    ], val == true),
                              ),
                              const SizedBox(height: 10),
                            ],
                        ],
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: const BoxDecoration(
                        border: Border(top: BorderSide(color: _C.border)),
                      ),
                      alignment: Alignment.centerRight,
                      child: FilledButton(
                        onPressed: _canSend ? _sendEnquiry : null,
                        style: FilledButton.styleFrom(
                          backgroundColor: _C.primary,
                          disabledBackgroundColor: _C.primary.withValues(
                            alpha: 0.4,
                          ),
                          foregroundColor: _C.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 12,
                          ),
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
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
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

  const _MaterialCard({
    required this.item,
    required this.selected,
    required this.onChanged,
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
                    ),
                  ],
                ),
              ),
              horizontalSpacing(width: 40),
              _Chip(
                label: vendor.vendorBusinessType,
                background: _C.greyChip,
                foreground: _C.textMuted,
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
