import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:k3h_erp_app/core/encryption_manager.dart';
import 'package:k3h_erp_app/core/route_authorization.dart';
import 'package:k3h_erp_app/core/services/call_monitoring_service.dart';
import 'package:k3h_erp_app/di/app_dependencies.dart';
import 'package:k3h_erp_app/features/pre_sale/customer_info/presentation/cubit/customer_info_cubit.dart';
import 'package:k3h_erp_app/routes/app_routes.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/dialog_helper.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/utils/static/static_dropdown_data.dart';
import 'package:k3h_erp_app/widgets/app_bar/custom_app_bar.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_icon_button.dart';
import 'package:k3h_erp_app/widgets/custom_click_to_contact_widget.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';
import 'package:k3h_erp_app/widgets/custom_date_picker.dart';
import 'package:k3h_erp_app/widgets/dropdown/custom_dropdown.dart';
import 'package:k3h_erp_app/widgets/status/status.dart';
import 'package:k3h_erp_app/widgets/text_field/custom_text_field.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class CustomerInfoScreen extends StatefulWidget {
  const CustomerInfoScreen({super.key});

  @override
  State<CustomerInfoScreen> createState() => _CustomerInfoScreenState();
}

class _CustomerInfoScreenState extends State<CustomerInfoScreen> {
  // CUBIT
  late CustomerInfoCubit _customerInfoCubit;
  // TEXT EDITING CONTROLLERS
  late TextEditingController _searchC,
      _filterByProjectNameC,
      _filterByMobileNumberC,
      _filterByBudgetC,
      _filterRequirementTypeC,
      _channelPartnerMobileC,
      _nationalityC,
      _currentLocationC,
      _customerClassificationC,
      _ethnicityC,
      _salesAdvisorC,
      _sourcingManagerC,
      _accommodationC,
      _followUpDaysC,
      _finalStageC;
  // AUTHORIZATION
  late AuthorizationModel _routeAuthorizationModel;

  late ScrollController scrollController;
  Timer? _debounce;

  final ValueNotifier<int> _filterCount = ValueNotifier(0);
  final ValueNotifier<Map<String, dynamic>?> _selectedSourceNotifier =
      ValueNotifier(null);
  final ValueNotifier<Map<String, dynamic>?> _selectedSubSourceNotifier =
      ValueNotifier(null);
  final ValueNotifier<DateTime?> _startDateNotifier = ValueNotifier(null);
  final ValueNotifier<DateTime?> _endDateNotifier = ValueNotifier(null);

