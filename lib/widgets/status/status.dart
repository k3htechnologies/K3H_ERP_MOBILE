import 'package:flutter/material.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/widgets/custom_chip_for_status_widget.dart';
import 'package:k3h_erp_app/widgets/status/active_inactive_status.dart';
import 'package:k3h_erp_app/widgets/status/aop_status.dart';
import 'package:k3h_erp_app/widgets/status/approval_status.dart';
import 'package:k3h_erp_app/widgets/status/call_log_status.dart';
import 'package:k3h_erp_app/widgets/status/channel_partner_category_status.dart';
import 'package:k3h_erp_app/widgets/status/client_loan_report_status.dart';
import 'package:k3h_erp_app/widgets/status/drawing_document_status.dart';
import 'package:k3h_erp_app/widgets/status/enquiry_status.dart';
import 'package:k3h_erp_app/widgets/status/flat_handover_checklist.dart';
import 'package:k3h_erp_app/widgets/status/gate_pass_purpose_status.dart';
import 'package:k3h_erp_app/widgets/status/gate_pass_unit_distribution.status.dart';
import 'package:k3h_erp_app/widgets/status/inward_outward_status.dart';
import 'package:k3h_erp_app/widgets/status/litigation_priority_status.dart';
import 'package:k3h_erp_app/widgets/status/material_requisition_status.dart';
import 'package:k3h_erp_app/widgets/status/payment_mode_status.dart';
import 'package:k3h_erp_app/widgets/status/project_status.dart';
import 'package:k3h_erp_app/widgets/status/tax_tracker_notice_status.dart';
import 'package:k3h_erp_app/widgets/status/term_sheet_report_status.dart';
import 'package:k3h_erp_app/widgets/status/test_document_status.dart';
import 'package:k3h_erp_app/widgets/status/visitor_management_dashboard_status.dart';

Widget enquiryStatusWidget(String status, {TextStyle? textStyle}) {
  return commonStatusWidget(
    status: status,
    config: enquiryStatusConfig,
    textStyle: textStyle,
  );
}

Widget projectStatusWidget(
  String status, {
  TextStyle? textStyle,
  bool showLeading = false,
}) {
  final config = projectStatusConfig[status.toLowerCase()];

  return commonStatusWidget(
    status: status,
    config: projectStatusConfig,
    textStyle: textStyle,
    leading:
        showLeading
            ? Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: config?.textColor ?? const Color(0xFF000000),
                shape: BoxShape.circle,
              ),
            )
            : null,
  );
}

Widget callLogStatusWidget(String status, {TextStyle? textStyle}) {
  return commonStatusWidget(
    status: status,
    config: callLogStatusConfig,
    textStyle: textStyle,
  );
}

Widget inwardOutwarDeliveryStatusWidget(String status, {TextStyle? textStyle}) {
  return commonStatusWidget(
    status: status,
    config: inwardOutwardDeliveryStatus,
    textStyle: textStyle,
  );
}

String formattedStatus(String status) {
  return status
      .toLowerCase()
      .split(' ')
      .map((e) => e.isEmpty ? e : '${e[0].toUpperCase()}${e.substring(1)}')
      .join(' ');
}

Widget approvalStatusWidget(String status, {TextStyle? textStyle}) {
  final formatted = formattedStatus(status.trim());
  return commonStatusWidget(
    status: formatted,
    config: approvalStatusConfig,
    textStyle: textStyle ?? AppTextStyle.ts10M(),
  );
}

Widget aopStatusWidget(
  String status, {
  TextStyle? textStyle,
  Widget? leading,
  Widget? trailing,
}) {
  return commonStatusWidget(
    status: status,
    config: aopStatusConfig,
    textStyle: textStyle,
    leading: leading,
    trailing: trailing,
  );
}

Widget channelPartnerCategoryStatusWidget(
  String status, {
  TextStyle? textStyle,
}) {
  String localStatus = '';
  switch (status.toLowerCase()) {
    case String s when s.contains('ipc'):
      localStatus = "IPC";
      break;

    case String s when s.contains('icp'):
      localStatus = "ICP";
      break;
    case String s when s.contains('rcp'):
      localStatus = "RCP";
      break;
    default:
      break;
  }
  return commonStatusWidget(
    status: localStatus,
    config: channelPartnerCategoryStatusConfig,
    textStyle: textStyle,
  );
}

Widget activeInactiveStatusWidget(
  String status, {
  TextStyle? textStyle,
  Widget? leading,
  Widget? trailing,
}) {
  final config = activeInactiveStatusConfig[status.toLowerCase()];
  return commonStatusWidget(
    status: status,
    config: activeInactiveStatusConfig,
    textStyle: textStyle,
    leading:
        leading ??
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: config?.textColor ?? const Color(0xFF000000),
            shape: BoxShape.circle,
          ),
        ),
    trailing: trailing,
  );
}

