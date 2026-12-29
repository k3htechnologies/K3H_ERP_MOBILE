import 'dart:convert';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:k3h_erp_app/core/cubit/utils_cubit.dart';
import 'package:k3h_erp_app/core/encryption_manager.dart';
import 'package:k3h_erp_app/core/route_authorization.dart';
import 'package:k3h_erp_app/features/channel_partner_module/dar_allocation/presentation/pages/widgets/expandable_text_column.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/finalize_vendors/presentation/pages/finalize_vendor_screen.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/grn/presentation/pages/grn_screen.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/presentation/pages/invoice.screen.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/procurement_enquiry/presentation/pages/procurement_enquiry_screen.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/data/model/invoice.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/data/model/material_requisition.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/presentation/cubit/material_requisition_cubit.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/purchase_order/presentation/pages/purchase_order.screen.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/quotation/presentation/pages/quotation_screen.dart';
import 'package:k3h_erp_app/routes/app_routes.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/dialog_helper.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/widgets/app_bar/custom_app_bar_with_back_button.dart';
import 'package:k3h_erp_app/widgets/approve_reject_widget.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_button.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_icon_button.dart';
import 'package:k3h_erp_app/widgets/checkbox/custom_checkbox.dart';
import 'package:k3h_erp_app/widgets/chip_style_tab_bar.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';
import 'package:k3h_erp_app/widgets/section_card.dart';
import 'package:k3h_erp_app/widgets/text_field/custom_text_field.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../../../utils/common_enums.dart';

class ViewMaterialRequisitionScreen extends StatefulWidget {
  final int materialRequisitionId;
  final int projectId;
  final String uniquekey;
  const ViewMaterialRequisitionScreen({
    super.key,
    required this.materialRequisitionId,
    required this.projectId,
    required this.uniquekey,
  });
  @override
  State<ViewMaterialRequisitionScreen> createState() =>
      _ViewMaterialRequisitionScreenState();
}

