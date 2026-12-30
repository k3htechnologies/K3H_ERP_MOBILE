part of 'invoice_cubit.dart';

final class InvoiceState extends BaseState {
  final List<InvoiceSummaryModel> invoiceSummaryList;
  final List<MaterialRequisitionPaymentModel> paymentList;
  final List<GRNModel> grnList;
  final Map<int, List<InvoiceModel>> invoicesByGrn;
  final Set<int> loadingGrnIds;
  final int totalNumberOfRecord;

  const InvoiceState({
    super.isLoading,
    required this.invoiceSummaryList,
    required this.paymentList,
    required this.grnList,
    required this.invoicesByGrn,
    required this.loadingGrnIds,
    required this.totalNumberOfRecord,
  });

  factory InvoiceState.initial() => const InvoiceState(
    invoiceSummaryList: [],
    paymentList: [],
    grnList: [],
    invoicesByGrn: {},
    loadingGrnIds: {},
    totalNumberOfRecord: 0,
  );

  InvoiceState copyWith({
    bool? isLoading,
    List<InvoiceSummaryModel>? invoiceSummaryList,
    List<MaterialRequisitionPaymentModel>? paymentList,
    List<GRNModel>? grnList,
    Map<int, List<InvoiceModel>>? invoicesByGrn,
    Set<int>? loadingGrnIds,
    int? totalNumberOfRecord,
  }) {
    return InvoiceState(
      isLoading: isLoading ?? this.isLoading,
      invoiceSummaryList: invoiceSummaryList ?? this.invoiceSummaryList,
      paymentList: paymentList ?? this.paymentList,
      grnList: grnList ?? this.grnList,
      invoicesByGrn: invoicesByGrn ?? this.invoicesByGrn,
      loadingGrnIds: loadingGrnIds ?? this.loadingGrnIds,
      totalNumberOfRecord: totalNumberOfRecord ?? this.totalNumberOfRecord,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    invoiceSummaryList,
    paymentList,
    grnList,
    invoicesByGrn,
    loadingGrnIds,
    totalNumberOfRecord,
  ];
}
