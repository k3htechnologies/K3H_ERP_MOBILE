import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k3h_erp_app/core/models/file_picker.model.dart';
import 'package:k3h_erp_app/core/route_authorization.dart';
import 'package:k3h_erp_app/features/tax_tracker/data/model/tax_tracker.model.dart';
import 'package:k3h_erp_app/features/tax_tracker/presentation/cubit/tax_tracker_cubit.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/utils/input_validator.dart';
import 'package:k3h_erp_app/utils/static/static_dropdown_data.dart';
import 'package:k3h_erp_app/widgets/app_bar/custom_app_bar_with_back_button.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_button.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';
import 'package:k3h_erp_app/widgets/custom_date_picker.dart';
import 'package:k3h_erp_app/widgets/custom_multi_file_picker.dart';
import 'package:k3h_erp_app/widgets/dropdown/custom_dropdown.dart';
import 'package:k3h_erp_app/widgets/status/status.dart';
import 'package:k3h_erp_app/widgets/text_field/custom_text_field.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';

class AddRequestTaxTrackerScreen extends StatefulWidget {
  final TaxTrackerModel? taxTrackerModel;
  final int index;
  const AddRequestTaxTrackerScreen({
    super.key,
    this.taxTrackerModel,
    this.index = 0,
  });

  @override
  State<AddRequestTaxTrackerScreen> createState() =>
      _AddRequestTaxTrackerScreenState();
}

