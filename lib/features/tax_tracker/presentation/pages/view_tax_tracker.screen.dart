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
        title: "Appeal",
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
        title: "Notice Closed",
        bg: Color(0xFFF3F4F6),
        border: Color(0xFFF3F4F6),
        text: Color(0xFF1F2937),
        label: Color(0xFF6B7280),
        fieldText: Color(0xFF374151),
        badge: Colors.white,
        badgeText: Color(0xFF2563EB),
        footer: Color(0xFF1F2937),
      );

    case "Reopen":
      return const _CardConfig(
        title: "Notice Reopened",
        bg: Color(0xFFF3F4F6),
        border: Color(0xFFF3F4F6),
        text: Color(0xFF1F2937),
        label: Color(0xFF6B7280),
        fieldText: Color(0xFF374151),
        badge: Colors.white,
        badgeText: Color(0xFF2563EB),
        footer: Color(0xFF1F2937),
      );

    case "Reply":
      return const _CardConfig(
        title: "Reply Prepared",
        bg: Color(0xFF1E3A8A),
        border: Color(0xFF1E3A8A),
        text: Colors.white,
        label: Colors.white70,
        fieldText: Colors.white70,
        badge: Colors.transparent,
        badgeText: Colors.white,
        footer: Color(0xFF1F2937),
      );

    default:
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
  }
}

class ViewTaxTrackerScreen extends StatefulWidget {
  final TaxTrackerModel? taxTrackerModel;
  final List<TaxTrackerDocumentDetails>? taxTrackerDocumentDetailsList;
  final NoticeCycle cycle;
  const ViewTaxTrackerScreen({
    super.key,
    required this.taxTrackerModel,
    required this.cycle,
    this.taxTrackerDocumentDetailsList,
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

  @override
  Widget build(BuildContext context) {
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
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                buildColumnTitleValue(
                  title: "Officer Name",
                  value: detail?.officerName,
                  removeExpanded: false,
                ),
                horizontalSpacing(),
                buildColumnTitleValue(
                  title: "Divisional Address",
                  value: detail?.officerAddress,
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
                  title: "Notice Document",
                  value: detail?.noticeDocumentUrl,
                  customValueWidget: DocumentPreviewText(
                    title: "Notice Document",
                    text: detail!.noticeDocumentUrl.isEmpty ? "-" : "View",
                    fileUrl: detail.noticeDocumentUrl,
                  ),
                  removeExpanded: false,
                ),

                horizontalSpacing(),

                buildColumnTitleValue(
                  title: "Description",
                  value: detail.noticeDescription,
                  removeExpanded: false,
                ),
              ],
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
                  title: "Document",
                  value: documentUrl.isEmpty ? "-" : documentUrl,
                  customValueWidget: DocumentPreviewText(
                    title: "Document",
                    text: documentUrl.isEmpty ? "-" : "View",
                    fileUrl: documentUrl,
                  ),
                  removeExpanded: false,
                ),
                horizontalSpacing(),
                buildColumnTitleValue(
                  title: "Status",
                  value: detail?.noticeStatus,
                  customValueWidget: taxTrackerNoticeStatusWidget(
                    detail?.noticeStatus ?? "-",
                  ),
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
                  value: detail?.createdBy,
                  removeExpanded: false,
                ),
                horizontalSpacing(),
                buildColumnTitleValue(
                  title: "Created Date",
                  value: formatDate(detail?.createdDate),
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
                  value: detail?.modifiedBy,
                  removeExpanded: false,
                ),
                horizontalSpacing(),
                buildColumnTitleValue(
                  title: "Modified Date",
                  value: formatDate(detail?.modifiedDate),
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
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(isLeftAligned ? 0 : 12),
                  topRight: Radius.circular(isLeftAligned ? 12 : 0),
                  bottomLeft: const Radius.circular(12),
                  bottomRight: const Radius.circular(12),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        config.title,
                        style: TextStyle(
                          color: config.text,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        formatDateTimeAsDDMMMYYYY(item.amountUnderDisputeDate),
                        style: TextStyle(
                          color:
                              (item.requestType == "Reply" ||
                                      item.requestType == "Order")
                                  ? Colors.white
                                  : Colors.grey,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  if (showsExtraCreatedDate) ...[
                    const SizedBox(height: 4),
                    Text(
                      formatDateTimeAsDDMMMYYYY(item.createdDate),
                      style: TextStyle(color: config.label, fontSize: 11),
                    ),
                  ],
                  if (item.noticeDescription.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: "Description : ",
                            style: TextStyle(
                              color: config.label,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          TextSpan(
                            text: item.noticeDescription,
                            style: TextStyle(
                              color: config.fieldText,
                              fontWeight: FontWeight.normal,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (item.noticeDocumentUrl.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap:
                          () => showFilePreviewDialog(
                            context,
                            item.noticeDocumentUrl.split(","),
                          ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: config.badge,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.attachment, size: 14),
                            SizedBox(width: 4),
                            Text("Document", style: TextStyle(fontSize: 12)),
                          ],
                        ),
                      ),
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
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
                color: Colors.grey,
              ),
            ),
          ),
          const Text(
            ": ",
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
                color: config.footer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
