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
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/presentation/cubit/material_requisition_cubit.dart';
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
  final InvoiceModel? invoiceModel;

  const AddInvoiceScreen({
    super.key,
    required this.vendor,
    required this.grn,
    required this.projectId,
    this.invoiceModel,
  });

  @override
  State<AddInvoiceScreen> createState() => _AddInvoiceScreenState();
}

class _AddInvoiceScreenState extends State<AddInvoiceScreen> {
  final _formKey = GlobalKey<FormState>();

  late final InvoiceCubit _invoiceCubit;
  late final ValueNotifier<GRNModel> _grn = ValueNotifier(widget.grn);
  late final ValueNotifier<InvoiceSummaryModel> _vendor = ValueNotifier(
    widget.vendor,
  );
  late final TextEditingController _invoiceNumberC,
      _invoiceAmountC,
      _totalAdjustmentC,
      _payableAmountC,
      _debitNumberC,
      _debitAmountC,
      _creditNumberC,
      _creditAmountC,
      _retentionAmountC,
      _remarksC;

  DateTime? _invoiceDate;
  DateTime? _dueDate;

  DateTime? _debitDate;
  DateTime? _creditDate;

  final _invoiceDocument = _emptyDocument();
  final _proformaDocument = _emptyDocument();
  final _measurementDocument = _emptyDocument();
  final _debitDocument = _emptyDocument();
  final _creditDocument = _emptyDocument();

  bool get _isEdit => widget.invoiceModel != null;

  static MultiFilePickerModel _emptyDocument() => MultiFilePickerModel(
    fileBytesList: [],
    fileNameList: [],
    deletedFileList: "",
  );

  List<String> _filesOf(String url) => url.trim().isEmpty ? [] : url.split(",");

  String _amountText(double value) {
    if (value == 0) return "0";
    return value % 1 == 0 ? value.toStringAsFixed(0) : value.toStringAsFixed(2);
  }

  double _amountOf(TextEditingController controller) =>
      double.tryParse(controller.text) ?? 0;

  bool _hasNoteData(
    TextEditingController number,
    TextEditingController amount,
  ) => number.text.trim().isNotEmpty || _amountOf(amount) > 0;

  bool _hasEntry(
    TextEditingController number,
    TextEditingController amount,
    DateTime? date,
    MultiFilePickerModel document,
  ) =>
      _hasNoteData(number, amount) ||
      date != null ||
      document.fileNameList.isNotEmpty;

  double get _totalAdjustment =>
      _amountOf(_debitAmountC) +
      _amountOf(_creditAmountC) +
      _amountOf(_retentionAmountC);

  double get _payableAmount => _amountOf(_invoiceAmountC) - _totalAdjustment;

  List<TextInputFormatter> get _amountFormatters => [
    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
  ];
  bool get _isEditMode => widget.invoiceModel != null;

