import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:k3h_erp_app/core/route_authorization.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/grn/data/model/grn.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/grn/presentation/cubit/grn_cubit.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/presentation/cubit/material_requisition_cubit.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/widgets/app_bar/custom_app_bar_with_back_button.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_button.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';
import 'package:k3h_erp_app/widgets/expansion_tile/custom_expansion_tile.dart';
import 'package:k3h_erp_app/widgets/text_field/custom_text_field.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';

class AddGrnMaterialScreen extends StatefulWidget {
  final MaterialRequisitionDetailGrnDatum? materialDetails;
  final int? index;
  const AddGrnMaterialScreen({
    super.key,
    required this.materialDetails,
    required this.index,
  });
  @override
  State<AddGrnMaterialScreen> createState() => _AddGrnMaterialScreenState();
}

class _AddGrnMaterialScreenState extends State<AddGrnMaterialScreen> {
  late final MaterialRequisitionCubit _materialRequisitionCubit;
  late final GrnCubit _grnCubit;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final Map<int, TextEditingController> _quantityControllers = {};
  final ValueNotifier<Set<int>> _collapsed = ValueNotifier({});
  List<MaterialRequisitionDetailGrnDatum> _items = [];
  bool get _isEditMode => widget.materialDetails != null;
  @override
  void initState() {
    super.initState();
    _materialRequisitionCubit = context.read<MaterialRequisitionCubit>();
    _grnCubit = context.read<GrnCubit>();
  }

  @override
  void dispose() {
    for (final controller in _quantityControllers.values) {
      controller.dispose();
    }
    _collapsed.dispose();
    super.dispose();
  }

  int _indexInList(int detailId) => _grnCubit.state.materialList.indexWhere(
    (e) => e.materialRequisitionDetailId == detailId,
  );
  MaterialRequisitionDetailGrnDatum _withQuantity(
    MaterialRequisitionDetailGrnDatum item,
    double quantity,
  ) => MaterialRequisitionDetailGrnDatum.fromJson({
    ...item.toJson(),
    "TotalReceivedMaterialQuantity": quantity,
    "TotalReceivedQuantityByRequisition": _tillDate(item) + quantity,
  });
  double _tillDate(MaterialRequisitionDetailGrnDatum item) {
    final value =
        item.totalReceivedQuantityByRequisition -
        item.totalReceivedMaterialQuantity;
    return value > 0 ? value : 0;
  }

  double _maxAllowed(MaterialRequisitionDetailGrnDatum item) {
    final value = item.materialQuantity - _tillDate(item);
    return value > 0 ? double.parse(value.toStringAsFixed(2)) : 0;
  }

  double? _parse(String text) =>
      double.tryParse(text.replaceAll(',', '').trim());
  double _typed(MaterialRequisitionDetailGrnDatum item) =>
      _parse(_controllerFor(item).text) ?? 0;
  List<MaterialRequisitionDetailGrnDatum> _itemsFrom(
    MaterialRequisitionState state,
  ) {
    final editing = widget.materialDetails;
    if (editing != null) return [editing];
    final details =
        state.materialRequisitionOverview?.materialRequisitionDetailData ?? [];
    return details
        .where(
          (d) =>
              d.approvalStatus.trim().toUpperCase() == "APPROVED" &&
              d.purchaseOrderURL.trim().isNotEmpty,
        )
        .map((d) {
          final index = _indexInList(d.materialRequisitionDetailId);
          if (index != -1) return _grnCubit.state.materialList[index];
          return MaterialRequisitionDetailGrnDatum.fromJson({
            ...d.toJson(),
            "MaterialRequisitionDetailGRNId": 0,
            "MaterialRequisitionGRNId": 0,
            "TotalReceivedMaterialQuantity": 0.0,
            "TotalReceivedQuantityByRequisition":
                d.materialReceivedQuantityTillDate,
          });
        })
        .toList();
  }

  TextEditingController _controllerFor(MaterialRequisitionDetailGrnDatum item) {
    return _quantityControllers.putIfAbsent(
      item.materialRequisitionDetailId,
      () => TextEditingController(
        text: item.totalReceivedMaterialQuantity.addCommas(),
      ),
    );
  }

