part of 'grn_cubit.dart';

final class GrnState extends BaseState {
  final List<GRNModel> grnList;
  final List<MaterialRequisitionDetailGrnDatum> materialList;
  final String searchText;

  const GrnState({
    super.isLoading,
    required this.grnList,
    required this.materialList,
    this.searchText = '',
  });

  factory GrnState.initial() =>
      const GrnState(grnList: [], materialList: [], searchText: '');

  List<GRNModel> get filteredGRNList {
    final q = searchText.trim().toLowerCase();
    if (q.isEmpty) return grnList;

    return grnList
        .where((g) => (g.challanNumber).toLowerCase().contains(q))
        .toList();
  }

  GrnState copyWith({
    List<GRNModel>? grnList,
    List<MaterialRequisitionDetailGrnDatum>? materialList,
    String? searchText,
    bool? isLoading,
  }) {
    return GrnState(
      grnList: grnList ?? this.grnList,
      materialList: materialList ?? this.materialList,
      searchText: searchText ?? this.searchText,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [isLoading, grnList, materialList, searchText];
}
