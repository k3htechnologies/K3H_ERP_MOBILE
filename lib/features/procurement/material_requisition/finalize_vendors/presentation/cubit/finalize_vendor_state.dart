part of 'finalize_vendor_cubit.dart';

final class FinalizeVendorState extends BaseState {
  final List<MaterialWiseQuotationModel> materialWiseQuotationList;

  const FinalizeVendorState({
    super.isLoading,
    required this.materialWiseQuotationList,
  });

  factory FinalizeVendorState.initial() {
    return const FinalizeVendorState(
      isLoading: false,
      materialWiseQuotationList: [],
    );
  }

  FinalizeVendorState copyWith({
    bool? isLoading,
    List<MaterialWiseQuotationModel>? materialWiseQuotationList,
  }) {
    return FinalizeVendorState(
      isLoading: isLoading ?? this.isLoading,
      materialWiseQuotationList:
          materialWiseQuotationList ?? this.materialWiseQuotationList,
    );
  }

  @override
  List<Object?> get props => [isLoading, materialWiseQuotationList];
}