  String _poKey(MaterialRequisitionDetailGrnDatum item) =>
      '${item.vendorId}|${item.poSystemGeneratedCode}';
  String? _lockedPoKey() {
    final shown = _items.map((e) => e.materialRequisitionDetailId).toSet();
    for (final e in _grnCubit.state.materialList) {
      if (e.materialRequisitionDetailGrnId != 0 ||
          !shown.contains(e.materialRequisitionDetailId)) {
        return _poKey(e);
      }
    }
    for (final e in _items) {
      if (_typed(e) > 0) return _poKey(e);
    }
    return null;
  }

  bool _isLocked(MaterialRequisitionDetailGrnDatum item) {
    if (_maxAllowed(item) <= 0) return true;
    final key = _lockedPoKey();
    return key != null && key != _poKey(item);
  }

  void _submit() {
    final form = _formKey.currentState;
    if (form == null) return;
    if (!form.validate()) {
      _collapsed.value = {};
      return;
    }
    final items = _itemsFrom(_materialRequisitionCubit.state);
    final quantities = {
      for (final item in items) item.materialRequisitionDetailId: _typed(item),
    };
    final selected =
        items
            .where(
              (e) =>
                  quantities[e.materialRequisitionDetailId]! > 0 ||
                  e.materialRequisitionDetailGrnId != 0,
            )
            .toList();
    if (selected.isEmpty) {
      showErrorMessage(
        context,
        "Error",
        "Please enter Received Quantity for at least one Material",
      );
      return;
    }
    final poKeys = {
      ...selected.map(_poKey),
      ..._grnCubit.state.materialList
          .where((e) => !quantities.containsKey(e.materialRequisitionDetailId))
          .map(_poKey),
    };
    if (poKeys.length > 1) {
      showErrorMessage(
        context,
        "Error",
        "Receive materials of only one Purchase Order at a time.",
      );
      return;
    }
    for (final item in items) {
      final quantity = quantities[item.materialRequisitionDetailId]!;
      var index = _indexInList(item.materialRequisitionDetailId);
      if (_isEditMode) index = widget.index ?? index;
      if (quantity > 0 || item.materialRequisitionDetailGrnId != 0) {
        final material = _withQuantity(item, quantity);
        index == -1
            ? _grnCubit.addMaterial(material)
            : _grnCubit.updateMaterialList(material, index);
      } else if (index != -1) {
        _grnCubit.deleteMaterial(index);
      }
    }
    goRouter.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWithBackButton(
        screenTitle: "Goods Receipt Note",
        authorization: AuthorizationModel(),
      ),
      body: BlocBuilder<MaterialRequisitionCubit, MaterialRequisitionState>(
        bloc: _materialRequisitionCubit,
        builder: (context, state) {
          if (state.isLoading ?? false) {
            return const Center(child: CircularProgressIndicator());
          }
          _items = _itemsFrom(state);
          final groups =
              <(String, String), List<MaterialRequisitionDetailGrnDatum>>{};
          for (final item in _items) {
            groups
                .putIfAbsent((
                  item.vendorName,
                  item.vendorCompanyName,
                ), () => [])
                .add(item);
          }
          if (groups.isEmpty) {
            return const Center(child: Text("No materials found."));
          }
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              children: [
                BlocBuilder<MaterialRequisitionCubit, MaterialRequisitionState>(
                  builder: (context, state) {
                    final overview = state.materialRequisitionOverview!;
                    return RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: overview.systemGeneratedCode,
                            style: AppTextStyle.ts14M(color: AppColor.black),
                          ),
                          TextSpan(
                            text: " > ",
                            style: AppTextStyle.ts14M(color: AppColor.black),
                          ),
                          TextSpan(
                            text: overview.projectName,
                            style: AppTextStyle.ts14M(color: AppColor.grey),
                          ),
                          TextSpan(
                            text: " > ",
                            style: AppTextStyle.ts14M(color: AppColor.black),
                          ),
                          TextSpan(
                            text: overview.materialRequisitionStatus,
                            style: AppTextStyle.ts14M(color: AppColor.grey),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                verticalSpacing(),
                SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        for (final entry in groups.entries)
                          _vendorCard(entry.key.$1, entry.key.$2, entry.value),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          height: 70,
          padding: const EdgeInsets.all(16),
          color: AppColor.white,
          child: CustomButton(text: "Save", onPressed: _submit),
        ),
      ),
    );
  }

  Widget _vendorCard(
    String vendor,
    String company,
    List<MaterialRequisitionDetailGrnDatum> items,
  ) {
    return Container(
      padding: EdgeInsets.all(12.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: commonCardDecoration(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppColor.grey2.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            padding: EdgeInsets.all(12.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(company, style: AppTextStyle.ts14M()),
                SizedBox(height: 4.h),
                vendorNameTile(companyName: vendor),
              ],
            ),
          ),
          verticalSpacing(),
          Column(children: items.map(_materialCard).toList()),
        ],
      ),
    );
  }