  late CallMonitoringService _callMonitoringService;
  @override
  void initState() {
    _customerInfoCubit = context.read();
    _initialiseControllers();
    _routeAuthorizationModel =
        Authorization.routeAuthorizationMap[AppRoutes.customerInfo]!;
    _onScroll();
    _callMonitoringService = serviceLocator<CallMonitoringService>();
    _initializeCallMonitoring();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _customerInfoCubit.getPreSaleEnquiryList(context, 1);
    });

    super.initState();
  }

  void _initialiseControllers() {
    _searchC = TextEditingController();
    _filterByProjectNameC = TextEditingController();
    _filterByMobileNumberC = TextEditingController();
    _filterByBudgetC = TextEditingController();
    _filterRequirementTypeC = TextEditingController();
    _channelPartnerMobileC = TextEditingController();
    _nationalityC = TextEditingController();
    _currentLocationC = TextEditingController();
    _customerClassificationC = TextEditingController();
    _ethnicityC = TextEditingController();
    _salesAdvisorC = TextEditingController();
    _sourcingManagerC = TextEditingController();
    _accommodationC = TextEditingController();
    _followUpDaysC = TextEditingController();
    _finalStageC = TextEditingController();
  }

  @override
  void dispose() {
    _searchC.dispose();
    _filterByProjectNameC.dispose();
    _filterByMobileNumberC.dispose();
    _filterByBudgetC.dispose();
    _filterRequirementTypeC.dispose();
    _selectedSourceNotifier.dispose();
    _selectedSubSourceNotifier.dispose();
    _channelPartnerMobileC.dispose();
    _nationalityC.dispose();
    _currentLocationC.dispose();
    _customerClassificationC.dispose();
    _ethnicityC.dispose();
    _salesAdvisorC.dispose();
    _sourcingManagerC.dispose();
    _accommodationC.dispose();
    _followUpDaysC.dispose();
    _finalStageC.dispose();
    scrollController.dispose();
    _debounce?.cancel();
    _filterCount.dispose();
    _startDateNotifier.dispose();
    _endDateNotifier.dispose();
    super.dispose();
  }

  void _onScroll() {
    scrollController = ScrollController();
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
              scrollController.position.maxScrollExtent - 100 &&
          !_customerInfoCubit.state.isLoading! &&
          _customerInfoCubit.state.preSaleEnquiryList.length <
              _customerInfoCubit.state.totalNumberOfRecord) {
        // TO HANDLE MULTIPLE TIME API CALLS
        if (_debounce?.isActive ?? false) _debounce?.cancel();
        _debounce = Timer(const Duration(milliseconds: 300), () {
          _customerInfoCubit.getPreSaleEnquiryList(
            context,
            _customerInfoCubit.state.currentPage + 1,
          );
        });
      }
    });
  }

  Future<void> _showBottomSheetToFilterCustomerInfo(
    BuildContext context,
  ) async {
    final state = _customerInfoCubit.state;
    String? selectedDirection =
        state.currentSortColumn == "Full Name"
            ? state.currentSortDirection
            : null;
    _searchC.text = state.searchText;
    _filterByProjectNameC.text = state.filterByProjectNameText;
    _filterByMobileNumberC.text = state.filterByMobileNumberText;
    _filterByBudgetC.text = state.filterByBudgetText;
    _filterRequirementTypeC.text = state.filterByRequirementTypeText;
    _channelPartnerMobileC.text = state.filterChannelPartnerMobile;
    _nationalityC.text = state.filterNationality;
    _currentLocationC.text = state.filterCurrentLocation;
    _customerClassificationC.text = state.filterCustomerClassification;
    _ethnicityC.text = state.filterEthnicity;
    _salesAdvisorC.text = state.filterSalesAdvisor;
    _sourcingManagerC.text = state.filterSourcingManager;
    _accommodationC.text = state.filterAccommodation;
    _followUpDaysC.text = state.filterFollowUpDays;
    _finalStageC.text = state.filterFinalStage;

    // INITIAL DATA
    final DateTime? initialStartDate = state.filterStartDate;
    final DateTime? initialEndDate = state.filterEndDate;

    final String initialName = _searchC.text;
    final String initialProjectName = _filterByProjectNameC.text;
    final String initialMobileNumber = _filterByMobileNumberC.text;
    final String initialBudget = _filterByBudgetC.text;
    final String initialRequirementType = _filterRequirementTypeC.text;
    final String initialChannelPartnerMobile = _channelPartnerMobileC.text;
    final String initialNationality = _nationalityC.text;
    final String initialCurrentLocation = _currentLocationC.text;
    final String initialCustomerClassification = _customerClassificationC.text;
    final String initialEthnicity = _ethnicityC.text;
    final String initialSalesAdvisor = _salesAdvisorC.text;
    final String initialSourcingManager = _sourcingManagerC.text;
    final String initialAccommodation = _accommodationC.text;
    final String initialFollowUpDays = _followUpDaysC.text;
    final String initialFinalStage = _finalStageC.text;
    final initialSource = state.filterSource;
    _startDateNotifier.value = initialStartDate;
    _endDateNotifier.value = initialEndDate;
    final initialSubSource = state.filterSubSource;
    final String? initialDirection = selectedDirection;

    bool manualClose = false;
    final ValueNotifier<bool> applyEnabled = ValueNotifier<bool>(false);
    bool applied = false;

    void updateApplyState(StateSetter innerState) {
      final currentSource =
          (_selectedSourceNotifier.value?['zAttributesId'] == -1)
              ? ''
              : _selectedSourceNotifier.value?['DisplayName'] ?? '';

      final currentSubSource =
          (_selectedSubSourceNotifier.value?['zAttributesId'] == -1)
              ? ''
              : _selectedSubSourceNotifier.value?['DisplayName'] ?? '';
      innerState(() {
        manualClose =
            (_searchC.text.trim() != initialName) ||
            (_filterByProjectNameC.text.trim() != initialProjectName) ||
            (_filterByMobileNumberC.text.trim() != initialMobileNumber) ||
            (_filterByBudgetC.text.trim() != initialBudget) ||
            (_filterRequirementTypeC.text.trim() != initialRequirementType) ||
            (currentSource != initialSource) ||
            (currentSubSource != initialSubSource) ||
            (_channelPartnerMobileC.text.trim() !=
                initialChannelPartnerMobile) ||
            (_nationalityC.text.trim() != initialNationality) ||
            (_currentLocationC.text.trim() != initialCurrentLocation) ||
            (_customerClassificationC.text.trim() !=
                initialCustomerClassification) ||
            (_ethnicityC.text.trim() != initialEthnicity) ||
            (_salesAdvisorC.text.trim() != initialSalesAdvisor) ||
            (_sourcingManagerC.text.trim() != initialSourcingManager) ||
            (_accommodationC.text.trim() != initialAccommodation) ||
            (_followUpDaysC.text.trim() != initialFollowUpDays) ||
            (_finalStageC.text.trim() != initialFinalStage) ||
            (_startDateNotifier.value != initialStartDate) ||
            (_endDateNotifier.value != initialEndDate) ||
            (selectedDirection != initialDirection);
        applyEnabled.value = manualClose;
      });
    }

    DialogHelper.showCustomFilterBottomSheet(
      context,
      title: "Filter - Pre Sale Enquiry",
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
                Text("Sort By Full Name", style: AppTextStyle.ts14M()),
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
                  title: "Project Name",
                  hint: "Enter Project Name",
                  textController: _filterByProjectNameC,
                  onChangeFunction: (_) => updateApplyState(innerState),
                ),
                CustomTextField(
                  title: "Name",
                  hint: "Enter Name",
                  textController: _searchC,
                  onChangeFunction: (_) => updateApplyState(innerState),
                ),
                CustomTextField(
                  title: "Mobile Number",
                  hint: "Enter Mobile Number",
                  textController: _filterByMobileNumberC,
                  onChangeFunction: (_) => updateApplyState(innerState),
                ),
                CustomTextField(
                  title: "Budget",
                  hint: "Enter Budget",
                  textController: _filterByBudgetC,
                  onChangeFunction: (_) => updateApplyState(innerState),
                ),
                CustomTextField(
                  title: "Requirement Type",
                  hint: "Enter Requirement Type",
                  textController: _filterRequirementTypeC,
                  onChangeFunction: (_) => updateApplyState(innerState),
                ),
                ValueListenableBuilder(
                  valueListenable: _selectedSourceNotifier,
                  builder: (context, selectedSource, _) {
                    final bool isChannelPartner =
                        selectedSource?['zAttributesId'] == 1;

                    return Column(
                      children: [
                        CustomDropDownWidget(
                          title: 'Source',
                          hintText: 'Select Source',
                          initialValue: selectedSource,
                          dataList: sourceTypeList,
                          onSelected: (v) {
                            _selectedSourceNotifier.value = v;
                            updateApplyState(innerState);
                          },
                          onValueClear: () {
                            _selectedSourceNotifier.value = null;
                            updateApplyState(innerState);
                          },
                        ),

                        if ((selectedSource != null))
                          ValueListenableBuilder(
                            valueListenable: _selectedSubSourceNotifier,
                            builder: (context, selectedSubSource, _) {
                              return CustomDropDownWidget(
                                title: "Sub Source",
                                initialValue: selectedSubSource,
                                dataList:
                                    isChannelPartner
                                        ? channelPartnerActivityList
                                        : directWalkingSubSourceList,
                                onSelected: (v) {
                                  _selectedSubSourceNotifier.value = v;
                                  updateApplyState(innerState);
                                },
                                onValueClear: () {
                                  _selectedSubSourceNotifier.value = null;
                                  updateApplyState(innerState);
                                },
                              );
                            },
                          ),
                      ],
                    );
                  },
                ),
                CustomTextField(
                  textController: _channelPartnerMobileC,
                  title: "Channel Partner Mobile",
                  hint: "Enter Channel Partner Mobile",
                  keyboardType: TextInputType.phone,
                  onChangeFunction: (_) => updateApplyState(innerState),
                ),

                CustomTextField(
                  textController: _nationalityC,
                  title: "Nationality",
                  hint: "Enter Nationality",
                  onChangeFunction: (_) => updateApplyState(innerState),
                ),

                CustomTextField(
                  textController: _currentLocationC,
                  title: "Current Location",
                  hint: "Enter Current Location",
                  onChangeFunction: (_) => updateApplyState(innerState),
                ),

                CustomTextField(
                  textController: _customerClassificationC,
                  title: "Customer Classification",
                  hint: "Enter Classification",
                  onChangeFunction: (_) => updateApplyState(innerState),
                ),

                CustomTextField(
                  textController: _ethnicityC,
                  title: "Ethnicity",
                  hint: "Enter Ethnicity",
                  onChangeFunction: (_) => updateApplyState(innerState),
                ),

                CustomTextField(
                  textController: _salesAdvisorC,
                  title: "Sales Advisor",
                  hint: "Enter Sales Advisor",
                  onChangeFunction: (_) => updateApplyState(innerState),
                ),

                CustomTextField(
                  textController: _sourcingManagerC,
                  title: "Sourcing Manager",
                  hint: "Enter Sourcing Manager",
                  onChangeFunction: (_) => updateApplyState(innerState),
                ),
                Row(
                  children: [
                    Expanded(
                      child: ValueListenableBuilder<DateTime?>(
                        valueListenable: _startDateNotifier,
                        builder: (context, startDate, _) {
                          return CustomDatePicker(
                            title: "From Date",
                            initialDate: startDate,
                            setValue: (value) {
                              _startDateNotifier.value = value;
                              updateApplyState(innerState);
                            },
                            validator: (_) => null,
                          );
                        },
                      ),
                    ),

                    horizontalSpacing(),

                    Expanded(
                      child: ValueListenableBuilder<DateTime?>(
                        valueListenable: _endDateNotifier,
                        builder: (context, endDate, _) {
                          return CustomDatePicker(
                            title: "To Date",
                            initialDate: endDate,
                            setValue: (value) {
                              _endDateNotifier.value = value;
                              updateApplyState(innerState);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),

                CustomTextField(
                  textController: _accommodationC,
                  title: "Accommodation",
                  hint: "Enter Accommodation",
                  onChangeFunction: (_) => updateApplyState(innerState),
                ),

                CustomTextField(
                  textController: _followUpDaysC,
                  title: "Follow Up Days",
                  hint: "Enter Follow Up Days",
                  onChangeFunction: (_) => updateApplyState(innerState),
                ),

                CustomTextField(
                  textController: _finalStageC,
                  title: "Final Stage",
                  hint: "Enter Final Stage",
                  onChangeFunction: (_) => updateApplyState(innerState),
                ),
              ],
            ),
          );
        },
      ),

      onClear: () {
        _searchC.clear();
        _filterByProjectNameC.clear();
        _filterByMobileNumberC.clear();
        _filterByBudgetC.clear();
        _filterRequirementTypeC.clear();
        _selectedSourceNotifier.value = null;
        _selectedSubSourceNotifier.value = null;
        _channelPartnerMobileC.clear();
        _nationalityC.clear();
        _currentLocationC.clear();
        _customerClassificationC.clear();
        _ethnicityC.clear();
        _salesAdvisorC.clear();
        _sourcingManagerC.clear();
        _accommodationC.clear();
        _followUpDaysC.clear();
        _finalStageC.clear();
        _startDateNotifier.value = null;
        _endDateNotifier.value = null;
        _customerInfoCubit.applyCustomerInfoFilterAndSort(
          context: context,
          isClear: true,
        );
      },

      onApply: () {
        applied = true;

        _customerInfoCubit.applyCustomerInfoFilterAndSort(
          context: context,
          employeeName: _searchC.text.trim(),
          projectName: _filterByProjectNameC.text.trim(),
          mobileNumber: _filterByMobileNumberC.text.trim(),
          budget: _filterByBudgetC.text.trim(),
          requirementType: _filterRequirementTypeC.text.trim(),
          filterSource:
              (_selectedSourceNotifier.value != null &&
                      _selectedSourceNotifier.value!['zAttributesId'] != -1)
                  ? _selectedSourceNotifier.value!['DisplayName']
                  : '',
          filterSubSource:
              (_selectedSubSourceNotifier.value != null &&
                      _selectedSubSourceNotifier.value!['zAttributesId'] != -1)
                  ? _selectedSubSourceNotifier.value!['DisplayName']
                  : '',
          filterChannelPartnerMobile: _channelPartnerMobileC.text.trim(),
          filterNationality: _nationalityC.text.trim(),
          filterCurrentLocation: _currentLocationC.text.trim(),
          filterCustomerClassification: _customerClassificationC.text.trim(),
          filterEthnicity: _ethnicityC.text.trim(),
          filterSalesAdvisor: _salesAdvisorC.text.trim(),
          filterSourcingManager: _sourcingManagerC.text.trim(),
          filterAccommodation: _accommodationC.text.trim(),
          filterFollowUpDays: _followUpDaysC.text.trim(),
          filterFinalStage: _finalStageC.text.trim(),
          filterStartDate: _startDateNotifier.value,
          filterEndDate: _endDateNotifier.value,
          sortColumn: selectedDirection != null ? "Full Name" : null,
          sortDirection: selectedDirection,
        );
      },

      isApplyEnabled: applyEnabled.value,
      applyEnabledNotifier: applyEnabled,
    );

    // IF BOTTOM SHEET CLOSE WITHOUT APPLYING
    if (!applied && manualClose) {
      _filterByProjectNameC.clear();
      _filterByMobileNumberC.clear();
      _filterByBudgetC.clear();
      _filterRequirementTypeC.clear();
      _selectedSourceNotifier.value = null;
      _selectedSubSourceNotifier.value = null;
      _nationalityC.clear();
      _currentLocationC.clear();
      _customerClassificationC.clear();
      _ethnicityC.clear();
      _salesAdvisorC.clear();
      _sourcingManagerC.clear();
      _accommodationC.clear();
      _followUpDaysC.clear();
      _finalStageC.clear();
      _startDateNotifier.value = null;
      _endDateNotifier.value = null;
    }
  }

  Future<void> _initializeCallMonitoring() async {
    final granted = await _callMonitoringService.ensurePhonePermission();

    if (granted) {
      debugPrint('Call monitoring initialized successfully');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CustomerInfoCubit, CustomerInfoState>(
      listener: (context, state) {
        _filterCount.value = _customerInfoCubit.updateCustomerInfoFilterCount(
          state,
        );
      },
      child: Scaffold(
        appBar: CustomAppBar(
          screenTitle: "Customer Info",
          authorization: _routeAuthorizationModel,
          searchHintText: "Search By Name",
          textController: _searchC,
          onSearchSubmit: (value) {
            _customerInfoCubit.searchPreSaleEnquiry(context, value);
          },
          onAddCallback: () {
            goRouter.pushNamed(AppRoutes.addCustomerInfo);
          },
          onExportCallback: (value) {
            _customerInfoCubit.exportExcelPdf(context, value);
          },
          isFilterOn: true,
          onFilterTap: () {
            _showBottomSheetToFilterCustomerInfo(context);
          },
          filterCountNotifier: _filterCount,
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            _searchC.clear();
            _customerInfoCubit.searchPreSaleEnquiry(context, "");
          },
          child: BlocBuilder<CustomerInfoCubit, CustomerInfoState>(
            builder: (context, state) {
              if (state.isLoading == true && state.preSaleEnquiryList.isEmpty) {
                return Center(child: loader());
              }
              if (state.preSaleEnquiryList.isEmpty) {
                return Center(
                  child: noDataWidget(
                    message: "No Pre Sale Enquiry Data Found",
                  ),
                );
              }
              return ListView.builder(
                controller: scrollController,
                itemCount: state.preSaleEnquiryList.length + 1,
                shrinkWrap: true,
                physics: AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: 16.sp,
                  vertical: 10.sp,
                ),
                itemBuilder: (context, index) {
                  if (index == state.preSaleEnquiryList.length) {
                    return state.preSaleEnquiryList.length <
                            state.totalNumberOfRecord
                        ? Padding(
                          padding: const EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        )
                        : const SizedBox.shrink();
                  }
                  final preSaleEnquiry = state.preSaleEnquiryList[index];
                  final isSendDisable =
                      preSaleEnquiry.salesAdvisor.isEmpty &&
                      preSaleEnquiry.sourcingManager.isEmpty;
                  return Container(
                    margin: EdgeInsets.only(bottom: 10.sp),
                    padding: EdgeInsets.all(12.sp),
                    decoration: commonCardDecoration(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  goRouter.pushNamed(
                                    AppRoutes.viewCustomerInfo,
                                    queryParameters: {
                                      "preSaleEnquiryId":
                                          Uri.encodeQueryComponent(
                                            EncryptionManager.encryptData(
                                              preSaleEnquiry.preSaleEnquiryId
                                                  .toString(),
                                            ),
                                          ),
                                    },
                                  );
                                },
                                child: Text(
                                  preSaleEnquiry.name,
                                  style: AppTextStyle.ts14M(
                                    color: AppColor.primary,
                                  ),
                                ),
                              ),
                            ),
                            horizontalSpacing(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CustomIconButton.edit(
                                  isDisabled:
                                      preSaleEnquiry.finalStage.toLowerCase() ==
                                          "lost" ||
                                      preSaleEnquiry.finalStage.toLowerCase() ==
                                          "cancelled" ||
                                      !_routeAuthorizationModel.isAction,
                                  onPressed: () {
                                    goRouter.pushNamed(
                                      AppRoutes.addCustomerInfo,
                                      queryParameters: {
                                        "preSaleEnquiry":
                                            Uri.encodeQueryComponent(
                                              EncryptionManager.encryptData(
                                                jsonEncode(
                                                  preSaleEnquiry.toJson(),
                                                ),
                                              ),
                                            ),
                                        'index': index.toString(),
                                      },
                                    );
                                  },
                                ),
                                horizontalSpacing(),
                                CustomIconButton(
                                  isDisable:
                                      !isSendDisable ||
                                      !_routeAuthorizationModel.isAction,
                                  onPressed: () {
                                    goRouter.pushNamed(
                                      AppRoutes.sendCustomerInfo,
                                      queryParameters: {
                                        "preSaleEnquiry":
                                            Uri.encodeQueryComponent(
                                              EncryptionManager.encryptData(
                                                jsonEncode(
                                                  preSaleEnquiry.toJson(),
                                                ),
                                              ),
                                            ),
                                        'index': index.toString(),
                                      },
                                    );
                                  },
                                  icon: Icon(
                                    LucideIcons.send,
                                    size: 16,
                                    color:
                                        !isSendDisable ||
                                                !_routeAuthorizationModel
                                                    .isAction
                                            ? AppColor.grey2
                                            : AppColor.primary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        buildRowTitleValue(
                          title: "Project Name",
                          value: preSaleEnquiry.projectName,
                          singleLine: false,
                        ),
                        buildRowTitleValue(
                          title: "Mobile Number",
                          value: preSaleEnquiry.mobileNumber,
                          customValueWidget: CustomClickToContactText(
                            countryCode: preSaleEnquiry.mobileNumberCountryCode,
                            value: preSaleEnquiry.mobileNumber,

                            onCall: (phoneNumber) async {
                              final granted =
                                  await _callMonitoringService
                                      .ensurePhonePermission();

                              if (!granted) return;

                              _callMonitoringService.startCallTracking(
                                phoneNumber: phoneNumber,
                                config: CallMonitoringConfig(
                                  projectId: preSaleEnquiry.projectId,
                                  id: preSaleEnquiry.preSaleEnquiryId,
                                  pageName: 'CustomerInfo',
                                ),
                              );
                            },
                          ),
                        ),
                        buildRowTitleValue(
                          title: "Enquiry Date",
                          value: formatDate(preSaleEnquiry.enquiryDate),
                          singleLine: false,
                        ),
                        buildRowTitleValue(
                          title: "Next Follow-Up Date",
                          value: formatDateTimeAsDDMMMYYYY(
                            preSaleEnquiry.nextFollowUpDate,
                          ),
                        ),
                        buildRowTitleValue(
                          title: "Stage",
                          value: preSaleEnquiry.finalStage,
                          customValueWidget: preSaleEnquiryStatusWidget(
                            preSaleEnquiry.finalStage,
                          ),
                        ),
                        buildRowTitleValue(
                          title: "Email-Id",
                          value: preSaleEnquiry.emailId,
                          customValueWidget: CustomClickToContactText(
                            value: preSaleEnquiry.emailId,
                            type: ContactType.email,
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
