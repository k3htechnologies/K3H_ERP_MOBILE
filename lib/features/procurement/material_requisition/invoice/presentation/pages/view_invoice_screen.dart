import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k3h_erp_app/core/route_authorization.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/grn/data/model/grn.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/data/model/invoice.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/data/model/invoice_summary.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/presentation/cubit/invoice_cubit.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/presentation/pages/widgets/challan_card.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/presentation/pages/widgets/vendor_card.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/presentation/cubit/material_requisition_cubit.dart';
import 'package:k3h_erp_app/routes/app_routes.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/widgets/app_bar/custom_app_bar_with_back_button.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_button.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';

class ViewInvoiceScreen extends StatefulWidget {
  final InvoiceSummaryModel invoiceSummaryModel;
  const ViewInvoiceScreen({super.key, required this.invoiceSummaryModel});

  @override
  State<ViewInvoiceScreen> createState() => _ViewInvoiceScreenState();
}

class _ViewInvoiceScreenState extends State<ViewInvoiceScreen> {
  late final InvoiceCubit _invoiceCubit;

  @override
  void initState() {
    super.initState();
    _invoiceCubit = context.read<InvoiceCubit>();
    _loadGrnList();
  }

  Future<void> _loadGrnList({bool showLoader = false}) async {
    final overview =
        context
            .read<MaterialRequisitionCubit>()
            .state
            .materialRequisitionOverview;
    await _invoiceCubit.getGrnList(
      context: context,
      materialRequisitionId: widget.invoiceSummaryModel.materialRequisitionId,
      projectId: overview?.projectId ?? 0,
      uniquekey: overview?.uniquekey ?? "",
      showLoader: showLoader,
    );
  }

  Future<void> _openAddInvoice(GRNModel grn) async {
    final isAdded = await goRouter.pushNamed(
      AppRoutes.addInvoice,
      extra: {
        "vendor": widget.invoiceSummaryModel,
        "grn": grn,
        "projectId": grn.projectId,
      },
    );

    if (!mounted || isAdded != true) return;
    await _loadGrnList(showLoader: true);
  }

  Widget? _buildGrnAction(GRNModel grn, {required bool isMrClosed}) {
    if (grn.isInvoicePaymentCompleted) {
      return CustomButton(
        onPressed: () {
          // TODO: navigate to Invoice Payment
        },
        backgroundColor: AppColor.primary,
        text: "View Payment",
      );
    }

    if (isMrClosed) return null;

    if (grn.isInvoiceCreated == false) {
      final isPoPaid = widget.invoiceSummaryModel.poPendingAmount <= 0;

      return CustomButton(
        isDisable: isPoPaid,
        onPressed: () {
          if (isPoPaid) return;
          _openAddInvoice(grn);
        },
        backgroundColor: AppColor.primary,
        text: "Add Invoice",
      );
    }

    if (grn.isInvoiceCreated == true &&
        grn.approvalStatus.toUpperCase() == "APPROVED") {
      return CustomButton(
        onPressed: () {
          // TODO: navigate to Invoice Payment
        },
        backgroundColor: const Color(0xFF00A400),
        text: "Make Payment",
      );
    }

    return null;
  }

  Future<void> _openInvoiceForm(GRNModel grn, {InvoiceModel? invoice}) async {
    final isSaved = await goRouter.pushNamed(
      AppRoutes.addInvoice,
      extra: {
        "vendor": widget.invoiceSummaryModel,
        "grn": grn,
        "projectId": grn.projectId,
        "invoice": invoice,
      },
    );

    if (!mounted || isSaved != true) return;
    await _loadGrnList();
  }

  @override
  Widget build(BuildContext context) {
    final vendor = widget.invoiceSummaryModel;
    final overview =
        context
            .watch<MaterialRequisitionCubit>()
            .state
            .materialRequisitionOverview;
    final isMrClosed = const [
      "COMPLETED",
      "CLOSED",
    ].contains(overview?.materialRequisitionStatus.toUpperCase());

    return Scaffold(
      appBar: CustomAppBarWithBackButton(
        screenTitle: "Invoice",
        authorization: AuthorizationModel(),
      ),
      body: LayoutBuilder(
        builder:
            (context, constraints) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Column(
                    spacing: 10,
                    children: [
                      BlocBuilder<
                        MaterialRequisitionCubit,
                        MaterialRequisitionState
                      >(
                        builder: (context, state) {
                          final overview = state.materialRequisitionOverview!;
                          return RichText(
                            text: TextSpan(
                              style: AppTextStyle.ts14M(color: AppColor.black),
                              children: [
                                TextSpan(text: overview.systemGeneratedCode),
                                const TextSpan(text: " > "),
                                TextSpan(
                                  text: overview.projectName,
                                  style: AppTextStyle.ts14M(
                                    color: AppColor.grey,
                                  ),
                                ),
                                const TextSpan(text: " > "),
                                TextSpan(
                                  text: overview.materialRequisitionStatus,
                                  style: AppTextStyle.ts14M(
                                    color: AppColor.grey,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: constraints.maxHeight * 0.55,
                        ),
                        child: SingleChildScrollView(
                          child: VendorCard(vendor: vendor),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                  child: Text("Challans", style: AppTextStyle.ts14SB()),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadGrnList,
                    child: BlocBuilder<InvoiceCubit, InvoiceState>(
                      buildWhen:
                          (previous, current) =>
                              previous.isLoading != current.isLoading ||
                              previous.grnList != current.grnList,
                      builder: (context, state) {
                        final isLoading = state.isLoading ?? false;

                        final challans =
                            state.grnList
                                .where(
                                  (g) =>
                                      g.vendorId == vendor.vendorId &&
                                      (g.poSystemGeneratedCode.isEmpty ||
                                          g.poSystemGeneratedCode ==
                                              vendor.poSystemGeneratedCode),
                                )
                                .toList();

                        return CustomScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          slivers: [
                            if (isLoading && challans.isEmpty)
                              // TODO: LOADER ISSUE
                              SliverFillRemaining(
                                hasScrollBody: false,
                                child: Center(child: loader()),
                              )
                            else if (challans.isEmpty)
                              SliverFillRemaining(
                                hasScrollBody: false,
                                child: Center(
                                  child: noDataWidget(
                                    message:
                                        "No challans found for this vendor",
                                  ),
                                ),
                              )
                            else
                              SliverPadding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  0,
                                  16,
                                  24,
                                ),
                                sliver: SliverList.builder(
                                  itemCount: challans.length,
                                  itemBuilder: (context, index) {
                                    final grn = challans[index];
                                    return ChallanCard(
                                      key: ValueKey(
                                        grn.materialRequisitionGrnId,
                                      ),
                                      grn: grn,
                                      projectId: overview?.projectId ?? 0,
                                      materialRequisitionId:
                                          vendor.materialRequisitionId,
                                      onChanged: _loadGrnList,
                                      action: _buildGrnAction(
                                        grn,
                                        isMrClosed: isMrClosed,
                                      ),
                                      onEditInvoice:
                                          (invoice) => _openInvoiceForm(
                                            grn,
                                            invoice: invoice,
                                          ),
                                    );
                                  },
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
      ),
    );
  }
}
