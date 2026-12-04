import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:k3h_erp_app/core/models/project.model.dart';
import 'package:k3h_erp_app/core/route_authorization.dart';
import 'package:k3h_erp_app/features/crm/crm_report/client_loan_report/presentation/cubit/client_loan_report_cubit.dart';
import 'package:k3h_erp_app/routes/app_routes.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/dialog_helper.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/utils/functions/utility_function.dart';
import 'package:k3h_erp_app/utils/static/static_dropdown_data.dart';
import 'package:k3h_erp_app/widgets/app_bar/custom_app_bar.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';
import 'package:k3h_erp_app/widgets/dropdown/custom_dropdown.dart';
import 'package:k3h_erp_app/widgets/status/status.dart';
import 'package:k3h_erp_app/widgets/text_field/custom_text_field.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';

class ClientLoanReportScreen extends StatefulWidget {
  const ClientLoanReportScreen({super.key});

  @override
  State<ClientLoanReportScreen> createState() => _ClientLoanReportScreenState();
}

class _ClientLoanReportScreenState extends State<ClientLoanReportScreen> {
  // CUBIT
  late ClientLoanReportCubit _clientLoanReportCubit;
  // TEXT EDITORS
  late TextEditingController _searchC,
      _filterByApplicantNameC,
      _filterByApplicantMobileNumberC,
      _filterBuildingNumberC,
      _filterWingC,
      _filterFloorC,
      _filterUnitNumberC,
      _filterAgreementValueC;

  late AuthorizationModel _routeAuthorizationModel;

  // FILTER COUNT
  final ValueNotifier<int> _filterCount = ValueNotifier(0);

  final ValueNotifier<Map<String, dynamic>?> _selectedStatus = ValueNotifier(
    null,
  );

  late ValueNotifier<ProjectModel> _selectedProjectNotifier;

  @override
  void initState() {
    super.initState();
    _clientLoanReportCubit = context.read<ClientLoanReportCubit>();
    _initializeControllers();
    _routeAuthorizationModel =
        Authorization.routeAuthorizationMap[AppRoutes.clientLoanReport] ??
        AuthorizationModel();
    _selectedProjectNotifier = ValueNotifier<ProjectModel>(getProject());
    _clientLoanReportCubit.getClientLoanReportList(
      context,
      pageNumber: 1,
      projectId: _selectedProjectNotifier.value.projectId,
    );
  }

  @override
  void dispose() {
    _searchC.dispose();
    _filterByApplicantNameC.dispose();
    _filterByApplicantMobileNumberC.dispose();
    _filterBuildingNumberC.dispose();
    _filterWingC.dispose();
    _filterFloorC.dispose();
    _filterUnitNumberC.dispose();
    _filterAgreementValueC.dispose();
    _filterCount.dispose();
    _selectedStatus.dispose();
    _selectedProjectNotifier.dispose();
    super.dispose();
  }

  void _initializeControllers() {
    _searchC = TextEditingController();
    _filterByApplicantNameC = TextEditingController();
    _filterByApplicantMobileNumberC = TextEditingController();
    _filterBuildingNumberC = TextEditingController();
    _filterWingC = TextEditingController();
    _filterFloorC = TextEditingController();
    _filterUnitNumberC = TextEditingController();
    _filterAgreementValueC = TextEditingController();
  }

