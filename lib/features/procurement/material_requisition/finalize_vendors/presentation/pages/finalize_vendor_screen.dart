import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/finalize_vendors/data/model/material_wise_quotation.model.dart';
// TODO: adjust this path if your cubit lives elsewhere
import 'package:k3h_erp_app/features/procurement/material_requisition/finalize_vendors/presentation/cubit/finalize_vendor_cubit.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/presentation/cubit/material_requisition_cubit.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_icon_button.dart';
import 'package:k3h_erp_app/widgets/checkbox/custom_checkbox.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class FinalizeVendorScreen extends StatefulWidget {
  const FinalizeVendorScreen({super.key});

  @override
  State<FinalizeVendorScreen> createState() => _FinalizeVendorScreenState();
}

class _FinalizeVendorScreenState extends State<FinalizeVendorScreen> {
  late FinalizeVendorCubit _finalizeVendorCubit;
  late MaterialRequisitionCubit _materialRequisitionCubit;

  /// uniquekey -> selected vendorId
  final Map<String, int> _selectedVendors = {};

  /// Compare mode
  bool _isCompareMode = false;
  final Set<String> _compareSelected = {}; // material uniquekeys

  bool get _hasVendorSelected => _selectedVendors.isNotEmpty;
  bool get _canRunCompare => _isCompareMode && _compareSelected.isNotEmpty;

  @override
  void initState() {
    _finalizeVendorCubit = context.read<FinalizeVendorCubit>();
    _materialRequisitionCubit = context.read<MaterialRequisitionCubit>();
    _loadData();
    super.initState();
  }

  Future<void> _loadData() async {
    final overview =
        _materialRequisitionCubit.state.materialRequisitionOverview;

    await _finalizeVendorCubit.getMaterialWiseQuotation(
      context: context,
      materialRequisitionId: overview?.materialRequisitionId ?? 0,
      projectId: overview?.projectId ?? 0,
      uniquekey: overview?.uniquekey ?? '',
    );

    if (!mounted) return;
    _preselectFinalizedVendors();
  }

  /// Pre-select vendors that are already finalized
  void _preselectFinalizedVendors() {
    setState(() {
      for (final item in _finalizeVendorCubit.state.materialWiseQuotationList) {
        for (final vendor in item.materialWiseVendorQuotationData) {
          if (vendor.isFinalized) {
            _selectedVendors[item.uniquekey] = vendor.vendorId;
          }
        }
      }
    });
  }

  // ───────────────────────── COMPARE ─────────────────────────

  void _onCompareTap() {
    // 1st tap: enter compare mode (checkboxes + select all appear)
    if (!_isCompareMode) {
      setState(() => _isCompareMode = true);
      return;
    }
    // 2nd tap: run compare (only possible when something is selected)
    if (_compareSelected.isEmpty) return;
    _runCompare();
  }

  void _exitCompareMode() {
    setState(() {
      _compareSelected.clear();
      _isCompareMode = false;
    });
  }

  void _toggleSelectAll() {
    final allKeys =
        _finalizeVendorCubit.state.materialWiseQuotationList
            .map((e) => e.uniquekey)
            .toSet();
    setState(() {
      if (_compareSelected.length == allKeys.length) {
        _compareSelected.clear();
      } else {
        _compareSelected
          ..clear()
          ..addAll(allKeys);
      }
    });
  }

  void _toggleMaterial(String uniquekey) {
    setState(() {
      if (!_compareSelected.remove(uniquekey)) {
        _compareSelected.add(uniquekey);
      }
    });
  }

  Future<void> _runCompare() async {
    final overview =
        _materialRequisitionCubit.state.materialRequisitionOverview;

    // TODO: adjust keys to match your API contract
    final body = {
      "MaterialRequisitionId": overview?.materialRequisitionId ?? 0,
      "ProjectId": overview?.projectId ?? 0,
      "Materials":
          _finalizeVendorCubit.state.materialWiseQuotationList
              .where((m) => _compareSelected.contains(m.uniquekey))
              .map(
                (m) => {
                  "MaterialRequisitionDetailId": m.materialRequisitionDetailId,
                  "Uniquekey": m.uniquekey,
                },
              )
              .toList(),
    };

    // final success = await _finalizeVendorCubit.compareMaterials(
    //   context: context,
    //   body: body,
    // );

    final success = true;
    if (!mounted || !success) return;
    _exitCompareMode(); // deselect all + hide checkboxes
  }

