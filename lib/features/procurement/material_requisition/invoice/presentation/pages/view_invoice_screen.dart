import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k3h_erp_app/core/route_authorization.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/grn/data/model/grn.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/data/model/invoice_summary.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/presentation/cubit/invoice_cubit.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/presentation/pages/widgets/challan_card.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/presentation/pages/widgets/vendor_card.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/presentation/cubit/material_requisition_cubit.dart';
import 'package:k3h_erp_app/routes/app_routes.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/widgets/app_bar/custom_app_bar_with_back_button.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_button.dart';
import 'package:k3h_erp_app/widgets/custom_click_to_contact_widget.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';
import 'package:k3h_erp_app/widgets/expansion_tile/custom_expansion_tile.dart';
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

  Future<void> _loadGrnList() async {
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
    );
  }

  Widget? _buildGrnAction(GRNModel grn, {required bool isMrClosed}) {
    if (isMrClosed) return _viewPaymentButton(grn);

    if (grn.isInvoiceCreated == false) {
      final isPoPaid = widget.invoiceSummaryModel.poPendingAmount <= 0;

      return CustomButton(
        isDisable: isPoPaid,
        onPressed: () {
          if (isPoPaid) return;
          // TODO: navigate to Add Invoice using the GRN id
          goRouter.pushNamed(
            AppRoutes.addInvoice,
            extra: {
              "vendor": widget.invoiceSummaryModel,
              "grn": grn,
              "projectId": grn.projectId,
            },
          );
        },
        backgroundColor: AppColor.primary,
        text: "Add Invoice",
      );
    }

    if (grn.isInvoiceCreated == true) {
      if (grn.isInvoicePaymentCompleted == true) return _viewPaymentButton(grn);

      if (grn.isInvoicePaymentCompleted == false &&
          grn.approvalStatus.toUpperCase() == "APPROVED") {
        return CustomButton(
          onPressed: () {
            // TODO: navigate to Invoice Payment
          },
          backgroundColor: const Color(0xFF00A400),
          text: "Make Payment",
        );
      }
    }

    return null;
  }

  Widget _viewPaymentButton(GRNModel grn) {
    return CustomButton(
      onPressed: () {
        // TODO: navigate to Invoice Payment
      },
      backgroundColor: AppColor.primary,
      text: "View Payment",
    );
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
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: constraints.maxHeight * 0.55,
                    ),
                    child: SingleChildScrollView(
                      child: VendorCard(vendor: vendor),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                  child: Text("Challans", style: AppTextStyle.ts14SB()),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadGrnList,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      child: _challanList(
                        projectId: overview?.projectId ?? 0,
                        isMrClosed: isMrClosed,
                      ),
                    ),
                  ),
                ),
              ],
            ),
      ),
    );
  }

  Widget _challanList({required int projectId, required bool isMrClosed}) {
    final vendor = widget.invoiceSummaryModel;

    return BlocBuilder<InvoiceCubit, InvoiceState>(
      buildWhen:
          (previous, current) =>
              previous.isLoading != current.isLoading ||
              previous.grnList != current.grnList,
      builder: (context, state) {
        if (state.isLoading ?? false) {
          return const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          );
        }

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

        if (challans.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(32),
            child: Center(
              child: noDataWidget(message: "No challans found for this vendor"),
            ),
          );
        }

        return Column(
          children: [
            for (final grn in challans)
              ChallanCard(
                key: ValueKey(grn.materialRequisitionGrnId),
                grn: grn,
                projectId: projectId,
                materialRequisitionId: vendor.materialRequisitionId,
                onChanged: _loadGrnList,
                action: _buildGrnAction(grn, isMrClosed: isMrClosed),
              ),
          ],
        );
      },
    );
  }

  Widget _amount(String title, double value) {
    return buildColumnTitleValue(
      title: title,
      titleTextStyle: AppTextStyle.ts12R(color: AppColor.grey),
      value: value.toIndianCurrency(),
      valueTextStyle: AppTextStyle.ts14SB(),
    );
  }

  String _dash(String value) => value.isEmpty ? "-" : value;
}
