import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:k3h_erp_app/core/cubit/utils_cubit.dart';
import 'package:k3h_erp_app/core/encryption_manager.dart';
import 'package:k3h_erp_app/core/route_authorization.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/finalize_vendors/presentation/cubit/finalize_vendor_cubit.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/grn/presentation/cubit/grn_cubit.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/data/model/material_requisition.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/presentation/cubit/material_requisition_cubit.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/quotation/presentation/cubit/quotation_cubit.dart';
import 'package:k3h_erp_app/routes/app_routes.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/utils/dialog_helper.dart';
import 'package:k3h_erp_app/utils/functions/utility_function.dart';
import 'package:k3h_erp_app/utils/static/static_dropdown_data.dart';
import 'package:k3h_erp_app/widgets/app_bar/custom_app_bar.dart';
import 'package:k3h_erp_app/widgets/approve_reject_widget.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_icon_button.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';
import 'package:k3h_erp_app/widgets/custom_from_to_date_picker.dart';
import 'package:k3h_erp_app/widgets/dropdown/custom_dropdown.dart';
import 'package:k3h_erp_app/widgets/status/status.dart';
import 'package:k3h_erp_app/widgets/text_field/custom_text_field.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class MaterialRequisitonScreen extends StatefulWidget {
  const MaterialRequisitonScreen({super.key});
  @override
  State<MaterialRequisitonScreen> createState() =>
      _MaterialRequisitonScreenState();
}

class _MaterialRequisitonScreenState extends State<MaterialRequisitonScreen> {
  // CUBIT
  late MaterialRequisitionCubit _materialRequisitionCubit;
  late UtilsCubit _utilsCubit;
  // PAGINATION
  late ScrollController scrollController;
  Timer? _debounce;
  //AUTHORIZATION
  late AuthorizationModel _routeAuthorizationModel;
  late TextEditingController _searchC,
      _filterCompanyName,
      _filterDepartment,
      _filterMrApprovalStatus;
  // FILTER
  final ValueNotifier<DateTime?> _startDateNotifier = ValueNotifier<DateTime?>(
    null,
  );
  final ValueNotifier<DateTime?> _endDateNotifier = ValueNotifier<DateTime?>(
    null,
  );
  final ValueNotifier<int> _filterCount = ValueNotifier(0);
  Map<String, dynamic>? selectedProject;
  Map<String, dynamic>? selectedType;
  Map<String, dynamic>? selectedMaterialRequisitionStatus;
  @override
  void initState() {
    super.initState();
    _materialRequisitionCubit = context.read<MaterialRequisitionCubit>();
    _utilsCubit = context.read<UtilsCubit>();
    _routeAuthorizationModel =
        Authorization.routeAuthorizationMap[AppRoutes.getMaterialRequisition] ??
        AuthorizationModel();
    _materialRequisitionCubit.getMaterialRequisitionList(context, 1);
    _onScroll();
    _initializeTextEditingController();
  }

  void _initializeTextEditingController() {
    _searchC = TextEditingController();
    _filterCompanyName = TextEditingController();
    _filterDepartment = TextEditingController();
    _filterMrApprovalStatus = TextEditingController();
  }

