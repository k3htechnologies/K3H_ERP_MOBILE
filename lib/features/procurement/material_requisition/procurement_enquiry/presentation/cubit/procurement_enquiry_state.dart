import 'package:k3h_erp_app/core/base_state.dart';
import 'package:k3h_erp_app/features/vendor_management/data/model/vendor.model.dart';

final class ProcurementEnquiryState extends BaseState {
  final List<VendorModel> vendorList;
  final String searchText;

  const ProcurementEnquiryState({
    super.isLoading,
    required this.vendorList,
    this.searchText = '',
  });

  factory ProcurementEnquiryState.initial() =>
      ProcurementEnquiryState(vendorList: [], searchText: '');
  ProcurementEnquiryState copyWith({
    List<VendorModel>? vendorList,
    bool? isLoading,
    String? searchText,
  }) {
    return ProcurementEnquiryState(
      vendorList: vendorList ?? this.vendorList,
      isLoading: isLoading ?? this.isLoading,
      searchText: searchText ?? this.searchText,
    );
  }

  @override
  List<Object?> get props => [isLoading, vendorList, searchText];
}