  // ───────────────────────── FINALIZE ─────────────────────────

  Future<void> _onFinalize() async {
    if (_selectedVendors.isEmpty) {
      showErrorMessage(context, 'Error', 'Please select at least one vendor');
      return;
    }

    final overview =
        _materialRequisitionCubit.state.materialRequisitionOverview;

    // TODO: adjust keys to match your API contract
    final body = {
      "MaterialRequisitionId": overview?.materialRequisitionId ?? 0,
      "ProjectId": overview?.projectId ?? 0,
      "FinalizedVendors":
          _finalizeVendorCubit.state.materialWiseQuotationList
              .where((m) => _selectedVendors.containsKey(m.uniquekey))
              .map(
                (m) => {
                  "MaterialRequisitionQuotationId":
                      m.materialRequisitionQuotationId,
                  "MaterialRequisitionQuotationTermsId":
                      m.materialRequisitionQuotationTermsId,
                  "MaterialRequisitionDetailId": m.materialRequisitionDetailId,
                  "Uniquekey": m.uniquekey,
                  "VendorId": _selectedVendors[m.uniquekey],
                },
              )
              .toList(),
    };

    await _finalizeVendorCubit.addFinalizedVendor(context: context, body: body);
  }

  // ───────────────────────── BUILD ─────────────────────────

