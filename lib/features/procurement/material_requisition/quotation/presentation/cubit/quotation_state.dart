import 'package:k3h_erp_app/core/base_state.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/quotation/data/model/quotation.model.dart';

final class QuotationState extends BaseState {
  final List<VendorQuotationModel> vendorQuotationList;
  final VendorQuotationModel? selectedVendorQuotation;

  const QuotationState({
    super.isLoading,
    required this.vendorQuotationList,
    this.selectedVendorQuotation,
  });

  factory QuotationState.initial() => QuotationState(vendorQuotationList: []);

  QuotationState copyWith({
    List<VendorQuotationModel>? vendorQuotationList,
    VendorQuotationModel? selectedVendorQuotation,
    bool clearSelectedVendorQuotation = false,
    bool? isLoading,
  }) {
    return QuotationState(
      vendorQuotationList: vendorQuotationList ?? this.vendorQuotationList,
      selectedVendorQuotation:
          clearSelectedVendorQuotation
              ? null
              : (selectedVendorQuotation ?? this.selectedVendorQuotation),
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    vendorQuotationList,
    selectedVendorQuotation,
  ];
}
