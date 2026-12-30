import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k3h_erp_app/core/models/file_picker.model.dart';
import 'package:k3h_erp_app/core/route_authorization.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/grn/data/model/grn.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/data/model/invoice.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/data/model/invoice_summary.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/presentation/cubit/invoice_cubit.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/presentation/pages/widgets/challan_card.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/invoice/presentation/pages/widgets/vendor_card.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/widgets/app_bar/custom_app_bar_with_back_button.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_button.dart';
import 'package:k3h_erp_app/widgets/custom_date_picker.dart';
import 'package:k3h_erp_app/widgets/custom_from_to_date_picker.dart';
import 'package:k3h_erp_app/widgets/custom_multi_file_picker.dart';
import 'package:k3h_erp_app/widgets/text_field/custom_text_field.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';

class AddInvoiceScreen extends StatefulWidget {
  final InvoiceSummaryModel vendor;
  final GRNModel grn;
  final int projectId;
  final InvoiceModel? invoice;

  const AddInvoiceScreen({
    super.key,
    required this.vendor,
    required this.grn,
    required this.projectId,
    this.invoice,
  });

  @override
  State<AddInvoiceScreen> createState() => _AddInvoiceScreenState();
}

class _AddInvoiceScreenState extends State<AddInvoiceScreen> {
  final _formKey = GlobalKey<FormState>();

  late final InvoiceCubit _invoiceCubit;

  // Invoice details
  late final TextEditingController _invoiceNumberC;
  late final TextEditingController _invoiceAmountC;
  late final TextEditingController _totalAdjustmentC;
  late final TextEditingController _payableAmountC;
  DateTime? _invoiceDate;
  DateTime? _dueDate;

  // Adjustments
  late final TextEditingController _debitNumberC;
  late final TextEditingController _debitAmountC;
  late final TextEditingController _creditNumberC;
  late final TextEditingController _creditAmountC;
  late final TextEditingController _retentionAmountC;
  late final TextEditingController _remarksC;
  DateTime? _debitDate;
  DateTime? _creditDate;

  // Documents
  final _invoiceDocument = _emptyDocument();
  final _proformaDocument = _emptyDocument();
  final _measurementDocument = _emptyDocument();
  final _debitDocument = _emptyDocument();
  final _creditDocument = _emptyDocument();

  static MultiFilePickerModel _emptyDocument() => MultiFilePickerModel(
    fileBytesList: [],
    fileNameList: [],
    deletedFileList: "",
  );

  double _amountOf(TextEditingController controller) =>
      double.tryParse(controller.text) ?? 0;

  /// A note is in use once it has a number or an amount.
  bool _hasNoteData(
    TextEditingController number,
    TextEditingController amount,
  ) => number.text.trim().isNotEmpty || _amountOf(amount) > 0;

  double get _totalAdjustment =>
      _amountOf(_debitAmountC) +
      _amountOf(_creditAmountC) +
      _amountOf(_retentionAmountC);

  double get _payableAmount => _amountOf(_invoiceAmountC) - _totalAdjustment;

  List<TextInputFormatter> get _amountFormatters => [
    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
  ];

  @override
  void initState() {
    super.initState();
    _invoiceCubit = context.read<InvoiceCubit>();
    _initializeTextEditingControllers();
    for (final controller in [
      _invoiceAmountC,
      _debitAmountC,
      _creditAmountC,
      _retentionAmountC,
    ]) {
      controller.addListener(_updateTotals);
    }
    _updateTotals();
  }

  void _initializeTextEditingControllers() {
    _invoiceNumberC = TextEditingController();
    _invoiceAmountC = TextEditingController();
    _totalAdjustmentC = TextEditingController(text: "0");
    _payableAmountC = TextEditingController();
    _debitNumberC = TextEditingController();
    _debitAmountC = TextEditingController(text: "0");
    _creditNumberC = TextEditingController();
    _creditAmountC = TextEditingController(text: "0");
    _retentionAmountC = TextEditingController(text: "0");
    _remarksC = TextEditingController();
  }

  void _updateTotals() {
    _totalAdjustmentC.text = _totalAdjustment.toIndianCurrency();
    _payableAmountC.text = _payableAmount.toIndianCurrency();
  }

