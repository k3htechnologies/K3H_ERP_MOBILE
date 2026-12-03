import 'package:k3h_erp_app/core/base_state.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/quotation/data/model/quotation.model.dart';

final class QuotationState extends BaseState {
  final List<VendorQuotationModel> vendorQuotationList;
  final VendorQuotationModel? selectedVendorQuotation;
  final bool isSaving;

  const QuotationState({
    super.isLoading,
    required this.vendorQuotationList,
    this.selectedVendorQuotation,
    this.isSaving = false,
  });

  factory QuotationState.initial() => QuotationState(vendorQuotationList: []);

  QuotationState copyWith({
    List<VendorQuotationModel>? vendorQuotationList,
    VendorQuotationModel? selectedVendorQuotation,
    bool clearSelectedVendorQuotation =
        false, // copyWith can't set null otherwise
    bool? isLoading,
    bool? isSaving,
  }) {
    return QuotationState(
      vendorQuotationList: vendorQuotationList ?? this.vendorQuotationList,
      selectedVendorQuotation:
          clearSelectedVendorQuotation
              ? null
              : (selectedVendorQuotation ?? this.selectedVendorQuotation),
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    vendorQuotationList,
    selectedVendorQuotation,
    isSaving,
  ];
}