  Future<void> _showBottomSheetToFilterClientLoanReport(
    BuildContext context,
  ) async {
    final state = _clientLoanReportCubit.state;
    final int agreementValue =
        _filterAgreementValueC.text.trim().isEmpty
            ? 0
            : int.tryParse(_filterAgreementValueC.text.trim()) ?? 0;
    String? selectedDirection =
        state.currentSortColumn == "Applicant Name"
            ? state.currentSortDirection
            : null;

    _searchC.text = state.searchText;
    _filterByApplicantNameC.text = state.searchText;
    _filterByApplicantMobileNumberC.text = state.filterByApplicantMobileNumber;
    _filterBuildingNumberC.text = state.filterBuildingNumberC;
    _filterWingC.text = state.filterWing;
    _filterFloorC.text = state.filterFloor;
    _filterUnitNumberC.text = state.filterUnitNumber;
    final String initialName = _searchC.text;
    final String initialEmployeeName = _filterByApplicantNameC.text;
    final String initialApplicantMobileNumber =
        _filterByApplicantMobileNumberC.text;
    final String initialBuildingNumber = _filterBuildingNumberC.text;
    final String initialWing = _filterWingC.text;
    final String initialFloor = _filterFloorC.text;
    final String initialUnitNumber = _filterUnitNumberC.text;
    final initialAgreementValue = state.filterAgreementValue;
    final initialStatus = state.filterStatus;
    final String? initialDirection = selectedDirection;
    _filterAgreementValueC.text =
        agreementValue > 0 ? agreementValue.toString() : "";

    if (initialStatus.isNotEmpty) {
      _selectedStatus.value = callStatus.firstWhere(
        (e) => e['DisplayName'] == initialStatus,
        orElse: () => callStatus.first,
      );
    }
    bool manualClose = false;
    final ValueNotifier<bool> applyEnabled = ValueNotifier<bool>(false);
    bool applied = false;

    void updateApplyState(StateSetter innerState) {
      final int currentAgreementValue =
          int.tryParse(_filterAgreementValueC.text.trim()) ?? 0;
      final currentStatus = _selectedStatus.value?['DisplayName'] ?? '';
      innerState(() {
        manualClose =
            (_searchC.text.trim() != initialEmployeeName) ||
            (_filterByApplicantNameC.text.trim() != initialName) ||
            (selectedDirection != initialDirection) ||
            (_filterByApplicantMobileNumberC.text.trim() !=
                initialApplicantMobileNumber) ||
            (_filterBuildingNumberC.text.trim() != initialBuildingNumber) ||
            (_filterWingC.text.trim() != initialWing) ||
            (_filterFloorC.text.trim() != initialFloor) ||
            (_filterUnitNumberC.text.trim() != initialUnitNumber) ||
            (currentAgreementValue != initialAgreementValue) ||
            (currentStatus != initialStatus);
        applyEnabled.value = manualClose;
      });
    }

    DialogHelper.showCustomFilterBottomSheet(
      context,
      title: "Filter - Client Loan Report",
      contentWidget: StatefulBuilder(
        builder: (context, innerState) {
          void selectDirection(String direction) {
            innerState(() {
              selectedDirection = direction;
            });
            updateApplyState(innerState);
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.only(right: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Sort By Applicant Name", style: AppTextStyle.ts14M()),
                verticalSpacing(),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => selectDirection("ASC"),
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
                      onTap: () => selectDirection("DESC"),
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
                  title: "Applicant Name",
                  hint: "Enter Applicant Name",
                  textController: _searchC,
                  onChangeFunction: (_) => updateApplyState(innerState),
                ),
                CustomTextField(
                  title: "Applicant Mobile Number",
                  hint: "Enter Applicant Mobile Number",
                  textController: _filterByApplicantMobileNumberC,
                  onChangeFunction: (_) => updateApplyState(innerState),
                ),
                CustomTextField(
                  title: "Building Number",
                  hint: "Enter Building Number",
                  textController: _filterBuildingNumberC,
                  onChangeFunction: (_) => updateApplyState(innerState),
                ),
                CustomTextField(
                  title: "Wing",
                  hint: "Enter Wing",
                  textController: _filterWingC,
                  onChangeFunction: (_) => updateApplyState(innerState),
                ),
                CustomTextField(
                  title: "Floor",
                  hint: "Enter Floor",
                  textController: _filterFloorC,
                  onChangeFunction: (_) => updateApplyState(innerState),
                ),
                CustomTextField(
                  title: "Unit Number",
                  hint: "Enter Unit Number",
                  textController: _filterUnitNumberC,
                  onChangeFunction: (_) => updateApplyState(innerState),
                ),
                CustomTextField(
                  title: "Unit Number",
                  hint: "Enter Unit Number",
                  textController: _filterUnitNumberC,
                  onChangeFunction: (_) => updateApplyState(innerState),
                ),
                CustomTextField(
                  title: "Agreement Value",
                  hint: "Enter Agreement Value",
                  textController: _filterAgreementValueC,
                  onChangeFunction: (_) => updateApplyState(innerState),
                ),
                ValueListenableBuilder(
                  valueListenable: _selectedStatus,
                  builder: (context, value, child) {
                    return CustomDropDownWidget(
                      title: "Status",
                      hintText: "Select Status",
                      initialValue: value,
                      dataList: clientLoanReportStatus,
                      onSelected: (value) {
                        _selectedStatus.value = value;
                        updateApplyState(innerState);
                      },
                      onValueClear: () {
                        _selectedStatus.value = null;
                        updateApplyState(innerState);
                      },
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),

      onClear: () {
        _searchC.clear();
        _filterByApplicantNameC.clear();
        _filterByApplicantMobileNumberC.clear();
        _filterBuildingNumberC.clear();
        _filterWingC.clear();
        _filterFloorC.clear();
        _filterUnitNumberC.clear();
        _filterAgreementValueC.clear();
        _selectedStatus.value = null;
        _clientLoanReportCubit.applyDarAllocationFilterAndSort(
          context: context,
          isClear: true,
        );
      },

      onApply: () {
        applied = true;
        _clientLoanReportCubit.applyDarAllocationFilterAndSort(
          context: context,
          applicantName: _searchC.text.trim(),
          applicantMobileNumber: _filterByApplicantMobileNumberC.text.trim(),
          buildingNumber: _filterBuildingNumberC.text.trim(),
          wing: _filterWingC.text.trim(),
          floor: _filterFloorC.text.trim(),
          unitNumber: _filterUnitNumberC.text.trim(),
          agreementValue: agreementValue,
          filterStatus: _selectedStatus.value?["DisplayName"] ?? "",
          sortColumn: selectedDirection != null ? "Applicant Name" : null,
          sortDirection: selectedDirection,
        );
      },

      isApplyEnabled: applyEnabled.value,
      applyEnabledNotifier: applyEnabled,
    );

    // IF BOTTOM SHEET CLOSE WITHOUT APPLYING
    if (!applied && manualClose) {
      _filterByApplicantNameC.clear();
      _filterByApplicantMobileNumberC.clear();
      _filterBuildingNumberC.clear();
      _filterWingC.clear();
      _filterFloorC.clear();
      _filterUnitNumberC.clear();
      _filterAgreementValueC.clear();
      _selectedStatus.value = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ClientLoanReportCubit, ClientLoanReportState>(
      listener: (context, state) {
        _filterCount.value = _clientLoanReportCubit
            .updateDarAllocationFilterCount(state);
      },
      child: Scaffold(
        appBar: CustomAppBar(
          screenTitle: "Client Loan Report",
          authorization: _routeAuthorizationModel,
          onProjectChangeCallback: (value) {
            _selectedProjectNotifier.value = value;
            _searchC.clear();
            _filterByApplicantNameC.clear();
            _clientLoanReportCubit.resetAndFetchForProject(
              context,
              _selectedProjectNotifier.value.projectId,
            );
            _clientLoanReportCubit.getClientLoanReportList(
              context,
              projectId: _selectedProjectNotifier.value.projectId,
              pageNumber: 1,
            );
          },
          searchHintText: "Search By Applicant Name",
          onSearchSubmit: (value) {
            _clientLoanReportCubit.searchClientLoanReport(
              context,
              value,
              _selectedProjectNotifier.value.projectId,
            );
          },
          textController: _searchC,
          onExportCallback: (value) {
            _clientLoanReportCubit.exportExcelPdf(context, value);
          },
          isFilterOn: true,
          onFilterTap: () {
            _showBottomSheetToFilterClientLoanReport(context);
          },
          filterCountNotifier: _filterCount,
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ValueListenableBuilder(
              valueListenable: _selectedProjectNotifier,
              builder: (context, value, child) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: showSiteSelectedWidget(),
                );
              },
            ),
            Expanded(
              child: BlocBuilder<ClientLoanReportCubit, ClientLoanReportState>(
                builder: (context, state) {
                  if (state.isLoading == true &&
                      (state.clientLoanReportList).isEmpty) {
                    return Center(child: loader());
                  }
                  if (state.clientLoanReportList.isEmpty) {
                    return Center(
                      child: noDataWidget(
                        message: "No Client Loan Report Found",
                      ),
                    );
                  }
                  return ListView.builder(
                    itemCount: state.clientLoanReportList.length,
                    padding: EdgeInsets.all(20.sp),
                    itemBuilder: (context, index) {
                      final clienLoanReport = state.clientLoanReportList[index];
                      return Container(
                        margin: EdgeInsets.only(bottom: 20.sp),
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.sp,
                          vertical: 16.sp,
                        ),
                        decoration: BoxDecoration(
                          border: Border(
                            left: BorderSide(
                              width: 4.sp,
                              color: AppColor.primary,
                            ),
                          ),
                          borderRadius: BorderRadius.circular(8.sp),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    clienLoanReport.applicantName,
                                    style: AppTextStyle.ts16M(
                                      color: AppColor.darkBlue900,
                                    ),
                                  ),
                                ),
                                clientLoanReportStatusWidget(
                                  clienLoanReport.bankStatusClosedActive,
                                ),
                              ],
                            ),
                            verticalSpacing(height: 12.sp),
                            Divider(color: AppColor.dividerColor),
                            verticalSpacing(height: 12.sp),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: EdgeInsets.all(10.sp),
                                    decoration: BoxDecoration(
                                      color: AppColor.lightBlue.withValues(
                                        alpha: 0.60,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        12.sp,
                                      ),
                                      border: Border.all(
                                        width: 1.sp,
                                        color: AppColor.primary.withValues(
                                          alpha: 0.20,
                                        ),
                                      ),
                                    ),
                                    child: buildColumnTitleValue(
                                      title: "Sanction Amount",
                                      value:
                                          clienLoanReport.loanSanctionAmount
                                              .toIndianCurrency(),
                                      removeExpanded: true,
                                      titleTextStyle: AppTextStyle.ts12SB(
                                        color: AppColor.primary,
                                      ),
                                      valueTextStyle: AppTextStyle.ts14SB(
                                        color: AppColor.primary,
                                      ),
                                    ),
                                  ),
                                ),
                                horizontalSpacing(),
                                Expanded(
                                  child: Container(
                                    padding: EdgeInsets.all(10.sp),
                                    decoration: BoxDecoration(
                                      color: Color(0xffF8FAFC),
                                      borderRadius: BorderRadius.circular(
                                        12.sp,
                                      ),
                                      border: Border.all(
                                        width: 1.sp,
                                        color: AppColor.dividerColor.withValues(
                                          alpha: 0.80,
                                        ),
                                      ),
                                    ),
                                    child: buildColumnTitleValue(
                                      title: "Sanction Date",
                                      value: formatDateTimeAsDDMMMYYYY(
                                        clienLoanReport.loanSanctionDate,
                                      ),
                                      removeExpanded: true,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            verticalSpacing(height: 12.sp),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: EdgeInsets.all(10.sp),
                                    decoration: BoxDecoration(
                                      color: Color(0xffF8FAFC),
                                      borderRadius: BorderRadius.circular(
                                        12.sp,
                                      ),
                                      border: Border.all(
                                        width: 1.sp,
                                        color: AppColor.dividerColor.withValues(
                                          alpha: 0.80,
                                        ),
                                      ),
                                    ),
                                    child: buildColumnTitleValue(
                                      title: "Agreement Value",
                                      value:
                                          clienLoanReport.agreementValue
                                              .toIndianCurrency(),
                                      removeExpanded: true,
                                    ),
                                  ),
                                ),
                                horizontalSpacing(),
                                Expanded(
                                  child: Container(
                                    padding: EdgeInsets.all(10.sp),
                                    decoration: BoxDecoration(
                                      color: Color(0xffF8FAFC),
                                      borderRadius: BorderRadius.circular(
                                        12.sp,
                                      ),
                                      border: Border.all(
                                        width: 1.sp,
                                        color: AppColor.dividerColor.withValues(
                                          alpha: 0.80,
                                        ),
                                      ),
                                    ),
                                    child: buildColumnTitleValue(
                                      title: "Applicant Mobile No.",
                                      value:
                                          "${clienLoanReport.applicantMobileNumberCountryCode} ${clienLoanReport.applicantMobileNumber}",
                                      removeExpanded: true,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            verticalSpacing(height: 12.sp),
                            Divider(color: AppColor.dividerColor),
                            Theme(
                              data: Theme.of(
                                context,
                              ).copyWith(dividerColor: Colors.transparent),
                              child: ExpansionTile(
                                tilePadding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                iconColor: AppColor.primary,
                                collapsedIconColor: AppColor.primary,
                                title: Text(
                                  "View Details",
                                  style: AppTextStyle.ts12M(
                                    color: AppColor.primary,
                                  ),
                                ),
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        margin: EdgeInsets.only(bottom: 16.sp),
                                        padding: EdgeInsets.all(12.sp),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            8.sp,
                                          ),
                                          border: Border.all(
                                            width: 0.5.sp,
                                            color: Color(0xff94A3B8),
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "Unit Number & Property Details",
                                              style: AppTextStyle.ts14M(
                                                color: AppColor.darkBlue900,
                                              ),
                                            ),
                                            Divider(
                                              color: AppColor.dividerColor,
                                            ),
                                            verticalSpacing(height: 12.sp),
                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                buildColumnTitleValue(
                                                  title: "Building Number",
                                                  value:
                                                      clienLoanReport
                                                          .buildingNumber,
                                                ),
                                                horizontalSpacing(),
                                                buildColumnTitleValue(
                                                  title: "Wing",
                                                  value:
                                                      clienLoanReport
                                                              .wing
                                                              .isEmpty
                                                          ? "-"
                                                          : clienLoanReport
                                                              .wing,
                                                ),
                                              ],
                                            ),
                                            verticalSpacing(height: 9.sp),
                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                buildColumnTitleValue(
                                                  title: "Floor",
                                                  value: clienLoanReport.floor,
                                                ),
                                                horizontalSpacing(),
                                                buildColumnTitleValue(
                                                  title: "Unit Number",
                                                  value: clienLoanReport.flat,
                                                ),
                                              ],
                                            ),
                                            verticalSpacing(height: 9.sp),
                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                buildColumnTitleValue(
                                                  title: "RERA Carpet Area",
                                                  value:
                                                      "${clienLoanReport.reraCarpetAreaSqFt.toString()} SqFt",
                                                ),
                                                horizontalSpacing(),
                                                buildColumnTitleValue(
                                                  title: "Configuration",
                                                  value: "",
                                                  customValueWidget: Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                          vertical: 2.sp,
                                                          horizontal: 8.sp,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: Color(0xffF1F5F9),
                                                      border: Border.all(
                                                        width: 1.sp,
                                                        color: Color(
                                                          0xffE2E8F0,
                                                        ),
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            6.sp,
                                                          ),
                                                    ),
                                                    child: Text(
                                                      clienLoanReport
                                                              .flatConfiguration
                                                              .isEmpty
                                                          ? "-"
                                                          : clienLoanReport
                                                              .flatConfiguration,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            verticalSpacing(height: 9.sp),
                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                buildColumnTitleValue(
                                                  title: "Unit Type",
                                                  value:
                                                      clienLoanReport.flatType,
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: EdgeInsets.all(12.sp),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            8.sp,
                                          ),
                                          border: Border.all(
                                            width: 0.5.sp,
                                            color: Color(0xff94A3B8),
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "Bank Loan Details",
                                              style: AppTextStyle.ts14M(
                                                color: AppColor.darkBlue900,
                                              ),
                                            ),
                                            Divider(
                                              color: AppColor.dividerColor,
                                            ),
                                            verticalSpacing(height: 12.sp),
                                            buildColumnTitleValue(
                                              title: "Bank Name",
                                              value: clienLoanReport.bankName,
                                              removeExpanded: true,
                                            ),
                                            verticalSpacing(height: 9.sp),
                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                buildColumnTitleValue(
                                                  title: "Account No.",
                                                  value:
                                                      clienLoanReport
                                                          .loanAccountNumber,
                                                  customValueWidget: Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                          vertical: 2.sp,
                                                          horizontal: 8.sp,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: Color(0xffF1F5F9),
                                                      border: Border.all(
                                                        width: 1.sp,
                                                        color: Color(
                                                          0xffE2E8F0,
                                                        ),
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            6.sp,
                                                          ),
                                                    ),
                                                    child: Text(
                                                      clienLoanReport
                                                          .loanAccountNumber,
                                                    ),
                                                  ),
                                                ),
                                                horizontalSpacing(),
                                                buildColumnTitleValue(
                                                  title: "Branch Name",
                                                  value:
                                                      clienLoanReport
                                                          .bankBranchName,
                                                ),
                                              ],
                                            ),
                                            verticalSpacing(height: 12.sp),
                                            buildColumnTitleValue(
                                              title: "Address",
                                              value: clienLoanReport.address,
                                              removeExpanded: true,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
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
          ],
        ),
      ),
    );
  }
}