  @override
  void dispose() {
    for (final controller in [
      _invoiceNumberC,
      _invoiceAmountC,
      _totalAdjustmentC,
      _payableAmountC,
      _debitNumberC,
      _debitAmountC,
      _creditNumberC,
      _creditAmountC,
      _retentionAmountC,
      _remarksC,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final hasDebit = _hasNoteData(_debitNumberC, _debitAmountC);
    final hasCredit = _hasNoteData(_creditNumberC, _creditAmountC);

    await _invoiceCubit.addUpdateInvoice(
      context: context,

      // IDs
      projectId: widget.projectId,
      materialRequisitionId: widget.vendor.materialRequisitionId,
      materialRequisitionGRNId:
          widget.grn.materialRequisitionGrnId, // check name
      vendorId: widget.vendor.vendorId, // check name
      uniqueKey: widget.invoice?.uniquekey ?? "", // check model and name
      poSystemGeneratedCode:
          widget.vendor.poSystemGeneratedCode, // check model and name
      // Invoice details
      invoiceNumber: _invoiceNumberC.text,
      invoiceDate: _invoiceDate!,
      invoiceDueDate: _dueDate!,
      invoiceAmount: _amountOf(_invoiceAmountC),
      remarks: _remarksC.text,

      // Debit note
      debitNoteNumber: _debitNumberC.text,
      debitNoteDate: hasDebit ? _debitDate : null,
      debitNoteAmount: _amountOf(_debitAmountC),

      // Credit note
      creditNoteNumber: _creditNumberC.text,
      creditNoteDate: hasCredit ? _creditDate : null,
      creditNoteAmount: _amountOf(_creditAmountC),

      // Retention
      retentionAmount: _amountOf(_retentionAmountC),

      // Documents
      invoiceAttachments: _invoiceDocument,
      performaInvoiceAttachments: _proformaDocument,
      measurementReportAttachments: _measurementDocument,
      debitNoteAttachments: hasDebit ? _debitDocument : _emptyDocument(),
      creditNoteAttachments: hasCredit ? _creditDocument : _emptyDocument(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWithBackButton(
        screenTitle: "Invoice",
        authorization: AuthorizationModel(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              VendorCard(vendor: widget.vendor),
              ChallanCard(
                grn: widget.grn,
                projectId: widget.projectId,
                materialRequisitionId: widget.vendor.materialRequisitionId,
                onChanged: () async {},
                isAddInvoice: true,
              ),
              _buildInvoiceDetailsCard(),
              _buildAdjustmentCard(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          height: 70,
          padding: const EdgeInsets.all(16),
          color: AppColor.white,
          child: CustomButton(
            text: "Add Invoice",
            backgroundColor: AppColor.primary,
            onPressed: _submit,
          ),
        ),
      ),
    );
  }

  Widget _buildInvoiceDetailsCard() {
    return _buildSection(
      title: "Invoice Details",
      children: [
        CustomTextField(
          title: "Invoice Number",
          isRequired: true,
          hint: "Enter Invoice Number",
          textController: _invoiceNumberC,
          inputFormatterList: [LengthLimitingTextInputFormatter(50)],
          validator:
              (value) =>
                  (value ?? "").trim().isEmpty
                      ? "Invoice Number is required."
                      : null,
        ),
        CustomFromToDatePicker(
          fromDateTitle: 'Invoice Date',
          toDateTitle: 'Due Date',
          isRequired: true,
          alignVertical: true,
          onToDateChanged: (fromDate, toDate) {
            _invoiceDate = fromDate;
            _dueDate = toDate;
          },
          fromDateValidator:
              (value) => value == null ? "Invoice Date is required." : null,
          toDateValidator:
              (value) => value == null ? "Due Date is required." : null,
        ),
        CustomTextField(
          title: "Invoice Amount (₹)",
          isRequired: true,
          hint: "Enter Invoice Amount (₹)",
          textController: _invoiceAmountC,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatterList: _amountFormatters,
          validator: (value) {
            if (_amountOf(_invoiceAmountC) <= 0) {
              return "Enter an amount greater than 0.";
            }
            if (_payableAmount < 0) {
              return "Adjustments exceed the invoice amount.";
            }
            return null;
          },
        ),
        CustomTextField(
          title: "Total Adjustment (₹)",
          readOnly: true,
          textController: _totalAdjustmentC,
        ),
        CustomTextField(
          title: "Payable Amount (₹)",
          readOnly: true,
          textController: _payableAmountC,
        ),
        _buildDocumentPicker(
          "Upload Invoice",
          _invoiceDocument,
          isRequired: true,
        ),
        _buildDocumentPicker(
          "Upload Proforma Invoice",
          _proformaDocument,
          isRequired: true,
        ),
        _buildDocumentPicker(
          "Measurement Report",
          _measurementDocument,
          isRequired: true,
        ),
      ],
    );
  }

  Widget _buildAdjustmentCard() {
    return _buildSection(
      title: "Invoice Adjustment Details",
      children: [
        _buildNoteSection(
          noteType: "Debit",
          numberController: _debitNumberC,
          amountController: _debitAmountC,
          otherNumberController: _creditNumberC,
          otherAmountController: _creditAmountC,
          document: _debitDocument,
          date: _debitDate,
          onDateChanged: (value) => _debitDate = value,
        ),
        verticalSpacing(),
        _buildNoteSection(
          noteType: "Credit",
          numberController: _creditNumberC,
          amountController: _creditAmountC,
          otherNumberController: _debitNumberC,
          otherAmountController: _debitAmountC,
          document: _creditDocument,
          date: _creditDate,
          onDateChanged: (value) => _creditDate = value,
        ),
        verticalSpacing(),
        _buildSection(
          title: "Retention Details",
          children: [
            CustomTextField(
              title: "Retention Amount (₹)",
              textController: _retentionAmountC,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatterList: _amountFormatters,
            ),
          ],
        ),
        verticalSpacing(),
        CustomTextField(
          title: "Remarks",
          hint: "Enter Remarks",
          textController: _remarksC,
          minLines: 3,
          maxLines: 5,
        ),
      ],
    );
  }

  /// Only one of Debit or Credit note can be filled. Its fields become
  /// required when an amount is entered.
  Widget _buildNoteSection({
    required String noteType,
    required TextEditingController numberController,
    required TextEditingController amountController,
    required TextEditingController otherNumberController,
    required TextEditingController otherAmountController,
    required MultiFilePickerModel document,
    required DateTime? date,
    required void Function(DateTime?) onDateChanged,
  }) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        amountController,
        otherNumberController,
        otherAmountController,
      ]),
      builder: (context, _) {
        final isReadOnly = _hasNoteData(
          otherNumberController,
          otherAmountController,
        );
        final hasAmount = _amountOf(amountController) > 0;

        return _buildSection(
          title: "$noteType Note Details",
          children: [
            CustomTextField(
              title: "$noteType Note Number",
              isRequired: hasAmount,
              hint: "Enter Number",
              readOnly: isReadOnly,
              textController: numberController,
              validator:
                  (value) =>
                      hasAmount && (value ?? "").trim().isEmpty
                          ? "Number is required."
                          : null,
            ),
            IgnorePointer(
              ignoring: isReadOnly,
              child: Opacity(
                opacity: isReadOnly ? 0.5 : 1,
                child: CustomDatePicker(
                  title: "$noteType Note Date",
                  isRequired: hasAmount,
                  initialDate: date,
                  setValue: onDateChanged,
                  validator:
                      (value) =>
                          hasAmount && value == null
                              ? "Date is required."
                              : null,
                ),
              ),
            ),
            CustomTextField(
              title: "$noteType Note Amount (₹)",
              readOnly: isReadOnly,
              textController: amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatterList: _amountFormatters,
            ),
            _buildDocumentPicker(
              "$noteType Note Document",
              document,
              isRequired: hasAmount,
              readOnly: isReadOnly,
            ),
          ],
        );
      },
    );
  }

  Widget _buildDocumentPicker(
    String title,
    MultiFilePickerModel document, {
    required bool isRequired,
    bool readOnly = false,
  }) {
    return CustomMultiFilePicker(
      title: title,
      isRequired: isRequired,
      readOnly: readOnly,
      filePickType: FilePickType.kycDocument,
      initialFileList: document.fileNameList,
      onFilePickedCallback: (bytesList, fileNameList) {
        document.fileBytesList = bytesList;
        document.fileNameList = fileNameList;
      },
      onFileDeleteCallback: (bytesList, fileNameList, deletedFile) {
        document.fileBytesList = bytesList;
        document.fileNameList = fileNameList;
        document.deletedFileList = deletedFile;
      },
      validator:
          (files) =>
              isRequired && (files == null || files.isEmpty)
                  ? "$title is required."
                  : null,
    );
  }

  /// White bordered card with a grey heading. Also used for the inner boxes.
  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5EAF2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppTextStyle.ts12SB(color: AppColor.grey)),
          verticalSpacing(),
          ...children,
        ],
      ),
    );
  }
}