Widget flatHandoverChecklistStatusWidget(
  String status, {
  TextStyle? textStyle,
}) {
  final formatted = formattedStatus(status.trim());
  return commonStatusWidget(
    status: formatted,
    config: flatHandoverChecklistStatusConfig,
    textStyle: textStyle ?? AppTextStyle.ts10M(),
  );
}

Widget paymentModeStatusWidget(
  String status, {
  TextStyle? textStyle,
  Widget? leading,
  Widget? trailing,
}) {
  return commonStatusWidget(
    status: status,
    config: paymentModeStatusConfig,
    textStyle: textStyle,
    leading: leading,
    trailing: trailing,
  );
}

Widget testDocumentStatusWidget(String status, {TextStyle? textStyle}) {
  final formatted = formattedStatus(status.trim());
  return commonStatusWidget(
    status: formatted,
    config: testDocumentStatusConfig,
    textStyle: textStyle ?? AppTextStyle.ts10M(),
  );
}

Widget drawingDocumentStatusWidget(String status, {TextStyle? textStyle}) {
  final formatted = formattedStatus(status.trim());
  final displayStatus = formatted.replaceAll(
    RegExp(r'\(gfc\)', caseSensitive: false),
    '(GFC)',
  );
  return commonStatusWidget(
    status: displayStatus,
    config: drawingDocumentStatusConfig,
    textStyle: textStyle ?? AppTextStyle.ts10M(),
  );
}

Widget gatePassPurposeWidget(String status, {TextStyle? textStyle}) {
  final formatted = formattedStatus(status.trim());
  return commonStatusWidget(
    status: formatted,
    config: gatePassPurposeStatusConfig,
    textStyle: textStyle ?? AppTextStyle.ts10M(),
  );
}

Widget litigationPriorityStatusWidget(String status, {TextStyle? textStyle}) {
  return commonStatusWidget(
    status: status,
    config: litigationPriorityStatusConfig,
    textStyle: textStyle,
  );
}

Widget termSheetReportStatusWidget(String status, {TextStyle? textStyle}) {
  String localStatus = '';
  switch (status.toLowerCase()) {
    case String s when s.contains('(lrd)'):
      localStatus = "LRD";
      break;

    case String s when s.contains('(cf)'):
      localStatus = "CF";
      break;
    case String s when s.contains('(od)'):
      localStatus = "OD";
      break;
    default:
      break;
  }
  return commonStatusWidget(
    status: localStatus,
    config: termSheetReportStatusConfig,
    textStyle: textStyle,
  );
}

Widget gatePassStatusWidget(String status, {TextStyle? textStyle}) {
  return commonStatusWidget(
    status: status,
    config: gatePassStatusConfig,
    textStyle: textStyle ?? AppTextStyle.ts10M(),
  );
}

Widget visitorManagementDashboardStatusWidget(
  String status, {
  TextStyle? textStyle,
}) {
  final config = gatePassDashboardStatusConfig[status.toLowerCase()];
  return commonStatusWidget(
    status: status,
    config: gatePassDashboardStatusConfig,
    textStyle: textStyle ?? AppTextStyle.ts12M(),
    withBorder: false,
    leading: Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(
        color: config?.textColor ?? const Color(0xFF000000),
        shape: BoxShape.circle,
      ),
    ),
  );
}

Widget clientLoanReportStatusWidget(String status, {TextStyle? textStyle}) {
  final formatted = formattedStatus(status.trim());
  return commonStatusWidget(
    status: formatted,
    config: clientLoanReportStatusConfig,
    textStyle: textStyle ?? AppTextStyle.ts10M(),
  );
}

Widget taxTrackerNoticeStatusWidget(String status, {TextStyle? textStyle}) {
  final formatted = formattedStatus(status.trim());
  return commonStatusWidget(
    status: formatted,
    config: taxTrackerNoticeStatusConfig,
    textStyle: textStyle ?? AppTextStyle.ts10M(),
  );
}

Widget preSaleEnquiryStatusWidget(String status, {TextStyle? textStyle}) {
  return commonStatusWidget(
    status: status,
    config: enquiryStatusConfig,
    textStyle: textStyle,
  );
}

Widget materialRequisitionStatusWidget(String status, {TextStyle? textStyle}) {
  final formatted = formattedStatus(status.trim());
  return commonStatusWidget(
    status: formatted,
    config: materialRequisitionStatusConfig,
    textStyle: textStyle ?? AppTextStyle.ts10M(),
  );
}