  @override
  void initState() {
    super.initState();
    _invoiceCubit = context.read<InvoiceCubit>();
    _loadCardDetails();
    _initializeTextEditingControllers();
    _prefill();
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

  void _prefill() {
    if (!_isEditMode) return;
    final invoice = widget.invoiceModel!;

    _invoiceNumberC.text = invoice.invoiceNumber;
    _invoiceAmountC.text = _amountText(invoice.invoiceAmount);
    _invoiceDate = invoice.invoiceDate;
    _dueDate = invoice.invoiceDueDate;
    _remarksC.text = invoice.remarks;

    _debitNumberC.text = invoice.debitNoteNumber;
    _debitAmountC.text = _amountText(invoice.debitNoteAmount);
    _debitDocument.fileNameList = _filesOf(invoice.debitNoteUrl);
    if (_hasNoteData(_debitNumberC, _debitAmountC)) {
      _debitDate = invoice.debitNoteDate;
    }

    _creditNumberC.text = invoice.creditNoteNumber;
    _creditAmountC.text = _amountText(invoice.creditNoteAmount);
    _creditDocument.fileNameList = _filesOf(invoice.creditNoteUrl);
    if (_hasNoteData(_creditNumberC, _creditAmountC)) {
      _creditDate = invoice.creditNoteDate;
    }

    _retentionAmountC.text = _amountText(invoice.retentionAmount);

    _invoiceDocument.fileNameList = _filesOf(invoice.uploadInvoiceUrl);
    _proformaDocument.fileNameList = _filesOf(invoice.performaInvoiceUrl);
    _measurementDocument.fileNameList = _filesOf(invoice.measurementReportUrl);
  }

  Future<void> _loadCardDetails() async {
    final overview =
        context
            .read<MaterialRequisitionCubit>()
            .state
            .materialRequisitionOverview;
    final grnRequest = _invoiceCubit.getGrnById(
      context: context,
      projectId: widget.projectId,
      materialRequisitionId: widget.grn.materialRequisitionId,
      materialRequisitionGrnId: widget.grn.materialRequisitionGrnId,
      uniquekey: overview?.uniquekey ?? "",
    );
    final vendorRequest = _invoiceCubit.getVendorInvoiceSummary(
      context: context,
      materialRequisitionId: widget.vendor.materialRequisitionId,
      vendorId: widget.vendor.vendorId,
      poSystemGeneratedCode: widget.vendor.poSystemGeneratedCode,
    );

    final grn = await grnRequest;
    final vendor = await vendorRequest;
    if (!mounted) return;

    if (grn != null) _grn.value = grn;
    if (vendor != null) _vendor.value = vendor;
  }

  void _updateTotals() {
    _totalAdjustmentC.text = _totalAdjustment.toIndianCurrency();
    _payableAmountC.text = _payableAmount.toIndianCurrency();
  }

  @override
  void dispose() {
    _grn.dispose();
    _vendor.dispose();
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

    final hasDebit = _hasEntry(
      _debitNumberC,
      _debitAmountC,
      _debitDate,
      _debitDocument,
    );
    final hasCredit = _hasEntry(
      _creditNumberC,
      _creditAmountC,
      _creditDate,
      _creditDocument,
    );

    await _invoiceCubit.addUpdateInvoice(
      context: context,
      projectId: widget.projectId,
      materialRequisitionId: widget.vendor.materialRequisitionId,
      materialRequisitionGRNId: widget.grn.materialRequisitionGrnId,
      vendorId: widget.vendor.vendorId,
      materialRequisitionInvoiceId:
          widget.invoiceModel?.materialRequisitionInvoiceId ?? 0,
      uniqueKey: widget.invoiceModel?.uniquekey ?? "",
      poSystemGeneratedCode: widget.vendor.poSystemGeneratedCode,

      invoiceNumber: _invoiceNumberC.text,
      invoiceDate: _invoiceDate!,
      invoiceDueDate: _dueDate!,
      invoiceAmount: _amountOf(_invoiceAmountC),
      remarks: _remarksC.text,
      debitNoteNumber: _debitNumberC.text,
      debitNoteDate: hasDebit ? _debitDate : null,
      debitNoteAmount: _amountOf(_debitAmountC),

      creditNoteNumber: _creditNumberC.text,
      creditNoteDate: hasCredit ? _creditDate : null,
      creditNoteAmount: _amountOf(_creditAmountC),

      retentionAmount: _amountOf(_retentionAmountC),

      invoiceAttachments: _invoiceDocument,
      performaInvoiceAttachments: _proformaDocument,
      measurementReportAttachments: _measurementDocument,
      debitNoteAttachments: _debitDocument,
      creditNoteAttachments: _creditDocument,
    );
  }

  @override
  Widget build(BuildContext context) {
    final sectionDecoration = BoxDecoration(
      color: AppColor.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFE5EAF2)),
    );
    final headingStyle = AppTextStyle.ts12SB(color: AppColor.grey);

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
              ValueListenableBuilder<InvoiceSummaryModel>(
                valueListenable: _vendor,
                builder: (context, vendor, _) => VendorCard(vendor: vendor),
              ),
              ValueListenableBuilder<GRNModel>(
                valueListenable: _grn,
                builder:
                    (context, grn, _) => ChallanCard(
                      grn: grn,
                      projectId: widget.projectId,
                      materialRequisitionId: grn.materialRequisitionId,
                      onChanged: () async {},
                      isAddInvoice: true,
                    ),
              ),