  @override
  Widget build(BuildContext context) {
    final compareActive = !_isCompareMode || _canRunCompare;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Material Wise Vendor Finalization',
                style: AppTextStyle.ts14M(color: AppColor.grey),
              ),
            ),
            Row(
              spacing: 10,
              children: [
                if (_isCompareMode) ...[
                  CustomIconButton(
                    icon: const Icon(
                      Icons.close,
                      size: 18,
                      color: AppColor.primary,
                    ),
                    onPressed: _exitCompareMode,
                  ),
                  CustomIconButton(
                    backgroundColor: AppColor.lightBlue,
                    icon: const Icon(
                      Icons.select_all,
                      size: 18,
                      color: AppColor.primary,
                    ),
                    onPressed: _toggleSelectAll,
                  ),
                ],
                CustomIconButton(
                  backgroundColor: AppColor.lightBlue,
                  onPressed: compareActive ? _onCompareTap : () {},
                  icon: Icon(
                    Icons.balance_outlined,
                    size: 18,
                    color: compareActive ? AppColor.primary : AppColor.grey2,
                  ),
                ),
                CustomIconButton(
                  onPressed: _hasVendorSelected ? _onFinalize : () {},
                  icon: Icon(
                    LucideIcons.circleCheck,
                    size: 18,
                    color:
                        _hasVendorSelected ? AppColor.primary : AppColor.grey2,
                  ),
                ),
              ],
            ),
          ],
        ),
        verticalSpacing(height: 12),
        Expanded(
          child: BlocBuilder<FinalizeVendorCubit, FinalizeVendorState>(
            builder: (context, state) {
              if (state.isLoading ?? false) {
                return loader();
              }
              return ListView.separated(
                shrinkWrap: true,
                itemCount: state.materialWiseQuotationList.length,
                separatorBuilder:
                    (context, index) => verticalSpacing(height: 12),
                itemBuilder: (context, index) {
                  final item = state.materialWiseQuotationList[index];
                  return _buildMaterialCard(item);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMaterialCard(MaterialWiseQuotationModel item) {
    final dateText =
        item.requiredDate == null
            ? '-'
            : DateFormat('dd MMMM yyyy').format(item.requiredDate!);
    final isDirect = item.materialRequisitionType == 'Direct';
    final materialName = isDirect ? item.level4Name : item.materialName;
    final subMaterialName = isDirect ? '' : item.subMaterialName;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: commonCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Material chip + compare checkbox
          Row(
            spacing: 10,
            children: [
              if (_isCompareMode)
                CustomCheckBox(
                  isSelected: _compareSelected.contains(item.uniquekey),
                  onChanged: (_) => _toggleMaterial(item.uniquekey),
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
                      color: AppColor.lightBlue,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      materialName,
                      style: AppTextStyle.ts12SB(color: AppColor.primary),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (!isDirect) ...[
            verticalSpacing(height: 10),
            Text(subMaterialName, style: AppTextStyle.ts14M()),
          ],
          verticalSpacing(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _labelValue(
                'Required Qty',
                '${_formatQty(item.materialQuantity)} ${item.uomCode}',
              ),
              _labelValue('Required Date', dateText),
            ],
          ),
          verticalSpacing(height: 10),
          const Divider(height: 1, color: AppColor.dividerColor),
          verticalSpacing(height: 12),

          // Vendors: scrolls internally once taller than maxHeight
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 300),
            child: Scrollbar(
              thumbVisibility: item.materialWiseVendorQuotationData.length > 2,
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.only(right: 10),
                physics: const ClampingScrollPhysics(),
                itemCount: item.materialWiseVendorQuotationData.length,
                separatorBuilder:
                    (context, index) => verticalSpacing(height: 10),
                itemBuilder:
                    (context, index) => _buildVendorCard(
                      item,
                      item.materialWiseVendorQuotationData[index],
                    ),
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
    final isSelected = _selectedVendors[item.uniquekey] == vendor.vendorId;

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap:
          () => setState(
            () => _selectedVendors[item.uniquekey] = vendor.vendorId,
          ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColor.lightBlue.withValues(alpha: isSelected ? 0.6 : 0.3),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppColor.primary : AppColor.lightBlue,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Icon(
                  isSelected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  size: 22,
                  color: AppColor.primary,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        vendor.vendorName,
                        style: AppTextStyle.ts14M(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Row(
                        spacing: 4,
                        children: [
                          const Icon(
                            Icons.business_outlined,
                            size: 13,
                            color: AppColor.grey,
                          ),
                          Expanded(
                            child: Text(
                              vendor.companyName,
                              style: AppTextStyle.ts12M(color: AppColor.grey),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (vendor.isFinalized)
                  Text(
                    'Finalized',
                    style: AppTextStyle.ts12SB(color: AppColor.primary),
                  ),
              ],
            ),
            verticalSpacing(height: 6),
            const Divider(height: 1, color: AppColor.dividerColor),
            verticalSpacing(height: 6),
            buildRowTitleValue(
              title: 'Total Quote',
              fixesWidth: 90,
              titleTextStyle: AppTextStyle.ts12M(color: AppColor.grey),
              value: vendor.amount.toIndianCurrency(),
              customValueWidget: RichText(
                text: TextSpan(
                  text: vendor.amount.toIndianCurrency(),
                  style: AppTextStyle.ts14M(color: AppColor.primary),
                  children: [
                    TextSpan(
                      text: ' Incl. GST',
                      style: AppTextStyle.ts12M(color: AppColor.grey),
                    ),
                  ],
                ),
              ),
            ),
            verticalSpacing(height: 6),
            const Divider(height: 1, color: AppColor.dividerColor),
            verticalSpacing(height: 6),
            Row(
              children: [
                buildColumnTitleValue(
                  titleTextStyle: AppTextStyle.ts12M(color: AppColor.grey),
                  title: 'Installation',
                  value: vendor.installation.toIndianCurrency(),
                ),
                buildColumnTitleValue(
                  titleTextStyle: AppTextStyle.ts12M(color: AppColor.grey),
                  title: 'Per Piece Amount',
                  value: vendor.perPieceAmount.toIndianCurrency(),
                ),
              ],
            ),
            verticalSpacing(height: 6),
            const Divider(height: 1, color: AppColor.dividerColor),
            verticalSpacing(height: 6),
            buildColumnTitleValue(
              removeExpanded: true,
              titleTextStyle: AppTextStyle.ts12M(color: AppColor.grey),
              title: 'Delivery Days',
              value: vendor.expectedDeliveryInDays.addCommas(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _labelValue(String label, String value) {
    return buildColumnTitleValue(
      titleTextStyle: AppTextStyle.ts12M(color: AppColor.grey),
      valueTextStyle: AppTextStyle.ts12SB(),
      title: label,
      value: value,
    );
  }

  String _formatQty(double value) =>
      value == value.truncateToDouble()
          ? value.toInt().toString()
          : value.toString();
}
