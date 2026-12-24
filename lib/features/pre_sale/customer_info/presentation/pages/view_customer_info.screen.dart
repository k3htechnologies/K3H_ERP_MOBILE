import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:k3h_erp_app/core/route_authorization.dart';
import 'package:k3h_erp_app/core/services/call_monitoring_service.dart';
import 'package:k3h_erp_app/di/app_dependencies.dart';
import 'package:k3h_erp_app/features/call_monitoring/presentation/pages/call_monitoring_screen.dart';
import 'package:k3h_erp_app/features/channel_partner_module/dar_allocation/presentation/pages/widgets/expandable_text_column.dart';
import 'package:k3h_erp_app/features/pre_sale/customer_info/presentation/cubit/customer_info_cubit.dart';
import 'package:k3h_erp_app/routes/app_routes.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/widgets/app_bar/custom_app_bar_with_back_button.dart';
import 'package:k3h_erp_app/widgets/chip_style_tab_bar.dart';
import 'package:k3h_erp_app/widgets/custom_click_to_contact_widget.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';
import 'package:k3h_erp_app/widgets/section_card.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';

class ViewCustomerInfoScreen extends StatefulWidget {
  final int preSaleEnquiryId;
  final int projectId;
  const ViewCustomerInfoScreen({
    super.key,
    required this.preSaleEnquiryId,
    required this.projectId,
  });

  @override
  State<ViewCustomerInfoScreen> createState() => _ViewCustomerInfoScreenState();
}