              Container(
                padding: const EdgeInsets.all(12),
                decoration: sectionDecoration,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text("Invoice Details", style: headingStyle),
                    verticalSpacing(),
                    CustomTextField(
                      title: "Invoice Number",
                      isRequired: true,
                      hint: "Enter Invoice Number",
                      textController: _invoiceNumberC,
                      inputFormatterList: [
                        LengthLimitingTextInputFormatter(50),
                      ],
                      validator:
                          (value) =>
                              (value ?? "").trim().isEmpty
                                  ? "Invoice Number is required."
                                  : null,
                    ),
                    CustomFromToDatePicker(
                      fromDateTitle: 'Invoice Date',
                      toDateTitle: 'Due Date',
                      initialFromDate: _invoiceDate,
                      initialToDate: _dueDate,
                      isRequired: true,
                      alignVertical: true,
                      onToDateChanged: (fromDate, toDate) {
                        _invoiceDate = fromDate;
                        _dueDate = toDate;
                      },
                      fromDateValidator:
                          (value) =>
                              value == null
                                  ? "Invoice Date is required."
                                  : null,
                      toDateValidator:
                          (value) =>
                              value == null ? "Due Date is required." : null,
                    ),
                    CustomTextField(
                      title: "Invoice Amount (₹)",
                      isRequired: true,
                      hint: "Enter Invoice Amount (₹)",
                      textController: _invoiceAmountC,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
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
                    StatefulBuilder(
                      builder:
                          (context, setUploads) => Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final upload in [
                                (
                                  title: "Invoice",
                                  document: _invoiceDocument,
                                  other: _proformaDocument,
                                ),
                                (
                                  title: "Proforma Invoice",
                                  document: _proformaDocument,
                                  other: _invoiceDocument,
                                ),
                              ])
                                CustomMultiFilePicker(
                                  title: upload.title,
                                  isRequired: upload.other.fileNameList.isEmpty,
                                  filePickType: FilePickType.kycDocument,
                                  initialFileList: upload.document.fileNameList,
                                  onFilePickedCallback: (
                                    bytesList,
                                    fileNameList,
                                  ) {
                                    setUploads(() {
                                      upload.document.fileBytesList = bytesList;
                                      upload.document.fileNameList =
                                          fileNameList;
                                    });
                                  },
                                  onFileDeleteCallback: (
                                    bytesList,
                                    fileNameList,
                                    deletedFile,
                                  ) {
                                    setUploads(() {
                                      upload.document.fileBytesList = bytesList;
                                      upload.document.fileNameList =
                                          fileNameList;
                                      upload.document.deletedFileList =
                                          deletedFile;
                                    });
                                  },
                                  validator:
                                      (files) =>
                                          upload.other.fileNameList.isEmpty &&
                                                  (files == null ||
                                                      files.isEmpty)
                                              ? "${upload.title} is required."
                                              : null,
                                ),
                            ],
                          ),
                    ),
                    CustomMultiFilePicker(
                      title: "Measurement Report",
                      filePickType: FilePickType.kycDocument,
                      initialFileList: _measurementDocument.fileNameList,
                      onFilePickedCallback: (bytesList, fileNameList) {
                        _measurementDocument.fileBytesList = bytesList;
                        _measurementDocument.fileNameList = fileNameList;
                      },
                      onFileDeleteCallback: (
                        bytesList,
                        fileNameList,
                        deletedFile,
                      ) {
                        _measurementDocument.fileBytesList = bytesList;
                        _measurementDocument.fileNameList = fileNameList;
                        _measurementDocument.deletedFileList = deletedFile;
                      },
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.all(12),
                decoration: sectionDecoration,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text("Invoice Adjustment Details", style: headingStyle),
                    verticalSpacing(),

                    StatefulBuilder(
                      builder:
                          (context, setNotes) => ListenableBuilder(
                            listenable: Listenable.merge([
                              _debitNumberC,
                              _debitAmountC,
                              _creditNumberC,
                              _creditAmountC,
                            ]),
                            builder:
                                (context, _) => Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    for (final note in [
                                      (
                                        type: "Debit",
                                        number: _debitNumberC,
                                        amount: _debitAmountC,
                                        date: _debitDate,
                                        document: _debitDocument,
                                        isRequired: _hasEntry(
                                          _debitNumberC,
                                          _debitAmountC,
                                          _debitDate,
                                          _debitDocument,
                                        ),
                                        // Lock only an empty section, so an
                                        // old invoice with both stays editable.
                                        isReadOnly:
                                            !_hasEntry(
                                              _debitNumberC,
                                              _debitAmountC,
                                              _debitDate,
                                              _debitDocument,
                                            ) &&
                                            _hasEntry(
                                              _creditNumberC,
                                              _creditAmountC,
                                              _creditDate,
                                              _creditDocument,
                                            ),
                                        onDateChanged: (DateTime? value) {
                                          setNotes(() => _debitDate = value);
                                        },
                                      ),
                                      (
                                        type: "Credit",
                                        number: _creditNumberC,
                                        amount: _creditAmountC,
                                        date: _creditDate,
                                        document: _creditDocument,
                                        isRequired: _hasEntry(
                                          _creditNumberC,
                                          _creditAmountC,
                                          _creditDate,
                                          _creditDocument,
                                        ),
                                        isReadOnly:
                                            !_hasEntry(
                                              _creditNumberC,
                                              _creditAmountC,
                                              _creditDate,
                                              _creditDocument,
                                            ) &&
                                            _hasEntry(
                                              _debitNumberC,
                                              _debitAmountC,
                                              _debitDate,
                                              _debitDocument,
                                            ),
                                        onDateChanged: (DateTime? value) {
                                          setNotes(() => _creditDate = value);
                                        },
                                      ),
                                    ]) ...[
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: sectionDecoration,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            Text(
                                              "${note.type} Note Details",
                                              style: headingStyle,
                                            ),
                                            verticalSpacing(),
                                            CustomTextField(
                                              title: "${note.type} Note Number",
                                              isRequired: note.isRequired,
                                              hint: "Enter Number",
                                              readOnly: note.isReadOnly,
                                              textController: note.number,
                                              validator:
                                                  (value) =>
                                                      note.isRequired &&
                                                              (value ?? "")
                                                                  .trim()
                                                                  .isEmpty
                                                          ? "Number is required."
                                                          : null,
                                            ),
                                            CustomDatePicker(
                                              title: "${note.type} Note Date",
                                              isRequired: note.isRequired,
                                              readOnly: note.isReadOnly,
                                              initialDate: note.date,
                                              setValue: note.onDateChanged,
                                              validator:
                                                  (value) =>
                                                      note.isRequired &&
                                                              value == null
                                                          ? "Date is required."
                                                          : null,
                                            ),
                                            CustomTextField(
                                              title:
                                                  "${note.type} Note Amount (₹)",
                                              isRequired: note.isRequired,
                                              readOnly: note.isReadOnly,
                                              textController: note.amount,
                                              keyboardType:
                                                  const TextInputType.numberWithOptions(
                                                    decimal: true,
                                                  ),
                                              inputFormatterList:
                                                  _amountFormatters,
                                              validator:
                                                  (value) =>
                                                      note.isRequired &&
                                                              _amountOf(
                                                                    note.amount,
                                                                  ) <=
                                                                  0
                                                          ? "Enter an amount greater than 0."
                                                          : null,
                                            ),
                                            CustomMultiFilePicker(
                                              title:
                                                  "${note.type} Note Document",
                                              isRequired: note.isRequired,
                                              readOnly: note.isReadOnly,
                                              filePickType:
                                                  FilePickType.kycDocument,
                                              initialFileList:
                                                  note.document.fileNameList,
                                              onFilePickedCallback: (
                                                bytesList,
                                                fileNameList,
                                              ) {
                                                setNotes(() {
                                                  note.document.fileBytesList =
                                                      bytesList;
                                                  note.document.fileNameList =
                                                      fileNameList;
                                                });
                                              },
                                              onFileDeleteCallback: (
                                                bytesList,
                                                fileNameList,
                                                deletedFile,
                                              ) {
                                                setNotes(() {
                                                  note.document.fileBytesList =
                                                      bytesList;
                                                  note.document.fileNameList =
                                                      fileNameList;
                                                  note
                                                          .document
                                                          .deletedFileList =
                                                      deletedFile;
                                                });
                                              },
                                              validator:
                                                  (files) =>
                                                      note.isRequired &&
                                                              (files == null ||
                                                                  files.isEmpty)
                                                          ? "${note.type} Note Document is required."
                                                          : null,
                                            ),
                                          ],
                                        ),
                                      ),
                                      verticalSpacing(),
                                    ],
                                  ],
                                ),
                          ),
                    ),

                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: sectionDecoration,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text("Retention Details", style: headingStyle),
                          verticalSpacing(),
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
                ),
              ),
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
            text: _isEdit ? "Update Invoice" : "Add Invoice",
            backgroundColor: AppColor.primary,
            onPressed: _submit,
          ),
        ),
      ),
    );
  }
}
