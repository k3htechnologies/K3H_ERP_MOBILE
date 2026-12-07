import 'package:k3h_erp_app/features/crm/crm_pay_track/pay_track/data/model/pay_track.model.dart';
import 'package:k3h_erp_app/features/crm/crm_pay_track/pay_track/data/model/pay_track_summary.model.dart';
import 'package:intl/intl.dart';




extension IndianCurrencyExtension on num {
  String toIndianCurrency() {
    final formatted = abs()._format();
    return isNegative && formatted != '0.00' && formatted != '0'
        ? '-₹ $formatted'
        : '₹ $formatted';
  }

  String addCommas() {
    final formatted = abs()._format();
    return isNegative && formatted != '0.00' && formatted != '0'
        ? '-$formatted'
        : formatted;
  }

  String _format() {
    final bool hasDecimal = this % 1 != 0;
    final String numberStr =
        hasDecimal ? toStringAsFixed(2) : toInt().toString();

    final parts = numberStr.split('.');
    final String integerPart = parts[0];
    final String decimalPart = parts.length > 1 ? '.${parts[1]}' : '';

    if (integerPart.length <= 3) return '$integerPart$decimalPart';

    final String lastThree = integerPart.substring(integerPart.length - 3);
    final String remaining = integerPart.substring(0, integerPart.length - 3);

    final String grouped = remaining.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{2})+(?!\d))'),
      (match) => '${match[1]},',
    );

    return '$grouped,$lastThree$decimalPart';
  }
}

extension DateFormattingExtension on DateTime? {
  String? get apiDate {
    if (this == null) return "";
    return DateFormat('yyyy-MM-dd').format(this!);
  }
}

extension PayTrackExtension on PayTrackModel {
  PayTrackSummary get summary {
    final items = [
      PayTrackSummaryItem(
        type: "Stamp Duty",
        total: stampDutyAmount,
        paid: receivedStampDutyAmount,
      ),
      PayTrackSummaryItem(
        type: "Registration Fees",
        total: registrationFees,
        paid: receivedRegistrationFees,
      ),
      PayTrackSummaryItem(
        type: "Agreement Value (Without TDS)",
        total: agreementValue - agreementValueTds,
        paid: receivedAgreementValue,
      ),
      PayTrackSummaryItem(
        type: "Agreement Value GST",
        total: agreementValueGstAmount,
        paid: receivedAgreementValueGstAmount,
      ),
      PayTrackSummaryItem(
        type: "Agreement Value TDS",
        total: agreementValueTds,
        paid: receivedAgreementValueTds,
      ),
      PayTrackSummaryItem(
        type: "Other Charges Value",
        total: otherChargesAmount,
        paid: receivedOtherChargesAmount,
      ),
      PayTrackSummaryItem(
        type: "Other Charges GST",
        total: otherChargesGstAmount,
        paid: receivedOtherChargesGstAmount,
      ),
    ];

    final totalAmount = items.fold<double>(0, (sum, item) => sum + item.total);

    final totalPaidAmount = items.fold<double>(
      0,
      (sum, item) => sum + item.paid,
    );

    final totalPendingAmount = items.fold<double>(
      0,
      (sum, item) => sum + item.pending,
    );

    return PayTrackSummary(
      items: items,
      totalAmount: totalAmount,
      totalPaidAmount: totalPaidAmount,
      totalPendingAmount: totalPendingAmount,
    );
  }
}