  Widget _materialCard(MaterialRequisitionDetailGrnDatum item) {
    final id = item.materialRequisitionDetailId;
    final ordered = item.materialQuantity;
    final tillDate = _tillDate(item);
    final progress =
        ordered > 0 ? (tillDate / ordered).clamp(0.0, 1.0).toDouble() : 0.0;
    final isDirect = item.materialRequisitionType.toUpperCase() == 'DIRECT';
    return CustomExpandableCard(
      key: ValueKey(id),
      initiallyExpanded: true,
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(10.w),
      bodyPadding: EdgeInsets.only(top: 4.h),
      decoration: BoxDecoration(
        color: AppColor.white,
        border: Border.all(color: AppColor.dividerColor),
        borderRadius: BorderRadius.circular(8.r),
      ),
      header: Align(
        alignment: Alignment.centerLeft,
        child: _pill(item.materialName, AppColor.lightBlueBg2),
      ),
      headerBottom: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: 4.h),
          Text(
            item.subMaterialName,
            style: AppTextStyle.ts14M(color: AppColor.darkBlue),
          ),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Received Till Date",
                style: AppTextStyle.ts12M(color: AppColor.grey),
              ),
              Text.rich(
                TextSpan(
                  text:
                      "${tillDate.addCommas()} ${isDirect ? item.level4SubMaterialUomCode : item.uomCode}",
                  style: AppTextStyle.ts14SB(color: AppColor.primary),
                  children: [
                    TextSpan(
                      text: " / ${ordered.addCommas()}",
                      style: AppTextStyle.ts14R(color: AppColor.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          LinearProgressIndicator(
            value: progress,
            minHeight: 6.h,
            color: AppColor.primary,
            backgroundColor: AppColor.dividerColor,
            borderRadius: BorderRadius.circular(6.r),
          ),
          SizedBox(height: 4.h),
          Align(
            alignment: Alignment.centerRight,
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _controllerFor(item),
              builder: (context, value, _) {
                final now = _parse(value.text) ?? 0;
                final pending = ordered - tillDate - now;
                return Text(
                  "${(pending > 0 ? pending : 0).addCommas()} ${isDirect ? item.level4SubMaterialUomCode : item.uomCode} pending",
                  style: AppTextStyle.ts10M(color: AppColor.grey),
                );
              },
            ),
          ),
        ],
      ),
      body: _quantityBox(item),
    );
  }

  Widget _quantityBox(MaterialRequisitionDetailGrnDatum item) {
    final isDirect = item.materialRequisitionType.toUpperCase() == 'DIRECT';

    return Container(
      margin: EdgeInsets.only(top: 8.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColor.lightBlue.withValues(alpha: 0.5),
        border: Border.all(color: AppColor.lightBlue),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: ListenableBuilder(
        listenable: Listenable.merge(_items.map(_controllerFor).toList()),
        builder: (context, _) {
          final locked = _isLocked(item);
          return CustomTextField(
            fillColor: locked ? AppColor.grey2 : AppColor.white,
            title:
                "Now Received Quantity (${isDirect ? item.level4SubMaterialUomCode : item.uomCode})",
            hint: "Enter Received Quantity",
            readOnly: locked,
            bottomMargin: 0,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textController: _controllerFor(item),
            suffixWidget: Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
              child: _pill(
                (isDirect ? item.level4SubMaterialUomCode : item.uomCode) ?? '',
                AppColor.lightBlueBg2,
              ),
            ),
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) return null;
              final number = _parse(text);
              if (number == null || !number.isFinite || number < 0) {
                return "Enter a valid quantity.";
              }
              final max = _maxAllowed(item);
              if (number > max) {
                return "Received Quantity cannot exceed ${max.addCommas()}.";
              }
              return null;
            },
          );
        },
      ),
    );
  }

  Widget _pill(String text, Color background) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Text(text, style: AppTextStyle.ts12M(color: AppColor.primary)),
    );
  }
}