class _ViewCustomerInfoScreenState extends State<ViewCustomerInfoScreen>
    with TickerProviderStateMixin {
  // CUBIT
  late CustomerInfoCubit _customerInfoCubit;

  // AUTHORIZATION
  late AuthorizationModel _routeAuthorizationModel;
  // TAB CONTROLLER
  late TabController _tabController;
  late CallMonitoringService _callMonitoringService;
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _routeAuthorizationModel =
        Authorization.routeAuthorizationMap[AppRoutes.customerInfo]!;
    _customerInfoCubit = context.read<CustomerInfoCubit>();
    _callMonitoringService = serviceLocator<CallMonitoringService>();
    _initializeCallMonitoring();
    // FOR OVERVIEW
    _customerInfoCubit.getPreSaleEnquiryById(
      preSaleEnquiryId: widget.preSaleEnquiryId,
    );
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        _onTabChange();
      }
    });
  }

  void _onTabChange() {
    final preSaleEnquiryId = widget.preSaleEnquiryId;
    if (_tabController.index == 0) {
      _customerInfoCubit.getPreSaleEnquiryById(
        preSaleEnquiryId: preSaleEnquiryId,
      );
    } else if (_tabController.index == 1) {}
  }

  @override
  void dispose() {
    _tabController.dispose();

    super.dispose();
  }

  Future<void> _initializeCallMonitoring() async {
    final granted = await _callMonitoringService.ensurePhonePermission();

    if (granted) {
      debugPrint('Call monitoring initialized successfully');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWithBackButton(
        screenTitle: "Customer Info",
        authorization: _routeAuthorizationModel,
      ),
      body: SafeArea(
        child: Column(
          spacing: 12.sp,
          children: [
            ChipStyleTabBar(
              controller: _tabController,
              margin: EdgeInsets.symmetric(horizontal: 16),
              tabs: ["Overview", "Call Log"],
              style: ChipTabBarStyle.classic,
            ),
            BlocBuilder<CustomerInfoCubit, CustomerInfoState>(
              builder: (context, state) {
                final enquiry = state.currentPreSaleEnquiryDetails;

                if (enquiry == null) {
                  return const SizedBox.shrink();
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          enquiry.projectName,
                          style: AppTextStyle.ts16SB(color: AppColor.primary),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            Expanded(
              child: TabBarView(
                physics: const NeverScrollableScrollPhysics(),
                controller: _tabController,
                children: [
                  buildOverviewTab(),
                  CallMonitoringScreen(
                    pageName: "CustomerInfo",
                    id: widget.preSaleEnquiryId,
                    projectId: widget.projectId,
                    routeAuthorizationModel: _routeAuthorizationModel,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildOverviewTab() {
    return BlocBuilder<CustomerInfoCubit, CustomerInfoState>(
      builder: (context, state) {
        if (state.isFetchingEnquiryDetails == true) {
          return loader();
        }

        if (state.currentPreSaleEnquiryDetails == null) {
          return noDataWidget();
        }

        final enquiry = state.currentPreSaleEnquiryDetails!;
        final bool isChannelPartner = enquiry.source == "Channel Partner";
        final bool isDirectWalking = enquiry.source == "Direct Walkin";
        final bool isNRI = enquiry.nationality.toLowerCase() == 'nri';
        final bool isAdvertisement = enquiry.subSource == "Advertisement";
        final bool isEmployeeReference =
            enquiry.subSource == "Employee Reference";
        final bool isLoyalty = enquiry.subSource == "Loyalty";
        final bool isReference = enquiry.subSource == "Reference";

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              SectionCard(
                margin: 0.0,
                title: "Enquiry Details",
                children: [
                  Column(
                    spacing: 10,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 10.sp,
                        children: [
                          buildColumnTitleValue(
                            title: "Enquiry Date",
                            value: formatDateTimeAsDDMMMYYYY(
                              enquiry.enquiryDate,
                            ),
                          ),
                          buildColumnTitleValue(
                            title: "Next Follow-Up Date",
                            value:
                                enquiry.nextFollowUpDate != null
                                    ? formatDateTimeAsDDMMMYYYY(
                                      enquiry.nextFollowUpDate!,
                                    )
                                    : "-",
                          ),
                        ],
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 10.sp,
                        children: [
                          buildColumnTitleValue(
                            title: "Full Name",
                            value: enquiry.name,
                          ),
                          buildColumnTitleValue(
                            title: "Mobile No.",
                            value: enquiry.mobileNumber,
                            customValueWidget: CustomClickToContactText(
                              countryCode: enquiry.mobileNumberCountryCode,
                              value: enquiry.mobileNumber,

                              onCall: (phoneNumber) async {
                                final granted =
                                    await _callMonitoringService
                                        .ensurePhonePermission();

                                if (!granted) return;

                                _callMonitoringService.startCallTracking(
                                  phoneNumber: phoneNumber,
                                  config: CallMonitoringConfig(
                                    projectId: enquiry.projectId,
                                    id: enquiry.preSaleEnquiryId,
                                    pageName: 'CustomerInfo',
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 10.sp,
                        children: [
                          buildColumnTitleValue(
                            title: "E-Mail ID",
                            value: enquiry.emailId,
                            customValueWidget: CustomClickToContactText(
                              countryCode: enquiry.emailId,
                              value: enquiry.emailId,
                              type: ContactType.email,
                            ),
                          ),
                          buildColumnTitleValue(
                            title: "Date of Birth",
                            value:
                                enquiry.dateOfBirth != null
                                    ? formatDateTimeAsDDMMMYYYY(
                                      enquiry.dateOfBirth!,
                                    )
                                    : "-",
                          ),
                        ],
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 10.sp,
                        children: [
                          buildColumnTitleValue(
                            title: "Age",
                            value: calculateAge(enquiry.dateOfBirth),
                          ),
                          buildColumnTitleValue(
                            title: "Accommodation",
                            value: enquiry.accommodation,
                          ),
                        ],
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 10.sp,
                        children: [
                          buildColumnTitleValue(
                            title: "Occupation Type",
                            value: enquiry.occupationType,
                          ),
                          buildColumnTitleValue(
                            title: "Nationality",
                            value: enquiry.nationality,
                          ),
                        ],
                      ),
                      if (isNRI)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 10.sp,
                          children: [
                            buildColumnTitleValue(
                              title: "Country Of Residence",
                              value: enquiry.countryOfResidence,
                            ),
                            buildColumnTitleValue(
                              title: "City Of Residence",
                              value: enquiry.cityOfResidence,
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),

              SectionCard(
                margin: 0.0,
                title: "Source",
                titleTextColor: Color(0xff059669),
                headerBackgroundColor: Color(0xffECFDF5),
                children: [
                  Column(
                    spacing: 10,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 10.sp,
                        children: [
                          buildColumnTitleValue(
                            title: "Source",
                            value: enquiry.source,
                          ),
                          buildColumnTitleValue(
                            title: "Sub Source",
                            value: enquiry.subSource,
                          ),
                        ],
                      ),
                      // CHANNEL PARTNER
                      if (isChannelPartner) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 10.sp,
                          children: [
                            buildColumnTitleValue(
                              title: "CP Code",
                              value: enquiry.channelPartnerCode,
                            ),
                            buildColumnTitleValue(
                              title: "CP Name",
                              value: enquiry.channelPartnerName,
                            ),
                          ],
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 10.sp,
                          children: [
                            buildColumnTitleValue(
                              title: "CP Mobile No.",
                              value: enquiry.channelPartnerMobileNumber,
                              customValueWidget: CustomClickToContactText(
                                countryCode:
                                    enquiry
                                        .channelPartnerMobileNumberCountryCode,
                                value: enquiry.channelPartnerMobileNumber,
                                type: ContactType.phone,
                              ),
                            ),
                            buildColumnTitleValue(
                              title: "CP Designation",
                              value: enquiry.channelPartnerDesignation,
                            ),
                          ],
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 10.sp,
                          children: [
                            buildColumnTitleValue(
                              title: "CP Company Name",
                              value: enquiry.channelPartnerCompany,
                            ),
                            buildColumnTitleValue(
                              title: "CP Firms Type",
                              value: enquiry.channelPartnerFirmsType,
                            ),
                          ],
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 10.sp,
                          children: [
                            buildColumnTitleValue(
                              title: "CP Type",
                              value: enquiry.channelPartnerType,
                            ),

                            if (enquiry
                                .channelPartnerTeamMemberName
                                .isNotEmpty) ...[
                              buildColumnTitleValue(
                                title: "CP Team Member Name",
                                value: enquiry.channelPartnerTeamMemberName,
                              ),
                            ] else ...[
                              Spacer(),
                            ],
                          ],
                        ),
                        if (enquiry
                            .channelPartnerTeamMemberMobileNumber
                            .isNotEmpty)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 10.sp,
                            children: [
                              buildColumnTitleValue(
                                title: "CP Team Member Mobile No.",
                                value:
                                    enquiry
                                        .channelPartnerTeamMemberMobileNumber,
                                customValueWidget: CustomClickToContactText(
                                  countryCode:
                                      enquiry
                                          .channelPartnerTeamMemberMobileNumberCountryCode,
                                  value:
                                      enquiry
                                          .channelPartnerTeamMemberMobileNumber,
                                  type: ContactType.phone,
                                ),
                              ),
                              buildColumnTitleValue(
                                title: "CP Team Member E-Mail ID",
                                value: enquiry.channelPartnerTeamMemberEmailId,
                                customValueWidget: CustomClickToContactText(
                                  value:
                                      enquiry.channelPartnerTeamMemberEmailId,
                                  type: ContactType.email,
                                ),
                              ),
                            ],
                          ),
                      ],
                      // ADVERTISEMENT
                      if (isDirectWalking && isAdvertisement)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 10.sp,
                          children: [
                            buildColumnTitleValue(
                              title: "Sub Sub Source",
                              value: enquiry.subSubSource,
                            ),
                            const Expanded(child: SizedBox()),
                          ],
                        ),
                      // EMPLOYEE REFERENCE
                      if (isDirectWalking && isEmployeeReference)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 10.sp,
                          children: [
                            buildColumnTitleValue(
                              title: "Employee Reference Name",
                              value: enquiry.employeeReferenceName,
                            ),
                            buildColumnTitleValue(
                              title: "Employee Reference Mobile No.",
                              value: enquiry.employeeReferenceMobileNumber,
                              customValueWidget: CustomClickToContactText(
                                countryCode: "+91",
                                value: enquiry.employeeReferenceMobileNumber,
                                type: ContactType.phone,
                              ),
                            ),
                          ],
                        ),
                      // LOYALTY
                      if (isDirectWalking && isLoyalty) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 10.sp,
                          children: [
                            buildColumnTitleValue(
                              title: "Existing Project Name",
                              value: enquiry.loyaltyExistingProjectName,
                            ),
                            buildColumnTitleValue(
                              title: "Existing Unit Number",
                              value: enquiry.loyaltyExistingUnitNumber,
                            ),
                          ],
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 10.sp,
                          children: [
                            buildColumnTitleValue(
                              title: "Unit Owner",
                              value: enquiry.loyaltyExistingUnitOwnerName,
                            ),
                          ],
                        ),
                      ],
                      // REFERENCE
                      if (isDirectWalking && isReference) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 10.sp,
                          children: [
                            buildColumnTitleValue(
                              title: "Referral Project Name",
                              value: enquiry.referralProjectName,
                            ),
                            buildColumnTitleValue(
                              title: "Referral Unit Number",
                              value: enquiry.referralUnitNumber,
                            ),
                          ],
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 10.sp,
                          children: [
                            buildColumnTitleValue(
                              title: "Unit Owner",
                              value: enquiry.referralUnitOwnerName,
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ],
              ),

              SectionCard(
                margin: 0.sp,
                title: "Address Details",
                headerBackgroundColor: Color(0xffEAFCFF),
                titleTextColor: Color(0xff12A3DD),
                children: [
                  buildColumnTitleValue(
                    title: "Current Location",
                    value: enquiry.currentLocation,
                    removeExpanded: true,
                  ),
                ],
              ),

              SectionCard(
                title: "Property Preferences",
                margin: 0.sp,
                headerBackgroundColor: AppColor.lightPurpleBg2,
                titleTextColor: AppColor.purpleColor,
                children: [
                  Column(
                    spacing: 10,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 10.sp,
                        children: [
                          buildColumnTitleValue(
                            title: "Budget (In CR)",
                            value: enquiry.budget,
                          ),
                          buildColumnTitleValue(
                            title: "Possession Type",
                            value: enquiry.possessionType,
                          ),
                        ],
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 10.sp,
                        children: [
                          buildColumnTitleValue(
                            title: "Requirement",
                            value: enquiry.requirement,
                          ),
                          buildColumnTitleValue(
                            title:
                                enquiry.requirement.toLowerCase() ==
                                        "commercial leasing"
                                    ? "Type"
                                    : "${enquiry.requirement} Type",
                            value: enquiry.requirementType,
                          ),
                        ],
                      ),
                      buildColumnTitleValue(
                        title: "Timeline of Purchase",
                        value: enquiry.timeline,
                        removeExpanded: true,
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 10.sp,
                        children: [
                          buildColumnTitleValue(
                            title: "Area Preferred (SqFt)",
                            value: enquiry.areaPreferred.toStringAsFixed(0),
                          ),
                          buildColumnTitleValue(
                            title: "Desired Floor Band",
                            value: enquiry.desiredFloorBand,
                          ),
                        ],
                      ),
                      // TODO : CHECK
                      ExpandableTextColumn(
                        title: "Location",
                        value: enquiry.villageName,
                        splitByComma: true,
                      ),
                    ],
                  ),
                ],
              ),
              // CUSTOMER DETAILS
              SectionCard(
                margin: 0.sp,
                headerBackgroundColor: AppColor.lightPurpleBg2,
                titleTextColor: AppColor.darkPurple,
                title: "Customer Details",
                children: [
                  Column(
                    spacing: 10,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildColumnTitleValue(
                        title: "Customer Classification",
                        value: enquiry.customerClassification,
                        removeExpanded: true,
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 10.sp,
                        children: [
                          buildColumnTitleValue(
                            title: "Ethnicity",
                            value: enquiry.ethnicity,
                          ),
                          buildColumnTitleValue(
                            title: "Source Of Funding",
                            value: enquiry.sourceOfFunding,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              // ENQUIRY INFORMATION
              SectionCard(
                margin: 0.sp,
                headerBackgroundColor: AppColor.lightYellowBg2,
                titleTextColor: AppColor.brownYellowText,
                title: "Enquiry Information",
                children: [
                  Column(
                    spacing: 10,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildColumnTitleValue(
                        title: "Stage",
                        value: enquiry.finalStage,
                        removeExpanded: true,
                      ),
                      if (enquiry.finalStageDetail.isNotEmpty)
                        buildColumnTitleValue(
                          title: "Stage Reason",
                          value: enquiry.finalStageDetail,
                          removeExpanded: true,
                        ),
                    ],
                  ),
                ],
              ),
              // SALES DETAILS
              SectionCard(
                margin: 0.sp,
                headerBackgroundColor: Color(0xffFEFCE8),
                titleTextColor: Color(0xffA16207),
                title: "Sales Details",
                children: [
                  Column(
                    spacing: 10,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 10.sp,
                        children: [
                          buildColumnTitleValue(
                            title: "Sales Advisor",
                            value: enquiry.salesAdvisor,
                          ),
                          buildColumnTitleValue(
                            title: "Sourcing Manager",
                            value: enquiry.sourcingManager,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              // REMARK
              SectionCard(
                margin: 0.sp,
                headerBackgroundColor: AppColor.lightRed,
                titleTextColor: AppColor.darkRed,
                title: "Remark",
                children: [
                  buildColumnTitleValue(
                    title: "Remark",
                    value: enquiry.remark,
                    removeExpanded: true,
                  ),
                ],
              ),
              // ACTION DETAILS
              SectionCard(
                title: "Action Details",
                headerBackgroundColor: AppColor.grey.withValues(alpha: 0.2),
                titleTextColor: AppColor.black,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 10.sp,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 10.sp,
                        children: [
                          buildColumnTitleValue(
                            title: "Created By",
                            value: enquiry.createdBy,
                          ),
                          buildColumnTitleValue(
                            title: "Created Date",
                            value: formatDate(enquiry.createdDate),
                          ),
                        ],
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 10.sp,
                        children: [
                          buildColumnTitleValue(
                            title: "Modified By",
                            value: enquiry.modifiedBy,
                          ),
                          buildColumnTitleValue(
                            title: "Modified Date",
                            value: formatDate(enquiry.modifiedDate),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
