part of 'invoice_cubit.dart';

final class InvoiceState extends BaseState {
  final List<InvoiceModel> invoiceList;
  final List<MaterialRequisitionPaymentModel> paymentList;
  final List<GRNModel> grnList;
  final List<InvoiceSummaryModel> invoiceSummaryList;
  final int totalNumberOfRecord;
  const InvoiceState({
    super.isLoading,
    required this.invoiceList,
    required this.paymentList,
    required this.grnList,
    required this.invoiceSummaryList,
    required this.totalNumberOfRecord,
  });
  factory InvoiceState.initial() => InvoiceState(
    invoiceList: [],
    paymentList: [],
    grnList: [],
    invoiceSummaryList: [],
    totalNumberOfRecord: 0,
  );
  InvoiceState copyWith({
    bool? isLoading,
    List<InvoiceModel>? invoiceList,
    List<MaterialRequisitionPaymentModel>? paymentList,
    List<GRNModel>? grnList,
    List<InvoiceSummaryModel>? invoiceSummaryList,
    int? totalNumberOfRecord,
  }) {
    return InvoiceState(
      isLoading: isLoading ?? this.isLoading,
      invoiceList: invoiceList ?? this.invoiceList,
      paymentList: paymentList ?? this.paymentList,
      grnList: grnList ?? this.grnList,
      invoiceSummaryList: invoiceSummaryList ?? this.invoiceSummaryList,
      totalNumberOfRecord: totalNumberOfRecord ?? this.totalNumberOfRecord,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    invoiceList,
    paymentList,
    grnList,
    invoiceSummaryList,
    totalNumberOfRecord,
  ];
}