class _AddRequestTaxTrackerScreenState
    extends State<AddRequestTaxTrackerScreen> {
  // CUBIT
  late TaxTrackerCubit _taxTrackerCubit;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // DATE PICKERS
  DateTime? date, appealDate, appealDueDate;

  final MultiFilePickerModel files = MultiFilePickerModel(
    fileBytesList: [],
    fileNameList: [],
    deletedFileList: "",
  );
  final ValueNotifier<Map<String, dynamic>?> _selectedRequestType =
      ValueNotifier(null);
  final ValueNotifier<Map<String, dynamic>?> _selectedOrderStatus =
      ValueNotifier(null);
  final ValueNotifier<Map<String, dynamic>?> _selectedAuthorityType =
      ValueNotifier(null);
  final ValueNotifier<DateTime?> appealDateNotifier = ValueNotifier(null);
  final ValueNotifier<DateTime?> appealDueDateNotifier = ValueNotifier(null);
  final ValueNotifier<int> _resetCount = ValueNotifier(0);
  // DESCRIPTION
  final ValueNotifier<int> _descriptionFieldKey = ValueNotifier(0);

  late TextEditingController _descriptionC,
      _officerNameC,
      _amountUnderDisputeC,
      _divisionalAddressC;

  int _requestTypeKey = 0;

  @override
  void initState() {
    _taxTrackerCubit = context.read<TaxTrackerCubit>();
    initialiseControllers();
    super.initState();
  }

  @override
  void dispose() {
    _selectedRequestType.dispose();
    _resetCount.dispose();
    _descriptionC.dispose();
    _officerNameC.dispose();
    _divisionalAddressC.dispose();
    _selectedOrderStatus.dispose();
    _amountUnderDisputeC.dispose();
    _selectedAuthorityType.dispose();
    appealDateNotifier.dispose();
    appealDueDateNotifier.dispose();
    _descriptionFieldKey.dispose();
    super.dispose();
  }

  void initialiseControllers() {
    _descriptionC = TextEditingController();
    _officerNameC = TextEditingController();
    _divisionalAddressC = TextEditingController();
    _amountUnderDisputeC = TextEditingController();
  }

  void _resetRequestFields() {
    date = null;
    appealDate = null;
    appealDueDate = null;
    appealDateNotifier.value = null;
    appealDueDateNotifier.value = null;
    _selectedAuthorityType.value = null;
    _selectedOrderStatus.value = null;
    _officerNameC.clear();
    _divisionalAddressC.clear();
    _amountUnderDisputeC.clear();
    _descriptionC.clear();
    files.fileBytesList.clear();
    files.fileNameList.clear();
    files.deletedFileList = "";
    _resetCount.value++;
    _descriptionFieldKey.value++;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final requestType = _selectedRequestType.value!["DisplayName"].toString();

    _taxTrackerCubit.addTaxTrackerRequest(
      context: context,
      taxTrackerId: widget.taxTrackerModel!.taxTrackerId,
      uniquekey: widget.taxTrackerModel!.uniquekey,
      taxTrackerDocumentId: 0,
      authorityType:
          _selectedAuthorityType.value?["DisplayName"] ??
          widget.taxTrackerModel!.authority,
      requestType: requestType,
      noticeDescription: _descriptionC.text.trim(),
      officerName: _officerNameC.text.trim(),
      officerAddress: _divisionalAddressC.text.trim(),
      amountUnderDispute: double.tryParse(_amountUnderDisputeC.text),
      amountUnderDisputeDate: date,
      dateOfAppeal: appealDate,
      orderStatus: _selectedOrderStatus.value?["DisplayName"] ?? "",
      noticeStatus: requestType == "Reply" ? "Reply Submitted" : "",
      noticeDocument: files,
      index: widget.index,
    );
  }

  DateTime addTwoMonths(DateTime date) {
    final targetMonth = date.month + 2;
    final targetYear = date.year + ((targetMonth - 1) ~/ 12);
    final month = ((targetMonth - 1) % 12) + 1;

    final lastDayOfMonth = DateTime(targetYear, month + 1, 0).day;

    return DateTime(
      targetYear,
      month,
      date.day > lastDayOfMonth ? lastDayOfMonth : date.day,
    ).subtract(const Duration(days: 2));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWithBackButton(
        screenTitle: 'Tax Tracker',
        authorization: AuthorizationModel(),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ValueListenableBuilder<Map<String, dynamic>?>(
              valueListenable: _selectedRequestType,
              builder: (context, requestType, child) {
                final selectedType = requestType?['DisplayName']?.toString();

                return Text(
                  selectedType == null || selectedType.isEmpty
                      ? "Add Requests"
                      : "Add $selectedType",
                  style: AppTextStyle.ts14M(color: AppColor.grey),
                );
              },
            ),
            verticalSpacing(),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
              decoration: commonCardDecoration(),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    infoCard(
                      title: "Notice Details",
                      titleWidget: Column(
                        children: [
                          buildRowWrapper(
                            child: buildColumnTitleValue(
                              title: "Notice Title",
                              value: widget.taxTrackerModel?.noticeType,
                            ),
                          ),
                        ],
                      ),
                      [
                        {
                          "title": "Company Name",
                          "value": widget.taxTrackerModel?.companyName,
                        },
                        {
                          "title": "Financial Year",
                          "value": widget.taxTrackerModel?.financialYear,
                        },
                        {
                          "title": "Notice Status",
                          "value": widget.taxTrackerModel?.noticeStatus,
                          "widget": taxTrackerNoticeStatusWidget(
                            widget.taxTrackerModel!.noticeStatus,
                          ),
                        },
                        {
                          "title": "Authority Type",
                          "value": widget.taxTrackerModel?.authority,
                        },
                        {
                          "title": "Government Compliance",
                          "value": widget.taxTrackerModel?.governmentCompliance,
                        },
                        {
                          "title": "Notice U/S",
                          "value": widget.taxTrackerModel?.noticeSection,
                        },
                        {
                          "title": "Notice Date",
                          "value": formatDateTimeAsDDMMMYYYY(
                            widget.taxTrackerModel!.noticeDate,
                          ),
                        },
                        {
                          "title": "Reply Due Date",
                          "value": formatDateTimeAsDDMMMYYYY(
                            widget.taxTrackerModel!.dueDate,
                          ),
                        },
                      ],
                    ),
                    verticalSpacing(),
                    ValueListenableBuilder<Map<String, dynamic>?>(
                      valueListenable: _selectedRequestType,
                      builder: (context, selectedRequest, child) {
                        return CustomDropDownWidget(
                          key: ValueKey(_requestTypeKey),
                          title: "Request Type",
                          hintText: "Select Request Type",
                          isRequired: true,
                          dataList: taxTrackerRequestType,
                          initialValue: selectedRequest,
                          onSelected: (value) {
                            _selectedRequestType.value = value;
                            _resetRequestFields();
                            _requestTypeKey++;
                          },
                          validator: (value) {
                            if (value == null || value['zAttributesId'] == -1) {
                              return 'Request Type is required.';
                            }
                            return null;
                          },
                          onValueClear: () {
                            _selectedRequestType.value = null;
                            _resetRequestFields();
                            _requestTypeKey++;
                          },
                        );
                      },
                    ),
                    ValueListenableBuilder<Map<String, dynamic>?>(
                      valueListenable: _selectedRequestType,
                      builder: (context, requestType, child) {
                        final selectedType =
                            requestType?['DisplayName']?.toString();

                        Widget fields;

                        switch (selectedType) {
                          case "Reply":
                            fields = _buildReplyFields();
                            break;

                          case "Order":
                            fields = _buildOrderFields();
                            break;

                          case "Appeal":
                            fields = Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildAppealOrderDetails(),
                                verticalSpacing(),
                                _buildAppealFields(),
                              ],
                            );
                            break;

                          case "Notice":
                            fields = _buildNoticeFields();
                            break;

                          case "Close-Notice":
                            fields = _buildCloseNoticeFields();
                            break;

                          default:
                            fields = const SizedBox.shrink();
                        }

                        return KeyedSubtree(
                          key: ValueKey(selectedType),
                          child: fields,
                        );
                      },
                    ),
                    ValueListenableBuilder<int>(
                      valueListenable: _descriptionFieldKey,
                      builder: (context, key, child) {
                        return KeyedSubtree(
                          key: ValueKey(key),
                          child: CustomTextField(
                            title: "Description",
                            hint: "Enter Description",
                            textController: _descriptionC,
                            isRequired: true,
                            minLines: 3,
                            maxLines: 10,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Description is required';
                              }
                              return null;
                            },
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          height: 70.0,
          padding: const EdgeInsets.all(16.0),
          child: CustomButton(
            leading: Icon(Icons.add, size: 18, color: AppColor.white),
            text: "Add",
            onPressed: _submit,
          ),
        ),
      ),
    );
  }

  Widget _buildReplyFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomDatePicker(
          title: "Date",
          hint: "Enter Date",
          initialDate: date,
          startDate: DateTime.now(),
          setValue: (value) => date = value,
          isRequired: true,
          validator: (value) {
            if (value == null) {
              return 'Date is required';
            }
            return null;
          },
        ),
        CustomMultiFilePicker(
          title: "Documents",
          isRequired: true,
          maxFiles: 5,
          filePickType: FilePickType.kycDocument,
          initialFileList: files.fileNameList,
          onFilePickedCallback: (bytesList, fileNameList) {
            files.fileNameList = fileNameList;
            files.fileBytesList = bytesList;
          },

          onFileDeleteCallback: (fileBytesList, fileNameList, deletedFile) {
            files.fileNameList = fileNameList;
            files.fileBytesList = fileBytesList;
            files.deletedFileList = deletedFile;
          },

          validator: (fileList) {
            if (fileList == null || fileList.isEmpty) {
              return "Document is required.";
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildOrderFields() {
    return ValueListenableBuilder<Map<String, dynamic>?>(
      valueListenable: _selectedOrderStatus,
      builder: (context, selectedOrderStatus, child) {
        final status =
            selectedOrderStatus?['DisplayName']?.toString().toLowerCase();

        final isFavourable = status == 'favourable';
        final isNonFavourable = status == 'non-favourable';
        final showDate = isFavourable || isNonFavourable;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomDropDownWidget(
              title: "Order Status",
              hintText: "Select Order Status",
              isRequired: true,
              dataList: taxTrackerOrderStatus,
              initialValue: selectedOrderStatus,
              onSelected: (value) {
                _selectedOrderStatus.value = value;
                _selectedAuthorityType.value = null;
                _amountUnderDisputeC.clear();
                date = null;
              },
              onValueClear: () {
                _selectedOrderStatus.value = null;
                _selectedAuthorityType.value = null;
                _amountUnderDisputeC.clear();
                date = null;
              },
              validator: (value) {
                if (value == null || value['zAttributesId'] == -1) {
                  return 'Order Status is required.';
                }
                return null;
              },
            ),
            if (isNonFavourable) ...[
              ValueListenableBuilder<Map<String, dynamic>?>(
                valueListenable: _selectedAuthorityType,
                builder: (context, authorityType, child) {
                  return CustomDropDownWidget(
                    title: "Select Authority Type",
                    hintText: "Select Authority Type",
                    isRequired: true,
                    dataList: taxTrackerAuthorityType,
                    initialValue: authorityType,
                    onSelected: (value) {
                      _selectedAuthorityType.value = value;
                    },
                    onValueClear: () {
                      _selectedAuthorityType.value = null;
                    },
                    validator: (value) {
                      if (value == null || value['zAttributesId'] == -1) {
                        return 'Authority Type is required.';
                      }
                      return null;
                    },
                  );
                },
              ),
            ],
            if (showDate) ...[
              CustomDatePicker(
                title: "Date",
                hint: "Enter Date",
                initialDate: date,
                startDate: DateTime.now(),
                setValue: (value) => date = value,
                isRequired: true,
                validator: (value) {
                  if (value == null) {
                    return 'Date is required.';
                  }
                  return null;
                },
              ),
            ],
            if (isNonFavourable) ...[
              CustomTextField(
                title: "Amount Under Dispute (₹)",
                hint: "Enter Amount Under Dispute",
                textController: _amountUnderDisputeC,
                prefixType: CustomTextFieldPrefix.rupees,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatterList: InputValidator.digitWithDecimal(
                  maxDigitsBeforeDecimal: 16,
                ),
                isRequired: true,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Amount Under Dispute is required.';
                  }
                  if (double.tryParse(value.trim()) == null) {
                    return 'Enter a valid amount.';
                  }
                  return null;
                },
              ),
            ],
            CustomMultiFilePicker(
              title: "Document",
              isRequired: true,
              maxFiles: 20,
              filePickType: FilePickType.kycDocument,
              initialFileList: files.fileNameList,
              onFilePickedCallback: (bytesList, fileNameList) {
                files.fileNameList = fileNameList;
                files.fileBytesList = bytesList;
              },
              onFileDeleteCallback: (fileBytesList, fileNameList, deletedFile) {
                files.fileNameList = fileNameList;
                files.fileBytesList = fileBytesList;
                files.deletedFileList = deletedFile;
              },
              validator: (fileList) {
                if (fileList == null || fileList.isEmpty) {
                  return "Document is required.";
                }
                return null;
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildAppealFields() {
    return ValueListenableBuilder<DateTime?>(
      valueListenable: appealDateNotifier,
      builder: (context, appealDate, child) {
        return ValueListenableBuilder<DateTime?>(
          valueListenable: appealDueDateNotifier,
          builder: (context, appealDueDate, child) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: CustomDatePicker(
                        title: "Date of Appeal",
                        hint: "Enter Date of Appeal",
                        initialDate: appealDate,
                        startDate: DateUtils.dateOnly(
                          DateTime.now().add(const Duration()),
                        ),
                        setValue: (value) {
                          appealDateNotifier.value = value;
                          appealDueDateNotifier.value =
                              value == null ? null : addTwoMonths(value);
                        },
                        isRequired: true,
                        validator: (value) {
                          if (value == null) {
                            return 'Date of Appeal is required';
                          }
                          return null;
                        },
                      ),
                    ),
                    horizontalSpacing(),
                    Expanded(
                      child: CustomDatePicker(
                        title: "Appeal Due Date",
                        hint: "Enter Appeal Due Date",
                        startDate: DateTime.now(),
                        initialDate: appealDueDate,
                        setValue: (_) {},
                        readOnly: true,
                      ),
                    ),
                  ],
                ),

                CustomMultiFilePicker(
                  title: "Documents",
                  isRequired: true,
                  maxFiles: 5,
                  filePickType: FilePickType.kycDocument,
                  initialFileList: files.fileNameList,
                  onFilePickedCallback: (bytesList, fileNameList) {
                    files.fileNameList = fileNameList;
                    files.fileBytesList = bytesList;
                  },
                  onFileDeleteCallback: (
                    fileBytesList,
                    fileNameList,
                    deletedFile,
                  ) {
                    files.fileNameList = fileNameList;
                    files.fileBytesList = fileBytesList;
                    files.deletedFileList = deletedFile;
                  },
                  validator: (fileList) {
                    if (fileList == null || fileList.isEmpty) {
                      return "Document is required.";
                    }
                    return null;
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildAppealOrderDetails() {
    final tracker = widget.taxTrackerModel!;

    final orderDoc =
        tracker.taxTrackerDocumentDetailsData
            .where((doc) => doc.requestType.trim().toLowerCase() == "order")
            .firstOrNull;

    if (orderDoc == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.primary.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "ORDER DETAILS",
            style: AppTextStyle.ts14M(color: AppColor.black),
          ),
          verticalSpacing(height: 16),

          LayoutBuilder(
            builder: (context, constraints) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildColumnTitleValue(
                        title: "Order Date",
                        value:
                            orderDoc.amountUnderDisputeDate == null
                                ? "-"
                                : formatDateTimeAsDDMMMYYYY(
                                  orderDoc.amountUnderDisputeDate!,
                                ),
                      ),
                      horizontalSpacing(),
                      buildColumnTitleValue(
                        title: "Order Status",
                        value: orderDoc.orderStatus,
                      ),
                    ],
                  ),
                  verticalSpacing(),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildColumnTitleValue(
                        title: "Amount Under Dispute (₹)",
                        value: orderDoc.amountUnderDispute.toString(),
                      ),
                      horizontalSpacing(),
                      buildColumnTitleValue(
                        title: "Authority Type",
                        value: orderDoc.authorityType,
                      ),
                    ],
                  ),
                  verticalSpacing(),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildColumnTitleValue(
                        title: "Description",
                        value: orderDoc.noticeDescription,
                      ),
                      horizontalSpacing(),
                      buildColumnTitleValue(
                        title: "Order Document",
                        value: orderDoc.noticeDocumentUrl,
                        customValueWidget: CustomButton.documentOutline(
                          onPressed: () {},
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNoticeFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ValueListenableBuilder<Map<String, dynamic>?>(
          valueListenable: _selectedAuthorityType,
          builder: (context, authorityType, child) {
            return CustomDropDownWidget(
              title: "Authority Type",
              hintText: "Select Authority Type",
              isRequired: true,
              dataList: taxTrackerAuthorityType,
              initialValue: authorityType,
              onSelected: (value) {
                _selectedAuthorityType.value = value;
              },
              onValueClear: () {
                _selectedAuthorityType.value = null;
              },
              validator: (value) {
                if (value == null || value['zAttributesId'] == -1) {
                  return 'Authority Type is required.';
                }
                return null;
              },
            );
          },
        ),
        CustomTextField(
          title: "Officer Name",
          hint: "Enter Officer Name",
          textController: _officerNameC,
          isRequired: true,

          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Officer Name is required';
            }
            return null;
          },
        ),
        CustomMultiFilePicker(
          title: "Documents",
          isRequired: true,
          maxFiles: 5,
          filePickType: FilePickType.kycDocument,
          initialFileList: files.fileNameList,
          onFilePickedCallback: (bytesList, fileNameList) {
            files.fileNameList = fileNameList;
            files.fileBytesList = bytesList;
          },

          onFileDeleteCallback: (fileBytesList, fileNameList, deletedFile) {
            files.fileNameList = fileNameList;
            files.fileBytesList = fileBytesList;
            files.deletedFileList = deletedFile;
          },

          validator: (fileList) {
            if (fileList == null || fileList.isEmpty) {
              return "Document is required.";
            }
            return null;
          },
        ),
        CustomDatePicker(
          title: "Date",
          hint: "Enter Date",
          initialDate: date,
          startDate: DateTime.now(),
          setValue: (value) => date = value,
          isRequired: true,
          validator: (value) {
            if (value == null) {
              return 'Date is required';
            }
            return null;
          },
        ),
        CustomTextField(
          title: "Divisional Address",
          hint: "Divisional Address",
          textController: _divisionalAddressC,
          isRequired: true,
          minLines: 3,
          maxLines: 10,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Divisional Address is required';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildCloseNoticeFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomMultiFilePicker(
          title: "Documents",
          isRequired: true,
          maxFiles: 5,
          filePickType: FilePickType.kycDocument,
          initialFileList: files.fileNameList,
          onFilePickedCallback: (bytesList, fileNameList) {
            files.fileNameList = fileNameList;
            files.fileBytesList = bytesList;
          },

          onFileDeleteCallback: (fileBytesList, fileNameList, deletedFile) {
            files.fileNameList = fileNameList;
            files.fileBytesList = fileBytesList;
            files.deletedFileList = deletedFile;
          },

          validator: (fileList) {
            if (fileList == null || fileList.isEmpty) {
              return "Document is required.";
            }
            return null;
          },
        ),
      ],
    );
  }
}
