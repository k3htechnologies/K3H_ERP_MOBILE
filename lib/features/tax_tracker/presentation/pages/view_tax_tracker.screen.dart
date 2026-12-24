import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:k3h_erp_app/core/route_authorization.dart';
import 'package:k3h_erp_app/features/crm/crm_pay_track/request_management/presentation/pages/widgets/document_preview.screen.dart';
import 'package:k3h_erp_app/features/tax_tracker/data/model/tax_tracker.model.dart';
import 'package:k3h_erp_app/features/tax_tracker/presentation/pages/view_tax_tracker_main.screen.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/widgets/app_bar/custom_app_bar_with_back_button.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_button.dart';
import 'package:k3h_erp_app/widgets/chip_style_tab_bar.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';
import 'package:k3h_erp_app/widgets/section_card.dart';
import 'package:k3h_erp_app/widgets/status/status.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';

class _CardConfig {
  final String title;
  final Color bg;
  final Color border;
  final Color text;
  final Color label;
  final Color fieldText;
  final Color badge;
  final Color badgeText;
  final Color footer;

  const _CardConfig({
    required this.title,
    required this.bg,
    required this.border,
    required this.text,
    required this.label,
    required this.fieldText,
    required this.badge,
    required this.badgeText,
    required this.footer,
  });
}

_CardConfig _getCardConfig(String? orderStatus, String? requestType) {
  switch (requestType) {
    case "Order":
      return const _CardConfig(
        title: "Order",
        bg: Color(0xFF2F6FED),
        border: Color(0xFF2F6FED),
        text: Colors.white,
        label: Colors.white70,
        fieldText: Colors.white70,
        badge: Colors.transparent,
        badgeText: Colors.white,
        footer: Color(0xFF1F2937),
      );

    case "Appeal":
      return const _CardConfig(
        title: "Appeal Filed",
        bg: Color(0xFFF3F4F6),
        border: Color(0xFFF3F4F6),
        text: Color(0xFF1F2937),
        label: Color(0xFF6B7280),
        fieldText: Color(0xFF374151),
        badge: Colors.white,
        badgeText: Color(0xFF2563EB),
        footer: Color(0xFF1F2937),
      );

    case "Others":
      return const _CardConfig(
        title: "Others",
        bg: Color(0xFFF3F4F6),
        border: Color(0xFFF3F4F6),
        text: Color(0xFF1F2937),
        label: Color(0xFF6B7280),
        fieldText: Color(0xFF374151),
        badge: Colors.white,
        badgeText: Color(0xFF2563EB),
        footer: Color(0xFF1F2937),
      );

    case "Close-Notice":
      return const _CardConfig(
        title: "Closed",
        bg: Color(0xFFEBF4FA),
        border: Color(0xFFF3F4F6),
        text: Color(0xFF0E568B),
        label: Color(0xFF6B7280),
        fieldText: Color(0xFF374151),
        badge: Colors.white,
        badgeText: Color(0xFF2563EB),
        footer: Color(0xFF1F2937),
      );

    case "Reopen":
      return const _CardConfig(
        title: "Reopened",
        bg: Color(0xFFC8D7FF),
        border: Color(0xFFF3F4F6),
        text: Color(0xFF116EB2),
        label: Color(0xFF116EB2),
        fieldText: Color(0xFF116EB2),
        badge: Colors.white,
        badgeText: Color(0xFF2563EB),
        footer: Color(0xFF1F2937),
      );

    case "Reply":
      return const _CardConfig(
        title: "Reply Submitted",
        bg: Color(0xFF002060),
        border: Color(0xFF1E3A8A),
        text: AppColor.white,
        label: Colors.white70,
        fieldText: Colors.white70,
        badge: Colors.transparent,
        badgeText: Colors.white,
        footer: Color(0xFF1F2937),
      );

    case "Notice":
      return const _CardConfig(
        title: "Notice Received",
        bg: Color(0xFFE8EEF9),
        border: Color(0xFFE8EEF9),
        text: Color(0xFF1F2937),
        label: Color(0xFF6B7280),
        fieldText: Color(0xFF374151),
        badge: Colors.white,
        badgeText: Color(0xFF2563EB),
        footer: Color(0xFF1F2937),
      );

    default:
      return const _CardConfig(
        title: "Initial Notice Received",
        bg: Color(0xFFE8EEF9),
        border: Color(0xFFE8EEF9),
        text: Color(0xFF1F2937),
        label: Color(0xFF6B7280),
        fieldText: Color(0xFF374151),
        badge: Colors.white,
        badgeText: Color(0xFF2563EB),
        footer: Color(0xFF1F2937),
      );
  }
}