  void _onScroll() {
    scrollController = ScrollController();
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
              scrollController.position.maxScrollExtent - 100 &&
          !_materialRequisitionCubit.state.isLoading! &&
          _materialRequisitionCubit.state.materialRequisitionList.length <
              _materialRequisitionCubit.state.totalNumberOfRecord) {
        if (_debounce?.isActive ?? false) _debounce?.cancel();
        _debounce = Timer(const Duration(milliseconds: 300), () {
          _materialRequisitionCubit.getMaterialRequisitionList(
            context,
            _materialRequisitionCubit.state.currentPage + 1,
          );
        });
      }
    });
  }

  @override
  void dispose() {
    scrollController.dispose();
    _filterCount.dispose();
    _searchC.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _showPopupToDeleteMaterialRequisition({
    required int index,
    required MaterialRequisitionModel materialRequisitionModel,
    required BuildContext context,
  }) async {
    var result = await DialogHelper.deleteDialog(
      context,
      'You are about to delete this Material Requisition ?',
      'Deleting this Material Requisition will permanently remove all associated data.',
    );
    if (result && context.mounted) {
      _materialRequisitionCubit.deleteMaterialRequisition(
        index: index,
        materialRequisitionModel: materialRequisitionModel,
        context: context,
      );
    }
  }

  Future<void> _showBottomSheetToFilterMaterialRequisition(
    BuildContext context,
  ) async {
    final s = _materialRequisitionCubit.state;
    String? selectedDirection =
        s.currentSortColumn == "MR Code" ? s.currentSortDirection : null;
    final String initialUniqueId = s.searchText;
    final int initialProject = s.filterByProjectId;
    final String initialStatus = s.filterByMaterialRequisitionStatus;
    final String initialCompany = s.filterByCompanyName;
    final String initialDepartment = s.filterByDepartment;
    final String initialApprovalStatus = s.filterByMrApprovalStatus;
    final String initialType = s.filterByType;
    final DateTime? initialFromDate = s.filterByFromDate;
    final DateTime? initialToDate = s.filterByToDate;
    final String? initialDirection = selectedDirection;
    Map<String, dynamic>? findByName(List<dynamic> list, String name) {
      if (name.isEmpty) return null;
      for (final item in list) {
        if (item is Map && item['DisplayName'] == name) {
          return Map<String, dynamic>.from(item);
        }
      }
      return null;
    }

    final projectMatches = projectList.where(
      (p) => p['zAttributesId'] == initialProject,
    );
    _searchC.text = initialUniqueId;
    _filterCompanyName.text = initialCompany;
    _filterDepartment.text = initialDepartment;
    _filterMrApprovalStatus.text = initialApprovalStatus;
    _startDateNotifier.value = initialFromDate;
    _endDateNotifier.value = initialToDate;
    selectedProject =
        initialProject == 0 || projectMatches.isEmpty
            ? null
            : projectMatches.first;
    selectedType = findByName(materialRequisitionTypeList, initialType);
    selectedMaterialRequisitionStatus = findByName(
      materialRequisitionStatusList,
      initialStatus,
    );
    bool manualClose = false;
    bool applied = false;
    final ValueNotifier<bool> applyEnabled = ValueNotifier<bool>(false);
    void updateApplyState(StateSetter innerState) {
      innerState(() {
        final bool onlyOneDateSet =
            (_startDateNotifier.value != null &&
                _endDateNotifier.value == null) ||
            (_startDateNotifier.value == null &&
                _endDateNotifier.value != null);
        manualClose =
            _searchC.text.trim() != initialUniqueId ||
            _filterCompanyName.text.trim() != initialCompany ||
            _filterDepartment.text.trim() != initialDepartment ||
            _filterMrApprovalStatus.text.trim() != initialApprovalStatus ||
            _startDateNotifier.value != initialFromDate ||
            _endDateNotifier.value != initialToDate ||
            (selectedProject?['zAttributesId'] ?? 0) != initialProject ||
            (selectedType?['DisplayName'] ?? '') != initialType ||
            (selectedMaterialRequisitionStatus?['DisplayName'] ?? '') !=
                initialStatus ||
            selectedDirection != initialDirection;
        applyEnabled.value = manualClose && !onlyOneDateSet;
      });
    }

    await DialogHelper.showCustomFilterBottomSheet(
      context,
      title: "Filter - Material Requisition",
      contentWidget: StatefulBuilder(
        builder: (context, innerState) {
          return SingleChildScrollView(
            padding: EdgeInsets.only(right: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                verticalSpacing(),
                Text("Sort By Unique Id", style: AppTextStyle.ts14M()),
                verticalSpacing(),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        selectedDirection = "ASC";
                        updateApplyState(innerState);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 6,
                          horizontal: 12,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color:
                              selectedDirection == "ASC"
                                  ? AppColor.lightBlue
                                  : Colors.transparent,
                          border: Border.all(color: AppColor.grey, width: .5),
                        ),
                        child: Text("A-Z", style: AppTextStyle.ts12R()),
                      ),
                    ),
                    horizontalSpacing(),
                    GestureDetector(
                      onTap: () {
                        selectedDirection = "DESC";
                        updateApplyState(innerState);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 6,
                          horizontal: 12,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color:
                              selectedDirection == "DESC"
                                  ? AppColor.lightBlue
                                  : Colors.transparent,
                          border: Border.all(color: AppColor.grey, width: .5),
                        ),
                        child: Text("Z-A", style: AppTextStyle.ts12R()),
                      ),
                    ),
                  ],
                ),
                verticalSpacing(height: 20),
                CustomTextField(
                  title: "MR Code",
                  hint: "Enter MR Code",
                  textController: _searchC,
                  onChangeFunction: (_) => updateApplyState(innerState),
                ),
                CustomDropDownWidget(
                  title: "Project",
                  hintText: "Select Project",
                  initialValue: selectedProject,
                  dataList: projectList,
                  onSelected: (v) {
                    selectedProject = v;
                    updateApplyState(innerState);
                  },
                  onValueClear: () {
                    selectedProject = null;
                    updateApplyState(innerState);
                  },
                ),
                CustomTextField(
                  title: "Company Name",
                  hint: "Enter Company Name",
                  textController: _filterCompanyName,
                  onChangeFunction: (_) => updateApplyState(innerState),
                ),
                CustomTextField(
                  title: "Department",
                  hint: "Enter Department",
                  textController: _filterDepartment,
                  onChangeFunction: (_) => updateApplyState(innerState),
                ),
                CustomTextField(
                  title: "MR Approval Status",
                  hint: "Enter Approval Status",
                  textController: _filterMrApprovalStatus,
                  onChangeFunction: (_) => updateApplyState(innerState),
                ),
                CustomDropDownWidget(
                  title: "Type",
                  hintText: "Select Type",
                  initialValue: selectedType,
                  dataList: materialRequisitionTypeList,
                  onSelected: (v) {
                    selectedType = v;
                    updateApplyState(innerState);
                  },
                  onValueClear: () {
                    selectedType = null;
                    updateApplyState(innerState);
                  },
                ),
                CustomDropDownWidget(
                  title: "MR Status",
                  hintText: "Select MR Status",
                  initialValue: selectedMaterialRequisitionStatus,
                  dataList: materialRequisitionStatusList,
                  onSelected: (v) {
                    selectedMaterialRequisitionStatus = v;
                    updateApplyState(innerState);
                  },
                  onValueClear: () {
                    selectedMaterialRequisitionStatus = null;
                    updateApplyState(innerState);
                  },
                ),
                AnimatedBuilder(
                  animation: Listenable.merge([
                    _startDateNotifier,
                    _endDateNotifier,
                  ]),
                  builder: (context, child) {
                    return CustomFromToDatePicker(
                      fromDateTitle: "From Date",
                      toDateTitle: "To Date",
                      removeBottomMargin: false,
                      initialFromDate: _startDateNotifier.value,
                      initialToDate: _endDateNotifier.value,
                      onToDateChanged: (DateTime? fromDate, DateTime? toDate) {
                        _startDateNotifier.value = fromDate;
                        _endDateNotifier.value = toDate;
                        updateApplyState(innerState);
                      },
                    );
                  },
                ),
                verticalSpacing(),
              ],
            ),
          );
        },
      ),
      onClear: () {
        applied = true;
        _searchC.clear();
        _filterCompanyName.clear();
        _filterDepartment.clear();
        _filterMrApprovalStatus.clear();
        selectedProject = null;
        selectedType = null;
        selectedMaterialRequisitionStatus = null;
        _startDateNotifier.value = null;
        _endDateNotifier.value = null;
        _materialRequisitionCubit.applyFilterAndSort(
          context: context,
          filterBySystemGeneratedCode: "",
          filterByProjectId: 0,
          filterByMaterialRequisitionStatus: "",
          filterByCompanyName: "",
          filterByDepartment: "",
          filterByMrApprovalStatus: "",
          filterByType: "",
          filterByFromDate: null,
          filterByToDate: null,
          sortColumn: "",
          sortDirection: "",
          projectId: 0,
        );
      },
      onApply: () {
        final startDate = _startDateNotifier.value;
        final endDate = _endDateNotifier.value;
        if (startDate != null && endDate != null) {
          final startOnly = DateTime(
            startDate.year,
            startDate.month,
            startDate.day,
          );
          final endOnly = DateTime(endDate.year, endDate.month, endDate.day);
          if (endOnly.isBefore(startOnly)) {
            showErrorMessage(
              context,
              "Invalid dates",
              "End Date cannot be before Start Date",
            );
            return;
          }
        }
        applied = true;
        _materialRequisitionCubit.applyFilterAndSort(
          context: context,
          filterBySystemGeneratedCode: _searchC.text.trim(),
          filterByProjectId: selectedProject?['zAttributesId'] ?? 0,
          filterByMaterialRequisitionStatus:
              selectedMaterialRequisitionStatus?['DisplayName'],
          filterByCompanyName: _filterCompanyName.text.trim(),
          filterByDepartment: _filterDepartment.text.trim(),
          filterByMrApprovalStatus: _filterMrApprovalStatus.text.trim(),
          filterByType: selectedType?['DisplayName'],
          filterByFromDate: startDate,
          filterByToDate: endDate,
          sortColumn: selectedDirection != null ? "MR Code" : null,
          sortDirection: selectedDirection,
          projectId: 0,
        );
      },
      isApplyEnabled: applyEnabled.value,
      applyEnabledNotifier: applyEnabled,
    );
    if (!applied && manualClose) {
      _searchC.text = initialUniqueId;
      _filterCompanyName.text = initialCompany;
      _filterDepartment.text = initialDepartment;
      _filterMrApprovalStatus.text = initialApprovalStatus;
      _startDateNotifier.value = initialFromDate;
      _endDateNotifier.value = initialToDate;
      selectedProject =
          initialProject == 0 || projectMatches.isEmpty
              ? null
              : projectMatches.first;
      selectedType = findByName(materialRequisitionTypeList, initialType);
      selectedMaterialRequisitionStatus = findByName(
        materialRequisitionStatusList,
        initialStatus,
      );
    }
  }

  Future resetViewState() async {
    await _materialRequisitionCubit.resetOverview();
    if (mounted) {
      context.read<QuotationCubit>().resetState();
      context.read<FinalizeVendorCubit>().resetState();
      context.read<GrnCubit>().resetState();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MaterialRequisitionCubit, MaterialRequisitionState>(
      listener: (context, state) {
        _filterCount.value = _materialRequisitionCubit.updateFilterCount(state);
      },
      child: Scaffold(
        appBar: CustomAppBar(
          screenTitle: "Material Requisition",
          authorization: _routeAuthorizationModel,
          textController: _searchC,
          isFilterOn: true,
          onFilterTap: () {
            _showBottomSheetToFilterMaterialRequisition(context);
          },
          searchHintText: "Search By MR Code",
          onSearchSubmit: (value) {
            _materialRequisitionCubit.searchMaterialRequisition(context, value);
          },
          onAddCallback: () async {
            await _materialRequisitionCubit.clearMaterialList();
            await goRouter.pushNamed(AppRoutes.addMaterialRequisition);
          },
          onExportCallback: (value) {
            if (_materialRequisitionCubit
                .state
                .materialRequisitionList
                .isEmpty) {
              showErrorMessage(context, "", "No Data Found");
              return;
            }
            _materialRequisitionCubit.exportExcelPdf(context, value);
          },
          filterCountNotifier: _filterCount,
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            _searchC.clear();
            _materialRequisitionCubit.searchMaterialRequisition(context, "");
          },
          child: BlocBuilder<
            MaterialRequisitionCubit,
            MaterialRequisitionState
          >(
            builder: (context, state) {
              if ((state.isLoading ?? true) &&
                  state.materialRequisitionList.isEmpty) {
                return Center(child: loader());
              }
              if (state.materialRequisitionList.isEmpty) {
                return Center(
                  child: noDataWidget(message: "No Material Data Found"),
                );
              }
              return ListView.separated(
                controller: scrollController,
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                itemCount:
                    _materialRequisitionCubit
                        .state
                        .materialRequisitionList
                        .length +
                    1,
                separatorBuilder:
                    (context, index) => verticalSpacing(height: 12),
                itemBuilder: (context, index) {
                  if (index == state.materialRequisitionList.length) {
                    return state.materialRequisitionList.length <
                            state.totalNumberOfRecord
                        ? Padding(
                          padding: const EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        )
                        : const SizedBox.shrink();
                  }
                  var materialRequisition =
                      state.materialRequisitionList[index];
                  final outstandingAmount =
                      (materialRequisition.totalInvoiceAmount -
                          (materialRequisition.paidAmount +
                              materialRequisition.tdsPaidAmount +
                              materialRequisition
                                  .totalInvoiceAdjustmentAmount));
                  return Container(
                    padding: EdgeInsets.all(16),
                    decoration: commonCardDecoration(),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 10,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    GestureDetector(
                                      onTap: () async {
                                        await goRouter.pushNamed(
                                          AppRoutes.viewMaterialRequisition,
                                          queryParameters: {
                                            "materialRequisitionId":
                                                Uri.encodeQueryComponent(
                                                  EncryptionManager.encryptData(
                                                    materialRequisition
                                                        .materialRequisitionId
                                                        .toString(),
                                                  ),
                                                ),
                                            "projectId":
                                                Uri.encodeQueryComponent(
                                                  EncryptionManager.encryptData(
                                                    materialRequisition
                                                        .projectId
                                                        .toString(),
                                                  ),
                                                ),
                                            "uniquekey":
                                                Uri.encodeQueryComponent(
                                                  EncryptionManager.encryptData(
                                                    materialRequisition
                                                        .uniquekey,
                                                  ),
                                                ),
                                          },
                                        );
                                        await resetViewState();
                                      },
                                      child: Text(
                                        materialRequisition.systemGeneratedCode,
                                        style: AppTextStyle.ts14M(
                                          color: AppColor.primary,
                                        ),
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () {
                                        copy(
                                          context: context,
                                          text:
                                              materialRequisition
                                                  .systemGeneratedCode,
                                        );
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.all(5),
                                        child: Icon(
                                          Icons.copy,
                                          size: 16,
                                          color: AppColor.grey,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                materialRequisitionStatusWidget(
                                  materialRequisition.materialRequisitionStatus,
                                ),
                              ],
                            ),
                            Row(
                              spacing: 10,
                              children: [
                                CustomIconButton.edit(
                                  isDisabled:
                                      !_routeAuthorizationModel.isAction ||
                                      materialRequisition.approvalStatus
                                              .toUpperCase() !=
                                          'PENDING',
                                  onPressed: () async {
                                    await _materialRequisitionCubit
                                        .clearMaterialList();
                                    await goRouter.pushNamed(
                                      AppRoutes.addMaterialRequisition,
                                      queryParameters: {
                                        "materialRequisition":
                                            Uri.encodeQueryComponent(
                                              EncryptionManager.encryptData(
                                                jsonEncode(
                                                  materialRequisition.toJson(),
                                                ),
                                              ),
                                            ),
                                        'index': index.toString(),
                                      },
                                    );
                                  },
                                ),
                                CustomIconButton.delete(
                                  isDisabled:
                                      !_routeAuthorizationModel.isAction ||
                                      materialRequisition.approvalStatus
                                              .toUpperCase() !=
                                          'PENDING',
                                  onPressed: () {
                                    _showPopupToDeleteMaterialRequisition(
                                      context: context,
                                      index: index,
                                      materialRequisitionModel:
                                          materialRequisition,
                                    );
                                  },
                                ),
                                CustomIconButton(
                                  onPressed: () async {
                                    await goRouter.pushNamed(
                                      AppRoutes.materialRequisitionSummary,
                                      queryParameters: {
                                        "materialRequisition":
                                            Uri.encodeQueryComponent(
                                              EncryptionManager.encryptData(
                                                jsonEncode(
                                                  materialRequisition.toJson(),
                                                ),
                                              ),
                                            ),
                                      },
                                    );
                                    await _materialRequisitionCubit
                                        .clearSummary();
                                  },
                                  icon: Icon(
                                    LucideIcons.listChecks,
                                    size: 16,
                                    color: AppColor.primary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 4,
                          children: [
                            Text(
                              materialRequisition.projectName,
                              style: AppTextStyle.ts14SB(),
                            ),
                            vendorNameTile(
                              vendorName: materialRequisition.companyName,
                            ),
                          ],
                        ),
                        infoCard(
                          bgColor: AppColor.lightGreyBackground,
                          borderColor: AppColor.grey2,
                          margin: EdgeInsets.zero,
                          [
                            {
                              'title': 'Department',
                              'value': materialRequisition.department,
                            },
                            {
                              'title': 'Type',
                              'value':
                                  materialRequisition.materialRequisitionType,
                            },
                          ],
                        ),
                        infoCard(
                          margin: EdgeInsets.only(top: 5),
                          bgColor: AppColor.lightGreyBackground,
                          borderColor: AppColor.grey2,
                          [
                            {
                              'title': 'Total PO Amount',
                              'value':
                                  materialRequisition.totalPoAmount
                                      .toIndianCurrency(),
                              'widget': Text(
                                materialRequisition.totalPoAmount
                                    .toIndianCurrency(),
                                style: AppTextStyle.ts14SB(
                                  color: AppColor.darkGreen50,
                                ),
                              ),
                            },
                            {
                              'title': 'Total Invoice Amount',
                              'value':
                                  materialRequisition.totalInvoiceAmount
                                      .toIndianCurrency(),
                            },
                            {
                              'title': 'Paid Amount',
                              'value':
                                  materialRequisition.paidAmount
                                      .toIndianCurrency(),
                            },
                            {
                              'title': 'Outstanding Amount',
                              'value': outstandingAmount.toIndianCurrency(),
                            },
                          ],
                        ),
                        buildRowTitleValue(
                          title: "Total Invoices",
                          value: materialRequisition.totalInvoice.addCommas(),
                          fixesWidth: 110,
                          customValueWidget: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IntrinsicWidth(
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColor.lightOrangeBg.withValues(
                                      alpha: 0.5,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: AppColor.rustOrange,
                                    ),
                                  ),
                                  child: Text(
                                    materialRequisition.totalInvoice
                                        .addCommas(),
                                    style: AppTextStyle.ts12SB(
                                      color: AppColor.rustOrange,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Divider(height: 1, color: AppColor.lightGrey),
                        buildColumnTitleValue(
                          title: "MR Approval Status",
                          value: "",
                          removeExpanded: true,
                          customValueWidget: ApproveRejectWidget(
                            actionTitle: materialRequisition.approvalStatus,
                            showApproval: materialRequisition.isApproval,
                            popupTitle:
                                "${materialRequisition.systemGeneratedCode} > ${materialRequisition.projectName} > ${materialRequisition.createdBy}",
                            onApprove: (val) async {
                              final isSuccess = await _utilsCubit
                                  .updateModulesWorkflowApproval(
                                    context: context,
                                    moduleName: 'MATERIAL REQUISITION APPROVAL',
                                    id:
                                        materialRequisition
                                            .materialRequisitionId,
                                    projectId: materialRequisition.projectId,
                                    isApproved: true,
                                    remark: val.trim(),
                                  );
                              if (context.mounted && isSuccess) {
                                _materialRequisitionCubit
                                    .getMaterialRequisitionList(context, 1);
                              }
                            },
                            onReject: (val) async {
                              final isSuccess = await _utilsCubit
                                  .updateModulesWorkflowApproval(
                                    context: context,
                                    moduleName: 'MATERIAL REQUISITION APPROVAL',
                                    id:
                                        materialRequisition
                                            .materialRequisitionId,
                                    projectId: materialRequisition.projectId,
                                    isApproved: false,
                                    remark: val.trim(),
                                  );
                              if (context.mounted && isSuccess) {
                                _materialRequisitionCubit
                                    .getMaterialRequisitionList(context, 1);
                              }
                            },
                            onThirdTap: () async {
                              final approvalLogHistoryList = await _utilsCubit
                                  .getApprovalLogHistory(
                                    context: context,
                                    moduleName: 'MATERIAL REQUISITION APPROVAL',
                                    id:
                                        materialRequisition
                                            .materialRequisitionId,
                                    projectId: materialRequisition.projectId,
                                  );
                              if (context.mounted) {
                                goRouter.pushNamed(
                                  AppRoutes.approvalLogHistory,
                                  queryParameters: {
                                    "subTitle": Uri.encodeComponent(
                                      EncryptionManager.encryptData(
                                        "${materialRequisition.systemGeneratedCode} > ${materialRequisition.projectName} > ${materialRequisition.createdBy}",
                                      ),
                                    ),
                                    "title": Uri.encodeComponent(
                                      EncryptionManager.encryptData(
                                        "Material Requisition Log History",
                                      ),
                                    ),
                                    "approvalList": Uri.encodeComponent(
                                      EncryptionManager.encryptData(
                                        jsonEncode(
                                          approvalLogHistoryList
                                              .map((e) => e.toJson())
                                              .toList(),
                                        ),
                                      ),
                                    ),
                                  },
                                );
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
