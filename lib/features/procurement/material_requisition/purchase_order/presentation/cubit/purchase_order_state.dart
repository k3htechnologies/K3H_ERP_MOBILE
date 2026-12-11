part of 'purchase_order_cubit.dart';

final class PurchaseOrderState extends BaseState {
  const PurchaseOrderState({super.isLoading});
  factory PurchaseOrderState.initial() => PurchaseOrderState(isLoading: false);
  PurchaseOrderState copyWith({
    bool? isLoading,
  }) {
    return PurchaseOrderState(isLoading: isLoading ?? this.isLoading);
  }

  @override
  List<Object?> get props => [isLoading];
}