class ViewTaxTrackerScreen extends StatefulWidget {
  final TaxTrackerModel? taxTrackerModel;
  final List<TaxTrackerDocumentDetails>? taxTrackerDocumentDetailsList;
  final NoticeCycle cycle;
  final int taxTrackerDocumentId;
  const ViewTaxTrackerScreen({
    super.key,
    required this.taxTrackerModel,
    required this.cycle,
    this.taxTrackerDocumentDetailsList,
    required this.taxTrackerDocumentId,
  });

  @override
  State<ViewTaxTrackerScreen> createState() => _ViewTaxTrackerScreenState();
}

class _ViewTaxTrackerScreenState extends State<ViewTaxTrackerScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_onTabChanged);
  }

  @override
  void dispose() {
    super.dispose();
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
  }

  // TAB CHANGE METHOD
  void _onTabChanged() {
    if (_tabController.index == 1) {}
  }

  Widget _buildNoticeSummaryCard(TaxTrackerModel doc) {
    return Container(
      margin: EdgeInsets.only(left: 16.sp, right: 16.sp, bottom: 12.sp),
      padding: EdgeInsets.all(12.sp),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(12.sp),
        border: Border(left: BorderSide(width: 4.sp, color: AppColor.primary)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            doc.noticeType,
            style: AppTextStyle.ts14M(color: AppColor.primary),
          ),
          verticalSpacing(),
          buildColumnTitleValue(
            title: "Government Compliance",
            value: doc.governmentCompliance,
            removeExpanded: true,
          ),
          verticalSpacing(),
          buildColumnTitleValue(
            title: "Notice U/S",
            value: doc.noticeSection,
            removeExpanded: true,
          ),
          verticalSpacing(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: buildColumnTitleValue(
                  title: "Notice Date",
                  value: formatDateTimeAsDDMMMYYYY(doc.noticeDate),
                  removeExpanded: true,
                ),
              ),
              horizontalSpacing(),
              Expanded(
                child: buildColumnTitleValue(
                  title: "Reply Due Date",
                  value: formatDateTimeAsDDMMMYYYY(doc.dueDate),
                  removeExpanded: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final doc = widget.cycle.anchorDoc;
    return Scaffold(
      appBar: CustomAppBarWithBackButton(
        screenTitle: "Tax Tracker",
        authorization: AuthorizationModel(),
        isMenuButton: false,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 12.sp),
            child: Text(
              widget.taxTrackerModel!.noticeType,
              style: AppTextStyle.ts14M(color: AppColor.grey),
            ),
          ),
          _buildNoticeSummaryCard(doc),
          ChipStyleTabBar(
            controller: _tabController,
            tabs: ["Details", "Tracking"],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _detailsWidget(context),
                _activityTrackerWidget(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailsWidget(BuildContext context) {
    final allDetails =
        widget.cycle.docs
            .expand((m) => m.taxTrackerDocumentDetailsData)
            .toList();

    List<TaxTrackerDocumentDetails> bucket(String type) =>
        allDetails.where((d) => d.requestType == type).toList();

    final noticeDocs =
        allDetails
            .where((d) => d.requestType.isEmpty || d.requestType == "Notice")
            .toList();
    final orderDocs = bucket("Order");
    final appealDocs = bucket("Appeal");
    final othersDocs = bucket("Others");
    final closeDocs = bucket("Close-Notice");
    final reopenDocs = bucket("Reopen");

    final latestNotice = noticeDocs.isNotEmpty ? noticeDocs.last : null;
    final latestOrder = orderDocs.isNotEmpty ? orderDocs.last : null;
    final latestAppeal = appealDocs.isNotEmpty ? appealDocs.last : null;
    final latestOthers = othersDocs.isNotEmpty ? othersDocs.last : null;
    final latestClose = closeDocs.isNotEmpty ? closeDocs.last : null;
    final latestReopen = reopenDocs.isNotEmpty ? reopenDocs.last : null;

    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.all(20.0),
      children: [
        _latestAuthorityDetailsWidget(latestNotice),
        verticalSpacing(),
        _latestOrderDetailsWidget(latestOrder),
        verticalSpacing(),
        _latestAppealDetailsWidget(latestAppeal),
        verticalSpacing(),
        _latestOthersDetailsWidget(latestOthers),
        verticalSpacing(),
        _latestCloseDetailsWidget(latestClose),
        verticalSpacing(),
        _latestReopenDetailsWidget(latestReopen),
        verticalSpacing(),
        _latestActionDetailsWidget(latestReopen),
      ],
    );
  }

  Widget _latestAuthorityDetailsWidget(TaxTrackerDocumentDetails? detail) {
    return SectionCard(
      title: "Latest Authority Details",
      headerBackgroundColor: AppColor.lightPurpleBg2,
      titleTextColor: AppColor.purpleColor,
      margin: 0.0,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildRowTitleValue(
              title: "Officer Name",
              value: detail!.officerName,
              singleLine: false,
            ),
            buildRowTitleValue(
              title: "Divisional Address",
              value: detail.officerAddress,
              singleLine: false,
            ),
            buildRowTitleValue(
              title: "Notice Document",
              value: detail.noticeDocumentUrl,
              customValueWidget: DocumentPreviewText(
                title: "Notice Document",
                text: detail.noticeDocumentUrl.isEmpty ? "-" : "View",
                fileUrl: detail.noticeDocumentUrl,
              ),
              singleLine: false,
            ),
            buildRowTitleValue(
              title: "Description",
              value: detail.noticeDescription,
              singleLine: false,
            ),
          ],
        ),
      ],
    );
  }

  Widget _latestOrderDetailsWidget(TaxTrackerDocumentDetails? detail) {
    final documentUrl = detail?.noticeDocumentUrl ?? '';

    return SectionCard(
      title: "Latest Order Details",
      headerBackgroundColor: AppColor.lightYellowBg2,
      titleTextColor: AppColor.brown,
      margin: 0.0,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                buildColumnTitleValue(
                  title: "Order Date",
                  value: formatDateTimeAsDDMMMYYYY(
                    detail?.amountUnderDisputeDate,
                  ),
                  removeExpanded: false,
                ),
                horizontalSpacing(),
                if (detail?.orderStatus != "Favourable")
                  buildColumnTitleValue(
                    title: "Amount Under Dispute (₹)",
                    value: detail?.amountUnderDispute.toIndianCurrency(),
                    removeExpanded: false,
                  )
                else
                  const SizedBox.shrink(),
              ],
            ),
            verticalSpacing(),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                buildColumnTitleValue(
                  title: "Status",
                  value: detail?.orderStatus,
                  customValueWidget: taxTrackerNoticeStatusWidget(
                    detail?.orderStatus ?? "-",
                  ),
                  removeExpanded: false,
                ),
                horizontalSpacing(),
                if (detail?.orderStatus == "Non-Favourable")
                  buildColumnTitleValue(
                    title: "Authority Type",
                    value: detail?.authorityType,
                    removeExpanded: false,
                  )
                else
                  const SizedBox.shrink(),
              ],
            ),
            verticalSpacing(),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                buildColumnTitleValue(
                  title: "Document",
                  value: documentUrl.isEmpty ? "-" : documentUrl,
                  customValueWidget: DocumentPreviewText(
                    title: "Document",
                    text: documentUrl.isEmpty ? "-" : "View",
                    fileUrl: documentUrl,
                  ),
                  removeExpanded: false,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _latestAppealDetailsWidget(TaxTrackerDocumentDetails? detail) {
    final documentUrl = detail?.noticeDocumentUrl ?? '';
    return SectionCard(
      title: "Latest Appeal Details",
      headerBackgroundColor: AppColor.lightBlueBg2,
      titleTextColor: AppColor.blueBgColor,
      margin: 0.0,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                buildColumnTitleValue(
                  title: "Date Of Appeal",
                  value: formatDateTimeAsDDMMMYYYY(
                    detail?.amountUnderDisputeDate,
                  ),
                  removeExpanded: false,
                ),
                horizontalSpacing(),
                buildColumnTitleValue(
                  title: "Appeal Due Date",
                  value: formatDateTimeAsDDMMMYYYY(detail?.dateOfAppeal),
                  removeExpanded: false,
                ),
              ],
            ),
            verticalSpacing(),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                buildColumnTitleValue(
                  title: "Status",
                  value: detail?.noticeStatus,
                  customValueWidget: taxTrackerNoticeStatusWidget(
                    detail?.noticeStatus ?? "-",
                  ),
                  removeExpanded: false,
                ),
                horizontalSpacing(),
                buildColumnTitleValue(
                  title: "Document",
                  value: documentUrl.isEmpty ? "-" : documentUrl,
                  customValueWidget: DocumentPreviewText(
                    title: "Document",
                    text: documentUrl.isEmpty ? "-" : "View",
                    fileUrl: documentUrl,
                  ),
                  removeExpanded: false,
                ),
              ],
            ),
            verticalSpacing(),
            buildColumnTitleValue(
              title: "Description",
              value: detail?.noticeDescription,
              removeExpanded: true,
            ),
          ],
        ),
      ],
    );
  }

  Widget _latestOthersDetailsWidget(TaxTrackerDocumentDetails? detail) {
    return SectionCard(
      title: "Latest Other Details",
      headerBackgroundColor: Color(0xFFF5F8FD),
      titleTextColor: AppColor.grey,
      margin: 0.0,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                buildColumnTitleValue(
                  title: "Created Date",
                  value: formatDateTimeAsDDMMMYYYY(detail?.createdDate),
                  removeExpanded: false,
                ),
                horizontalSpacing(),
                buildColumnTitleValue(
                  title: "Description",
                  value: detail?.noticeDescription,
                  removeExpanded: false,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _latestCloseDetailsWidget(TaxTrackerDocumentDetails? detail) {
    final documentUrl = detail?.noticeDocumentUrl ?? '';
    return SectionCard(
      title: "Latest Close Details",
      headerBackgroundColor: Color(0xFFFFF0F0),
      titleTextColor: AppColor.red,
      margin: 0.0,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                buildColumnTitleValue(
                  title: "Closed Date",
                  value: formatDateTimeAsDDMMMYYYY(detail?.createdDate),
                  removeExpanded: false,
                ),
                horizontalSpacing(),
                buildColumnTitleValue(
                  title: "Closed By",
                  value: detail?.createdBy ?? '-',
                  removeExpanded: false,
                ),
              ],
            ),
            verticalSpacing(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildColumnTitleValue(
                  title: "Document",
                  value: documentUrl.isEmpty ? "-" : documentUrl,
                  customValueWidget: DocumentPreviewText(
                    title: "Document",
                    text: documentUrl.isEmpty ? "-" : "View",
                    fileUrl: documentUrl,
                  ),
                  removeExpanded: false,
                ),
              ],
            ),

            verticalSpacing(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildColumnTitleValue(
                  title: "Description",
                  value: detail?.noticeDescription,
                  removeExpanded: false,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _latestReopenDetailsWidget(TaxTrackerDocumentDetails? detail) {
    final documentUrl = detail?.noticeDocumentUrl ?? '';

    return SectionCard(
      title: "Latest Reopen Details",
      headerBackgroundColor: AppColor.lightGreen100,
      titleTextColor: AppColor.darkGreen10,
      margin: 0.0,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                buildColumnTitleValue(
                  title: "Reopened Date",
                  value: formatDateTimeAsDDMMMYYYY(detail?.createdDate),
                  removeExpanded: false,
                ),
                horizontalSpacing(),
                buildColumnTitleValue(
                  title: "Reopened By",
                  value: detail?.createdBy ?? '-',
                  removeExpanded: false,
                ),
              ],
            ),
            verticalSpacing(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildColumnTitleValue(
                  title: "Document",
                  value: documentUrl.isEmpty ? "-" : documentUrl,
                  customValueWidget: DocumentPreviewText(
                    title: "Document",
                    text: documentUrl.isEmpty ? "-" : "View",
                    fileUrl: documentUrl,
                  ),
                  removeExpanded: false,
                ),
              ],
            ),
            verticalSpacing(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildColumnTitleValue(
                  title: "Description",
                  value: detail?.noticeDescription,
                  removeExpanded: false,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _latestActionDetailsWidget(TaxTrackerDocumentDetails? detail) {
    return SectionCard(
      title: "Action Details",
      titleTextColor: AppColor.black,
      headerBackgroundColor: AppColor.grey20,
      margin: 0.0,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                buildColumnTitleValue(
                  title: "Created By",
                  value: widget.taxTrackerModel?.createdBy,
                  removeExpanded: false,
                ),
                horizontalSpacing(),
                buildColumnTitleValue(
                  title: "Created Date",
                  value: formatDate(widget.taxTrackerModel?.createdDate),
                  removeExpanded: false,
                ),
              ],
            ),
            verticalSpacing(),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                buildColumnTitleValue(
                  title: "Modified By",
                  value: widget.taxTrackerModel?.modifiedBy,
                  removeExpanded: false,
                ),
                horizontalSpacing(),
                buildColumnTitleValue(
                  title: "Modified Date",
                  value: formatDate(widget.taxTrackerModel?.modifiedDate),
                  removeExpanded: false,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _activityTrackerWidget(BuildContext context) {
    final items =
        widget.cycle.docs
            .expand((m) => m.taxTrackerDocumentDetailsData)
            .toList();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 12.sp),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColor.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child:
            items.isEmpty
                ? const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Text(
                      "No data is present.",
                      style: TextStyle(
                        color: Colors.grey,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                )
                : ListView.builder(
                  shrinkWrap: true,
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _activityCard(items[index]),
                    );
                  },
                ),
      ),
    );
  }

  Widget _activityCard(TaxTrackerDocumentDetails item) {
    final isLeftAligned =
        item.requestType.isEmpty ||
        item.requestType == "Notice" ||
        item.requestType == "Order";
    final config = _getCardConfig(item.orderStatus, item.requestType);
    final showsExtraCreatedDate =
        (item.requestType == "Others" ||
            item.requestType == "Reopen" ||
            item.requestType == "Close-Notice") &&
        item.createdDate != null;

    return Align(
      alignment: isLeftAligned ? Alignment.centerLeft : Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 0.82 * 330),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: config.bg,
                border: Border.all(color: config.border),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        config.title,
                        style: AppTextStyle.ts14SB(color: config.text),
                      ),
                      if (showsExtraCreatedDate) ...[
                        Text(
                          formatDateTimeAsDDMMMYYYY(item.createdDate),
                          style: AppTextStyle.ts12M(color: AppColor.grey),
                        ),
                      ] else ...[
                        Text(
                          formatDateTimeAsDDMMMYYYY(
                            item.amountUnderDisputeDate,
                          ),
                          style: AppTextStyle.ts12M(
                            color:
                                (item.requestType == "Reply" ||
                                        item.requestType == "Order")
                                    ? Colors.white
                                    : Colors.grey,
                          ),
                        ),
                      ],
                    ],
                  ),

                  if (item.noticeDescription.isNotEmpty) ...[
                    verticalSpacing(height: 8.sp),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: "Description : ",
                            style: AppTextStyle.ts12SB(color: config.label),
                          ),
                          TextSpan(
                            text: item.noticeDescription,
                            style: AppTextStyle.ts14R(color: config.fieldText),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (item.noticeDocumentUrl.isNotEmpty) ...[
                    verticalSpacing(height: 8.sp),
                    CustomButton.documentOutline(
                      onPressed:
                          () => showFilePreviewDialog(
                            context,
                            item.noticeDocumentUrl.split(","),
                          ),
                      borderColor:
                          item.requestType == "Order" ||
                                  item.requestType == "Reply"
                              ? AppColor.white
                              : AppColor.mediumBlue,
                      textColor:
                          item.requestType == "Order" ||
                                  item.requestType == "Reply"
                              ? Colors.white
                              : AppColor.mediumBlue,
                      iconColor:
                          item.requestType == "Reply"
                              ? Colors.white
                              : AppColor.primary,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 6),
            ..._footerLines(item, config),
          ],
        ),
      ),
    );
  }

  List<Widget> _footerLines(
    TaxTrackerDocumentDetails item,
    _CardConfig config,
  ) {
    final lines = <Widget>[];

    if (item.authorityType.isNotEmpty && item.requestType != "Reply") {
      lines.add(_footerRow("AUTHORITY TYPE", item.authorityType, config));
    }
    if (item.requestType.isEmpty || item.requestType == "Notice") {
      lines.add(
        _footerRow("OFFICER NAME", item.officerName.toUpperCase(), config),
      );
    }
    if (item.requestType == "Reply") {
      lines.add(_footerRow("REPLIED BY", item.createdBy.toUpperCase(), config));
    }
    if (item.requestType == "Order" &&
        (item.orderStatus == "Favourable" ||
            item.orderStatus == "Non-Favourable")) {
      lines.add(
        _footerRow("ORDER SUBMITTED BY", item.createdBy.toUpperCase(), config),
      );
    }
    if (item.requestType == "Appeal") {
      lines.add(
        _footerRow("APPEAL FILED BY", item.createdBy.toUpperCase(), config),
      );
    }
    if (item.requestType == "Close-Notice") {
      lines.add(
        _footerRow("NOTICE CLOSED BY", item.createdBy.toUpperCase(), config),
      );
    }
    if (item.requestType == "Reopen") {
      lines.add(
        _footerRow("NOTICE REOPENED BY", item.createdBy.toUpperCase(), config),
      );
    }

    return lines;
  }

  Widget _footerRow(String label, String value, _CardConfig config) {
    return Padding(
      padding: const EdgeInsets.only(top: 2, left: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              label,
              style: AppTextStyle.ts12SB(color: AppColor.grey),
            ),
          ),
          Text(": ", style: AppTextStyle.ts12SB(color: AppColor.grey)),
          Expanded(
            child: Text(
              value,
              style: AppTextStyle.ts12SB(color: AppColor.black),
            ),
          ),
        ],
      ),
    );
  }
}