class _ViewMaterialRequisitionScreenState
    extends State<ViewMaterialRequisitionScreen> {
  late UtilsCubit _utilsCubit;
  late MaterialRequisitionCubit _materialRequisitionCubit;
  final Set<int> selectedVendorIndex = {};
  ValueNotifier<Set<int>> selectedIdsForSplit = ValueNotifier(<int>{});
  ValueNotifier<List<InvoiceModel>> invoiceList = ValueNotifier([]);
  ValueNotifier<bool> isSplit = ValueNotifier(false);
  final Map<int, TextEditingController> _splitQtyControllers = {};
  final _splitFormKey = GlobalKey<FormState>();
  late AuthorizationModel _enquiryAuthorizationModel,
      _finalizedVendorAuthorizationModel,
      _purchaseOrderAuthorizationModel,
      _addInvoiceAuthorizationModel,
      _makePaymentAuthorizationModel;
  List<MaterialRequisitionTab> _buildTabs(MaterialRequisitionModel? overview) {
    final showTabs = overview != null && overview.approvalStatus != 'Pending';
    return [
      MaterialRequisitionTab.details,
      if (showTabs) ...[
        if (_enquiryAuthorizationModel.isView) MaterialRequisitionTab.enquiry,
        MaterialRequisitionTab.quotation,
        if (_finalizedVendorAuthorizationModel.isView)
          MaterialRequisitionTab.finalizeVendor,
        if (_purchaseOrderAuthorizationModel.isView)
          MaterialRequisitionTab.purchaseOrder,
        MaterialRequisitionTab.grn,
        if (_addInvoiceAuthorizationModel.isView ||
            _makePaymentAuthorizationModel.isView)
          MaterialRequisitionTab.invoice,
      ],
    ];
  }

  @override
  void initState() {
    super.initState();
    _initAuth();
    _utilsCubit = context.read<UtilsCubit>();
    _materialRequisitionCubit = context.read<MaterialRequisitionCubit>();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadOverview());
  }

  void _initAuth() {
    _enquiryAuthorizationModel =
        Authorization.routeAuthorizationMap[AppRoutes.getEnquiry] ??
        AuthorizationModel();
    _finalizedVendorAuthorizationModel =
        Authorization.routeAuthorizationMap[AppRoutes.finalizedVendor] ??
        AuthorizationModel();
    _purchaseOrderAuthorizationModel =
        Authorization.routeAuthorizationMap[AppRoutes
            .generatePurchaseOrderTab] ??
        AuthorizationModel();
    _addInvoiceAuthorizationModel =
        Authorization.routeAuthorizationMap[AppRoutes.addInvoiceTab] ??
        AuthorizationModel();
    _makePaymentAuthorizationModel =
        Authorization.routeAuthorizationMap[AppRoutes.makePayments] ??
        AuthorizationModel();
  }

  Future<void> _loadOverview({bool showOverlay = true}) async {
    if (!mounted) return;
    if (showOverlay) DialogHelper.showProcessingOverlay(context);
    try {
      await _materialRequisitionCubit.getMaterialRequisitionOverview(
        context: context,
        projectId: widget.projectId,
        materialRequisitionId: widget.materialRequisitionId,
      );
    } finally {
      if (showOverlay) if (mounted) goRouter.pop();
    }
  }

  @override
  void dispose() {
    selectedIdsForSplit.dispose();
    invoiceList.dispose();
    isSplit.dispose();
    for (final c in _splitQtyControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _canUpdateMaterialRequisitionStatus {
    final overview =
        _materialRequisitionCubit.state.materialRequisitionOverview;
    final status = overview?.materialRequisitionStatus.trim().toUpperCase();
    final approval = overview?.approvalStatus.trim().toUpperCase();
    return status != 'CLOSED' &&
        status != 'COMPLETED' &&
        approval == 'APPROVED';
  }

  Future<void> _showPopupToCloseMaterialRequisition(
    BuildContext context,
    MaterialRequisitionModel materialRequisition,
    String type,
  ) async {
    final remarkController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    await DialogHelper.showCustomDialogue(
      context,
      title: '$type Material Requisition',
      childContent: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextField(
              textController: remarkController,
              title: "Remark",
              isRequired: true,
              hint: "Enter Remark",
              minLines: 3,
              maxLines: 3,
              validator: (v) {
                if (v == null || v.isEmpty) {
                  return 'Remark is required.';
                }
                return null;
              },
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppColor.primary.withValues(alpha: 0.3),
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child:
                  type == 'Close'
                      ? Text.rich(
                        TextSpan(
                          style: AppTextStyle.ts12M(color: AppColor.grey),
                          children: [
                            TextSpan(text: 'By selecting this option, the '),
                            TextSpan(
                              text: 'Material Requisition',
                              style: AppTextStyle.ts12SB(
                                color: AppColor.black.withValues(alpha: 0.7),
                              ),
                            ),
                            TextSpan(text: ' will be marked as '),
                            TextSpan(
                              text: 'Closed',
                              style: AppTextStyle.ts12SB(
                                color: AppColor.black.withValues(alpha: 0.7),
                              ),
                            ),
                            TextSpan(text: ' and cannot be changed later.'),
                          ],
                        ),
                      )
                      : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            TextSpan(
                              style: AppTextStyle.ts12M(color: AppColor.grey),
                              children: [
                                TextSpan(
                                  text: 'By selecting this option, the ',
                                ),
                                TextSpan(
                                  text: 'Material Requisition',
                                  style: AppTextStyle.ts12SB(
                                    color: AppColor.black.withValues(
                                      alpha: 0.7,
                                    ),
                                  ),
                                ),
                                TextSpan(text: ' will be marked as '),
                                TextSpan(
                                  text: 'Completed',
                                  style: AppTextStyle.ts12SB(
                                    color: AppColor.black.withValues(
                                      alpha: 0.7,
                                    ),
                                  ),
                                ),
                                TextSpan(text: ' and cannot be changed later.'),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'The following must be completed:',
                            style: AppTextStyle.ts12M(color: AppColor.grey),
                          ),
                          const SizedBox(height: 8),
                          ...[
                            'Vendor Finalization',
                            'Vendor Finalization Approval',
                            'Purchase Order',
                            'GRN (Goods Received Note)',
                            'Invoice',
                            'Invoice Payment – Fully Paid',
                          ].map(
                            (item) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.only(
                                      left: 8,
                                      right: 10,
                                    ),
                                    child: Text(
                                      '•',
                                      style: AppTextStyle.ts12M(
                                        color: AppColor.grey,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      item,
                                      style: AppTextStyle.ts12M(
                                        color: AppColor.grey,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
            ),
          ],
        ),
      ),
      bottomSection: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          CustomButton(
            text: "$type Requisition",
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              _materialRequisitionCubit.closeCompletionMaterialRequisition(
                context: context,
                materialRequisitionModel: materialRequisition,
                closeCompletionRemark: remarkController.text.trim(),
                type: type.toUpperCase() == 'CLOSE' ? 'Closed' : 'Completed',
              );
            },
          ),
        ],
      ),
    );
    Future.delayed(const Duration(milliseconds: 500), remarkController.dispose);
  }

  void _toggleSplitMode() {
    for (final c in _splitQtyControllers.values) {
      c.clear();
    }
    selectedIdsForSplit.value = {};
    isSplit.value = !isSplit.value;
  }

  void _toggleSplitSelection(MaterialRequisitionDetailModel detail) {
    final id = detail.materialRequisitionDetailId;
    final ids = {...selectedIdsForSplit.value};
    if (!ids.remove(id)) ids.add(id);
    _splitQtyControllers[id]?.clear();
    selectedIdsForSplit.value = ids;
  }

  void splitMaterialRequisition({
    required List<MaterialRequisitionDetailModel> materialList,
    required MaterialRequisitionModel? materialRequisition,
  }) {
    final selected =
        materialList
            .where(
              (e) => selectedIdsForSplit.value.contains(
                e.materialRequisitionDetailId,
              ),
            )
            .toList();

    if (selected.isEmpty) {
      showErrorMessage(context, 'Error', 'Select at least one material.');
      return;
    }

    if (!_splitFormKey.currentState!.validate()) return;

    final quantities = <int, double>{
      for (final m in selected)
        m.materialRequisitionDetailId: double.parse(
          _splitQtyControllers[m.materialRequisitionDetailId]!.text.trim(),
        ),
    };
    DialogHelper.showCustomDialogue(
      context,
      title: "Split Material Entry",
      childContent: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: 200.h),
            child: SingleChildScrollView(
              child: Column(
                spacing: 10,
                children: [
                  for (final m in selected)
                    Row(
                      spacing: 10,
                      children: [
                        const CustomCheckBox(isSelected: true),
                        Expanded(
                          child: Text(
                            m.materialRequisitionType == 'Direct'
                                ? m.level2Name
                                : m.subMaterialName,
                            style: AppTextStyle.ts12M(),
                          ),
                        ),
                        Text(
                          '${quantities[m.materialRequisitionDetailId]?.addCommas()}',
                          style: AppTextStyle.ts12SB(),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          CustomButton(
            text: "Confirm Split",
            onPressed: () async {
              final success = await _materialRequisitionCubit
                  .splitMaterialRequisition(
                    context: context,
                    materialRequisitionId: widget.materialRequisitionId,
                    uniqueKey: widget.uniquekey,
                    projectId: widget.projectId,
                    remarks: materialRequisition?.remarks ?? "",
                    splitQuantities: quantities,
                    materialRequisitionDetailJSON: materialList,
                  );
              if (success && mounted) _toggleSplitMode();
            },
          ),
        ],
      ),
    );
  }

  TextInputFormatter _maxQuantityFormatter(num max) {
    return TextInputFormatter.withFunction((oldValue, newValue) {
      final text = newValue.text;
      if (text.isEmpty) return newValue;
      if (!RegExp(r'^\d*\.?\d{0,2}$').hasMatch(text)) return oldValue;

      return (double.tryParse(text) ?? 0) > max ? oldValue : newValue;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWithBackButton(
        screenTitle: "Material Requisition",
        authorization: AuthorizationModel(),
      ),
      body: BlocBuilder<MaterialRequisitionCubit, MaterialRequisitionState>(
        builder: (context, state) {
          final overview = state.materialRequisitionOverview;
          final tabs = _buildTabs(overview);
          return DefaultTabController(
            key: ValueKey(tabs.length),
            length: tabs.length,
            child: Builder(
              builder: (context) {
                final controller = DefaultTabController.of(context);
                return Column(
                  spacing: 12,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (overview != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 12,
                          children: [
                            RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: overview.systemGeneratedCode,
                                    style: AppTextStyle.ts14M(
                                      color: AppColor.black,
                                    ),
                                  ),
                                  TextSpan(
                                    text: " > ",
                                    style: AppTextStyle.ts14M(
                                      color: AppColor.black,
                                    ),
                                  ),
                                  TextSpan(
                                    text: overview.projectName,
                                    style: AppTextStyle.ts14M(
                                      color: AppColor.grey,
                                    ),
                                  ),
                                  TextSpan(
                                    text: " > ",
                                    style: AppTextStyle.ts14M(
                                      color: AppColor.black,
                                    ),
                                  ),
                                  TextSpan(
                                    text: overview.materialRequisitionStatus,
                                    style: AppTextStyle.ts14M(
                                      color: AppColor.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (_canUpdateMaterialRequisitionStatus)
                              Row(
                                spacing: 10,
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  CustomButton(
                                    borderColor: AppColor.darkGreen10
                                        .withValues(alpha: 0.1),
                                    backgroundColor: AppColor.darkGreen10
                                        .withValues(alpha: 0.1),
                                    textColor: AppColor.darkGreen10,
                                    text: 'Completed',
                                    onPressed: () {
                                      _showPopupToCloseMaterialRequisition(
                                        context,
                                        overview,
                                        "Complete",
                                      );
                                    },
                                  ),
                                  CustomButton(
                                    backgroundColor: AppColor.lightRed
                                        .withValues(alpha: 0.5),
                                    borderColor: AppColor.lightRed,
                                    textColor: AppColor.red,
                                    text: 'Close Requisition',
                                    onPressed: () {
                                      _showPopupToCloseMaterialRequisition(
                                        context,
                                        overview,
                                        "Close",
                                      );
                                    },
                                  ),
                                ],
                              )
                            else
                              SizedBox(),
                          ],
                        ),
                      ),
                    IgnorePointer(
                      ignoring: (state.isLoading ?? false) && overview == null,
                      child: ChipStyleTabBar(
                        controller: controller,
                        tabs: tabs.map((e) => e.title).toList(),
                        style: ChipTabBarStyle.outlined,
                        height: 40,
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: TabBarView(
                          controller: controller,
                          physics: NeverScrollableScrollPhysics(),
                          children:
                              tabs
                                  .map(
                                    (tab) => switch (tab) {
                                      MaterialRequisitionTab.details =>
                                        _overView(overview),
                                      MaterialRequisitionTab.enquiry =>
                                        ProcurementEnquiryScreen(),
                                      MaterialRequisitionTab.quotation =>
                                        QuotationScreen(overview: overview!),
                                      MaterialRequisitionTab.finalizeVendor =>
                                        FinalizeVendorScreen(
                                          overview: overview!,
                                          loadOverview:
                                              () => _loadOverview(
                                                showOverlay: false,
                                              ),
                                        ),
                                      MaterialRequisitionTab.purchaseOrder =>
                                        PurchaseOrderScreen(
                                          overview: overview!,
                                          loadOverview: _loadOverview,
                                        ),
                                      MaterialRequisitionTab.grn => GRNScreen(
                                        overview: overview!,
                                        loadOverview: _loadOverview,
                                      ),
                                      // TODO : INVOICE SCREENS
                                      MaterialRequisitionTab.invoice =>
                                        InvoiceScreen(
                                          overview: overview!,
                                          onApproveSuccess: _loadOverview,
                                        ),
                                    },
                                  )
                                  .toList(),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _overView(MaterialRequisitionModel? materialRequisition) {
    final invoices = materialRequisition?.materialRequisitionInvoiceData ?? [];
    double sum(num Function(dynamic i) pick) =>
        invoices.fold<double>(0, (total, i) => total + pick(i).toDouble());
    double payableOf(dynamic i) =>
        i.invoiceAmount -
        i.debitNoteAmount -
        i.creditNoteAmount -
        i.retentionAmount;
    final totalAmount = sum((i) => i.invoiceAmount);
    final totalPaid = sum((i) => i.invoiceAmountPaidTillDate);
    final totalTds = sum((i) => i.invoiceTDSPaidTillDate);
    final totalDebitNote = sum((i) => i.debitNoteAmount);
    final totalCreditNote = sum((i) => i.creditNoteAmount);
    final totalRetention = sum((i) => i.retentionAmount);
    final totalPayable = sum(payableOf);
    final materialList =
        materialRequisition?.materialRequisitionDetailData ?? [];
    return SingleChildScrollView(
      child: Column(
        children: [
          SectionCard(
            title: "Basic Information",
            children: [
              Row(
                spacing: 10,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildColumnTitleValue(
                    title: "MR Code",
                    value: materialRequisition?.systemGeneratedCode,
                  ),
                  buildColumnTitleValue(
                    title: "Department",
                    value: materialRequisition?.department,
                  ),
                ],
              ),
              buildColumnTitleValue(
                title: "Project Name",
                value: materialRequisition?.projectName,
                removeExpanded: true,
              ),
              buildColumnTitleValue(
                title: "Company Name",
                value: materialRequisition?.companyName,
                removeExpanded: true,
              ),
              Row(
                spacing: 10,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildColumnTitleValue(
                    title: "MR Approval Status",
                    value: materialRequisition?.approvalStatus,
                  ),
                  buildColumnTitleValue(
                    title: "Attachment",
                    value: materialRequisition?.companyPANNumber,
                    customValueWidget: CustomIconButton(
                      backgroundColor: Colors.transparent,
                      icon: Icon(
                        Icons.remove_red_eye_outlined,
                        color:
                            (materialRequisition?.attachmentsURL ?? '').isEmpty
                                ? AppColor.grey2
                                : AppColor.primary,
                        size: 18,
                      ),
                      onPressed: () {
                        if ((materialRequisition?.attachmentsURL ?? '')
                            .isNotEmpty) {
                          showFilePreviewDialog(
                            title:
                                "Attachment - ${materialRequisition?.projectName} - ${materialRequisition?.systemGeneratedCode}",
                            context,
                            (materialRequisition?.attachmentsURL ?? '').split(
                              ",",
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
              Row(
                spacing: 10,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildColumnTitleValue(
                    title: "GST Number",
                    value: materialRequisition?.companyGSTNumber,
                  ),
                  buildColumnTitleValue(
                    title: "PAN Number",
                    value: materialRequisition?.companyPANNumber,
                  ),
                ],
              ),
            ],
          ),
          ListenableBuilder(
            listenable: Listenable.merge([isSplit, selectedIdsForSplit]),

            builder:
                (_, _) => SectionCard(
                  titleTextColor: AppColor.purple700,
                  headerBackgroundColor: AppColor.lightPurpleBg2,
                  maxContentHeight: 420,
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        spacing: 10,
                        children: [
                          Text(
                            "Material Items",
                            style: AppTextStyle.ts14SB(
                              color: AppColor.purple700,
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColor.purple20,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              (materialRequisition
                                          ?.materialRequisitionDetailData
                                          .length ??
                                      0)
                                  .addCommas(),
                              style: AppTextStyle.ts14SB(
                                color: AppColor.purple700,
                              ),
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColor.lightPurple,
                              border: Border.all(
                                color: AppColor.purple700.withValues(
                                  alpha: 0.1,
                                ),
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              (materialRequisition
                                              ?.materialRequisitionDetailData ??
                                          [])
                                      .isNotEmpty
                                  ? (materialRequisition
                                              ?.materialRequisitionDetailData ??
                                          [])
                                      .first
                                      .materialRequisitionType
                                  : "",
                              style: AppTextStyle.ts10M(
                                color: AppColor.purple700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  suffix: Row(
                    spacing: 10,
                    children: [
                      if (!isSplit.value &&
                          materialList.every((m) => m.purchaseOrderURL.isEmpty))
                        CustomIconButton(
                          backgroundColor: AppColor.primary.withValues(
                            alpha: 0.15,
                          ),
                          onPressed: _toggleSplitMode,
                          icon: Icon(
                            LucideIcons.split,
                            size: 16,
                            color: AppColor.primary,
                          ),
                        ),
                      CustomIconButton(
                        backgroundColor: AppColor.lightRed.withValues(
                          alpha: 0.9,
                        ),
                        icon: Icon(
                          LucideIcons.file,
                          size: 16,
                          color: AppColor.red,
                        ),
                        onPressed: () {
                          _materialRequisitionCubit.exportOverviewPdf(context);
                        },
                      ),
                    ],
                  ),
                  footer:
                      isSplit.value
                          ? Row(
                            spacing: 10,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              CustomButton.cancel(onPressed: _toggleSplitMode),
                              CustomButton(
                                text: "Split",
                                onPressed:
                                    () => splitMaterialRequisition(
                                      materialList: materialList,
                                      materialRequisition: materialRequisition,
                                    ),
                              ),
                            ],
                          )
                          : null,
                  children: [
                    Form(
                      key: _splitFormKey,
                      child: Column(
                        children:
                            (materialRequisition?.materialRequisitionDetailData ?? []).mapIndexed((
                              i,
                              detail,
                            ) {
                              return Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColor.white,
                                  border: Border.all(color: AppColor.grey2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                margin: EdgeInsets.only(bottom: 16),
                                child: Column(
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          spacing: 8,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: Row(
                                                spacing: 8,
                                                children: [
                                                  if (isSplit.value)
                                                    CustomCheckBox(
                                                      isSelected:
                                                          selectedIdsForSplit
                                                              .value
                                                              .contains(
                                                                detail
                                                                    .materialRequisitionDetailId,
                                                              ),
                                                      onChanged:
                                                          (_) =>
                                                              _toggleSplitSelection(
                                                                detail,
                                                              ),
                                                    ),
                                                  Text(
                                                    '#${i + 1}',
                                                    style: AppTextStyle.ts10M(
                                                      color: AppColor.grey,
                                                    ),
                                                  ),
                                                  Flexible(
                                                    child: Container(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 10,
                                                            vertical: 4,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: const Color(
                                                          0xFFF0F4F9,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              6,
                                                            ),
                                                      ),
                                                      child: Text(
                                                        detail.materialRequisitionType ==
                                                                'Direct'
                                                            ? detail.level1Name
                                                            : detail
                                                                .materialName,
                                                        style:
                                                            AppTextStyle.ts14SB(
                                                              color:
                                                                  AppColor.grey,
                                                            ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: AppColor.lightBlue
                                                    .withValues(alpha: 0.6),
                                                border: Border.all(
                                                  color: AppColor.lightBlue,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(13),
                                              ),
                                              child: Text(
                                                '${detail.materialQuantity.addCommas()} ${detail.materialRequisitionType == 'Direct' ? detail.level4SubMaterialUomCode : detail.uomCode}',
                                                style: AppTextStyle.ts12SB(
                                                  color: AppColor.darkBlue,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          detail.materialRequisitionType ==
                                                  'Direct'
                                              ? detail.level2Name
                                              : detail.subMaterialName,
                                          style: AppTextStyle.ts14M(),
                                        ),
                                      ],
                                    ),
                                    if (isSplit.value) ...[
                                      Divider(
                                        height: 20,
                                        color: AppColor.dividerColor,
                                      ),
                                      CustomTextField(
                                        title: "Split Quantity",
                                        hint: "Enter Split Quantity",
                                        inputFormatterList: [
                                          _maxQuantityFormatter(
                                            detail.materialQuantity,
                                          ),
                                        ],
                                        keyboardType:
                                            TextInputType.numberWithOptions(),
                                        readOnly:
                                            !selectedIdsForSplit.value.contains(
                                              detail
                                                  .materialRequisitionDetailId,
                                            ),
                                        textController: _splitQtyControllers
                                            .putIfAbsent(
                                              detail
                                                  .materialRequisitionDetailId,
                                              () => TextEditingController(),
                                            ),
                                        bottomMargin: 0,
                                        validator: (v) {
                                          if (!selectedIdsForSplit.value
                                              .contains(
                                                detail
                                                    .materialRequisitionDetailId,
                                              )) {
                                            return null;
                                          }

                                          final qty = double.tryParse(
                                            v?.trim() ?? '',
                                          );
                                          if (qty == null || qty <= 0) {
                                            return 'Split quantity is required.';
                                          }
                                          if (qty >= detail.materialQuantity) {
                                            return 'Split quantity should be less than ${detail.materialQuantity.addCommas()}.';
                                          }
                                          return null;
                                        },
                                      ),
                                    ] else ...[
                                      verticalSpacing(height: 5),
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 12.w,
                                          vertical: 10.h,
                                        ),
                                        margin: EdgeInsets.only(bottom: 10),
                                        decoration: BoxDecoration(
                                          color: AppColor.lightGreyBackground,
                                          border: Border.all(
                                            color: AppColor.grey2,
                                            width: .5,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            if (detail
                                                    .materialRequisitionType ==
                                                'Direct') ...[
                                              buildRowTitleValue(
                                                title: "Description",
                                                singleLine: false,
                                                fixesWidth: 120,
                                                value: detail.level3Name,
                                              ),
                                              buildRowTitleValue(
                                                title: "Sub Material",
                                                fixesWidth: 120,
                                                singleLine: false,
                                                value: detail.level4Name,
                                              ),
                                            ],
                                            buildRowTitleValue(
                                              title: "Required Date",
                                              fixesWidth: 120,
                                              value: formatDateTimeAsDDMMMYYYY(
                                                detail.requiredDate,
                                              ),
                                            ),
                                            buildColumnTitleValue(
                                              title: "Vendor Status",
                                              value:
                                                  detail
                                                          .vendorCompanyName
                                                          .isEmpty
                                                      ? ""
                                                      : detail.approvalStatus,
                                              removeExpanded: true,
                                              customValueWidget:
                                                  detail
                                                          .vendorCompanyName
                                                          .isEmpty
                                                      ? null
                                                      : ApproveRejectWidget(
                                                        actionTitle:
                                                            detail
                                                                    .approvalStatus
                                                                    .isEmpty
                                                                ? "Pending"
                                                                : detail
                                                                    .approvalStatus,
                                                        showApproval: false,
                                                        popupTitle: "",
                                                        isActionAlreadyPerformed:
                                                            true,
                                                        onApprove:
                                                            (val) async {},
                                                        onReject:
                                                            (val) async {},
                                                        onThirdTap: () async {
                                                          final approvalLogHistoryList =
                                                              await _utilsCubit.getApprovalLogHistory(
                                                                context:
                                                                    context,
                                                                projectId:
                                                                    widget
                                                                        .projectId,
                                                                id:
                                                                    widget
                                                                        .materialRequisitionId,
                                                                subId:
                                                                    detail
                                                                        .materialRequisitionDetailId,
                                                                subSubId:
                                                                    detail
                                                                        .vendorId,
                                                                moduleName:
                                                                    "FINALIZE VENDOR APPROVAL",
                                                              );
                                                          if (context.mounted) {
                                                            goRouter.pushNamed(
                                                              AppRoutes
                                                                  .approvalLogHistory,
                                                              queryParameters: {
                                                                "subTitle": Uri.encodeComponent(
                                                                  EncryptionManager.encryptData(
                                                                    "${detail.vendorName} ${detail.amount > 0 ? " > ${detail.amount.toIndianCurrency()}" : ""}",
                                                                  ),
                                                                ),
                                                                "title": Uri.encodeComponent(
                                                                  EncryptionManager.encryptData(
                                                                    "Finalize Vendor Log History",
                                                                  ),
                                                                ),
                                                                "approvalList": Uri.encodeComponent(
                                                                  EncryptionManager.encryptData(
                                                                    jsonEncode(
                                                                      approvalLogHistoryList
                                                                          .map(
                                                                            (
                                                                              e,
                                                                            ) =>
                                                                                e.toJson(),
                                                                          )
                                                                          .toList(),
                                                                    ),
                                                                  ),
                                                                ),
                                                              },
                                                            );
                                                          }
                                                        },
                                                      ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      infoCard(
                                        titleWidget: Column(
                                          spacing: 10,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              spacing: 4,
                                              children: [
                                                Text(
                                                  detail
                                                          .vendorCompanyName
                                                          .isEmpty
                                                      ? "Vendor Not Finalized"
                                                      : detail
                                                          .vendorCompanyName,
                                                  style: AppTextStyle.ts14M(),
                                                ),
                                                if (detail
                                                    .vendorName
                                                    .isNotEmpty)
                                                  vendorNameTile(
                                                    vendorName:
                                                        detail.vendorName,
                                                  ),
                                              ],
                                            ),
                                            Divider(
                                              height: 1,
                                              color: AppColor.dividerColor,
                                            ),
                                          ],
                                        ),
                                        bgColor: AppColor.lightGreyBackground,
                                        borderColor: AppColor.grey2,
                                        [
                                          {
                                            "title": "PO Code",
                                            "value":
                                                detail.poSystemGeneratedCode,
                                          },
                                          {
                                            "title": "PO",
                                            "value": detail.purchaseOrderURL,
                                            "widget": CustomIconButton(
                                              backgroundColor:
                                                  Colors.transparent,
                                              icon: Icon(
                                                Icons.remove_red_eye_outlined,
                                                color:
                                                    detail
                                                            .purchaseOrderURL
                                                            .isEmpty
                                                        ? AppColor.grey2
                                                        : AppColor.primary,
                                                size: 18,
                                              ),
                                              onPressed: () {
                                                if (detail
                                                    .purchaseOrderURL
                                                    .isNotEmpty) {
                                                  showFilePreviewDialog(
                                                    title: "PO Document",
                                                    context,
                                                    detail.purchaseOrderURL
                                                        .split(","),
                                                  );
                                                }
                                              },
                                            ),
                                          },
                                          {
                                            "title": "Amount",
                                            "value":
                                                detail.amount
                                                    .toIndianCurrency(),
                                          },
                                          {
                                            "title": "Service Charges",
                                            "value":
                                                detail
                                                    .totalVendorServicesExtraCharges
                                                    .toIndianCurrency(),
                                          },
                                          {
                                            "title": "Received Quantity (GRN)",
                                            "value":
                                                "${detail.materialReceivedQuantityTillDate.addCommas()} ${detail.materialRequisitionType == 'Direct' ? detail.level4SubMaterialUomCode : detail.uomCode}",
                                          },
                                          {"spacer": true},
                                          {
                                            "title": "PO Created By / Date",
                                            "value":
                                                "${detail.purchaseOrderCreatedBy} - ${formatDate(detail.purchaseOrderCreatedDate)}",
                                          },
                                        ],
                                      ),
                                      Container(
                                        width: double.infinity,
                                        margin: EdgeInsets.only(top: 10),
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 12.w,
                                          vertical: 10.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColor.lightGreyBackground,
                                          border: Border.all(
                                            color: AppColor.grey2,
                                            width: .5,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: ExpandableTextColumn(
                                          title: "Remark",
                                          value: detail.remark,
                                          titleTextStyle: AppTextStyle.ts12M(
                                            color: AppColor.grey,
                                          ),
                                          splitByComma: false,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            }).toList(),
                      ),
                    ),
                  ],
                ),
          ),
          SectionCard(
            title: "Remark",
            titleTextColor: AppColor.darkGreen10,
            maxContentHeight: 300,
            headerBackgroundColor: AppColor.darkGreen10.withValues(alpha: 0.1),
            children: [
              buildColumnTitleValue(
                title: "Remark",
                value: materialRequisition?.remarks,
                removeExpanded: true,
              ),
            ],
          ),
          SectionCard(
            title: "Invoice Details",
            titleTextColor: AppColor.red,
            headerBackgroundColor: AppColor.lightRed.withValues(alpha: 0.5),
            children: [
              if (invoices.isNotEmpty)
                Column(
                  spacing: 12,
                  children: [
                    infoCard(
                      borderColor: AppColor.grey2.withValues(alpha: 0.6),
                      bgColor: AppColor.lightGreyBackground,
                      [
                        {
                          "title": "Total Amount",
                          "value": totalAmount.toIndianCurrency(),
                        },
                        {
                          "title": "Total Paid",
                          "value": totalPaid.toIndianCurrency(),
                        },
                        {
                          "title": "Total TDS",
                          "value": totalTds.toIndianCurrency(),
                        },
                        {
                          "title": "Total Debit Note",
                          "value": totalDebitNote.toIndianCurrency(),
                        },
                        {
                          "title": "Total Credit Note",
                          "value": totalCreditNote.toIndianCurrency(),
                        },
                        {
                          "title": "Total Retention",
                          "value": totalRetention.toIndianCurrency(),
                        },
                        {
                          "title": "Total Payable",
                          "value": totalPayable.toIndianCurrency(),
                        },
                      ],
                    ),
                    if (materialRequisition
                            ?.materialRequisitionInvoiceData
                            .isNotEmpty ??
                        false)
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 500),
                        child: SingleChildScrollView(
                          child: Column(
                            children:
                                (materialRequisition
                                            ?.materialRequisitionInvoiceData ??
                                        [])
                                    .map((invoice) {
                                      return Container(
                                        width: double.infinity,
                                        margin: const EdgeInsets.only(
                                          bottom: 16,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 13,
                                          vertical: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          border: Border.all(
                                            color: const Color(0xFFD3DCE9),
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              invoice.vendorCompanyName,
                                              style: AppTextStyle.ts14M(),
                                            ),
                                            const SizedBox(height: 5),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 7,
                                                    vertical: 3,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFEAF1FF),
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                invoice.vendorName,
                                                style: AppTextStyle.ts12M(
                                                  color: AppColor.primary,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 10),
                                            const Divider(
                                              color: AppColor.dividerColor,
                                              height: 1,
                                            ),
                                            buildRowTitleValue(
                                              singleLine: false,
                                              title: 'Invoice Number',
                                              value: invoice.invoiceNumber,
                                            ),
                                            const Divider(
                                              color: AppColor.dividerColor,
                                              height: 10,
                                            ),
                                            buildRowTitleValue(
                                              singleLine: false,
                                              title: 'Invoice',
                                              value: '',
                                              customValueWidget: CustomIconButton(
                                                backgroundColor: AppColor.white,
                                                icon: Icon(
                                                  Icons.visibility_outlined,
                                                  size: 18,
                                                  color:
                                                      invoice
                                                              .uploadInvoiceURL
                                                              .isNotEmpty
                                                          ? AppColor.primary
                                                          : AppColor.grey2,
                                                ),
                                                onPressed: () {
                                                  if (invoice
                                                      .uploadInvoiceURL
                                                      .isNotEmpty) {
                                                    showFilePreviewDialog(
                                                      context,
                                                      title: "Invoice Document",
                                                      invoice.uploadInvoiceURL
                                                          .split(','),
                                                    );
                                                  }
                                                },
                                              ),
                                            ),
                                            const Divider(
                                              color: AppColor.dividerColor,
                                              height: 10,
                                            ),
                                            buildRowTitleValue(
                                              singleLine: false,
                                              title: 'Proforma',
                                              value: '',
                                              customValueWidget: CustomIconButton(
                                                backgroundColor: AppColor.white,
                                                icon: Icon(
                                                  Icons.visibility_outlined,
                                                  size: 18,
                                                  color:
                                                      invoice
                                                              .performaInvoiceURL
                                                              .isNotEmpty
                                                          ? AppColor.primary
                                                          : AppColor.grey2,
                                                ),
                                                onPressed: () {
                                                  if (invoice
                                                      .performaInvoiceURL
                                                      .isNotEmpty) {
                                                    showFilePreviewDialog(
                                                      context,
                                                      title:
                                                          "Proforma Document",
                                                      invoice.uploadInvoiceURL
                                                          .split(','),
                                                    );
                                                  }
                                                },
                                              ),
                                            ),
                                            const Divider(
                                              color: AppColor.dividerColor,
                                              height: 10,
                                            ),
                                            buildRowTitleValue(
                                              singleLine: false,
                                              title: 'Amount',
                                              value:
                                                  invoice.invoiceAmount
                                                      .toIndianCurrency(),
                                            ),
                                            const Divider(
                                              color: AppColor.dividerColor,
                                              height: 10,
                                            ),
                                            buildRowTitleValue(
                                              singleLine: false,
                                              title: 'Paid',
                                              value:
                                                  invoice
                                                      .invoiceAmountPaidTillDate
                                                      .toIndianCurrency(),
                                            ),
                                            const Divider(
                                              color: AppColor.dividerColor,
                                              height: 10,
                                            ),
                                            buildRowTitleValue(
                                              singleLine: false,
                                              title: 'TDS',
                                              value:
                                                  invoice.invoiceTDSPaidTillDate
                                                      .toIndianCurrency(),
                                            ),
                                            const Divider(
                                              color: AppColor.dividerColor,
                                              height: 10,
                                            ),
                                            buildRowTitleValue(
                                              singleLine: false,
                                              title: 'Debit Note',
                                              value:
                                                  invoice.debitNoteAmount
                                                      .toIndianCurrency(),
                                              customValueWidget:
                                                  buildDocumentRow(
                                                    context: context,
                                                    docNumber:
                                                        invoice.debitNoteAmount
                                                            .toIndianCurrency(),
                                                    url: invoice.debitNoteURL,
                                                    title:
                                                        "Debit Note Document",
                                                  ),
                                            ),
                                            const Divider(
                                              color: AppColor.dividerColor,
                                              height: 10,
                                            ),
                                            buildRowTitleValue(
                                              singleLine: false,
                                              title: 'Credit Note',
                                              value:
                                                  invoice.creditNoteAmount
                                                      .toIndianCurrency(),
                                              customValueWidget:
                                                  buildDocumentRow(
                                                    context: context,
                                                    docNumber:
                                                        invoice.creditNoteAmount
                                                            .toIndianCurrency(),
                                                    url: invoice.creditNoteURL,
                                                    title:
                                                        "Credit Note Document",
                                                  ),
                                            ),
                                            const Divider(
                                              color: AppColor.dividerColor,
                                              height: 10,
                                            ),
                                            buildRowTitleValue(
                                              singleLine: false,
                                              title: 'Retention',
                                              value:
                                                  invoice.invoiceTDSPaidTillDate
                                                      .toIndianCurrency(),
                                            ),
                                            const Divider(
                                              color: AppColor.dividerColor,
                                              height: 10,
                                            ),
                                            buildRowTitleValue(
                                              singleLine: false,
                                              title: 'Payable',
                                              value:
                                                  invoice.invoiceTDSPaidTillDate
                                                      .toIndianCurrency(),
                                            ),
                                            const Divider(
                                              color: AppColor.dividerColor,
                                              height: 10,
                                            ),
                                            buildRowTitleValue(
                                              singleLine: false,
                                              title: 'Invoice Date',
                                              value:
                                                  invoice.invoiceDate != null
                                                      ? formatDateTimeAsDDMMMYYYY(
                                                        invoice.invoiceDate,
                                                      )
                                                      : "-",
                                            ),
                                            const Divider(
                                              color: AppColor.dividerColor,
                                              height: 10,
                                            ),
                                            buildRowTitleValue(
                                              singleLine: false,
                                              title: 'Invoice Due Date',
                                              value:
                                                  invoice.invoiceDueDate != null
                                                      ? formatDateTimeAsDDMMMYYYY(
                                                        invoice.invoiceDueDate,
                                                      )
                                                      : "-",
                                            ),
                                            const Divider(
                                              color: AppColor.dividerColor,
                                              height: 10,
                                            ),
                                            buildColumnTitleValue(
                                              title: "Invoice Status",
                                              removeExpanded: true,
                                              value: invoice.invoiceStatus,
                                              customValueWidget: ApproveRejectWidget(
                                                actionTitle:
                                                    invoice
                                                            .invoiceStatus
                                                            .isEmpty
                                                        ? "Pending"
                                                        : invoice.invoiceStatus,
                                                showApproval: false,
                                                popupTitle: "",
                                                isActionAlreadyPerformed: true,
                                                onApprove: (val) async {},
                                                onReject: (val) async {},
                                                onThirdTap: () async {
                                                  final approvalLogHistoryList =
                                                      await _utilsCubit
                                                          .getApprovalLogHistory(
                                                            context: context,
                                                            projectId:
                                                                widget
                                                                    .projectId,
                                                            id:
                                                                widget
                                                                    .materialRequisitionId,
                                                            subId:
                                                                invoice
                                                                    .materialRequisitionInvoiceId,
                                                            moduleName:
                                                                "INVOICE APPROVAL",
                                                          );
                                                  if (context.mounted) {
                                                    goRouter.pushNamed(
                                                      AppRoutes
                                                          .approvalLogHistory,
                                                      queryParameters: {
                                                        "subTitle": Uri.encodeComponent(
                                                          EncryptionManager.encryptData(
                                                            "${invoice.invoiceNumber} ${invoice.invoiceAmount > 0 ? " > ${invoice.invoiceAmount.toIndianCurrency()}" : ""}",
                                                          ),
                                                        ),
                                                        "title": Uri.encodeComponent(
                                                          EncryptionManager.encryptData(
                                                            "Invoice Approval Log History",
                                                          ),
                                                        ),
                                                        "approvalList": Uri.encodeComponent(
                                                          EncryptionManager.encryptData(
                                                            jsonEncode(
                                                              approvalLogHistoryList
                                                                  .map(
                                                                    (e) =>
                                                                        e.toJson(),
                                                                  )
                                                                  .toList(),
                                                            ),
                                                          ),
                                                        ),
                                                      },
                                                    );
                                                  }
                                                },
                                              ),
                                            ),
                                            verticalSpacing(height: 12),
                                            const Divider(
                                              color: AppColor.dividerColor,
                                              height: 1,
                                            ),
                                            verticalSpacing(height: 8),
                                            ExpandableTextColumn(
                                              title: "Remark",
                                              value: invoice.remarks ?? "-",
                                              splitByComma: false,
                                            ),
                                          ],
                                        ),
                                      );
                                    })
                                    .toList(),
                          ),
                        ),
                      ),
                  ],
                )
              else ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10.0),
                  child: noDataWidget(
                    iconSize: 110,
                    message: "No Invoice Created",
                  ),
                ),
              ],
            ],
          ),
          SectionCard(
            title: 'Action Details',
            titleTextColor: AppColor.black,
            headerBackgroundColor: AppColor.grey20,
            children: [
              Row(
                spacing: 10,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildColumnTitleValue(
                    title: "Created By",
                    value: materialRequisition?.createdBy,
                  ),
                  buildColumnTitleValue(
                    title: "Created Date",
                    value: formatDate(materialRequisition?.createdDate),
                  ),
                ],
              ),
              Row(
                spacing: 10,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildColumnTitleValue(
                    title: "Modified By",
                    value: materialRequisition?.modifiedBy,
                  ),
                  buildColumnTitleValue(
                    title: "Modified Date",
                    value: formatDate(materialRequisition?.modifiedDate),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
