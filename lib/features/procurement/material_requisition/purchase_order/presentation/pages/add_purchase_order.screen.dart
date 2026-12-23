import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:k3h_erp_app/core/models/file_picker.model.dart';
import 'package:k3h_erp_app/core/route_authorization.dart';
import 'package:k3h_erp_app/di/app_dependencies.dart';
import 'package:k3h_erp_app/features/masters/company_setup/terms_and_conditions_master/data/model/terms_and_conditions.model.dart';
import 'package:k3h_erp_app/features/masters/company_setup/terms_and_conditions_master/data/repository/terms_and_conditions.repository.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/presentation/cubit/material_requisition_cubit.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/purchase_order/presentation/cubit/purchase_order_cubit.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/widgets/app_bar/custom_app_bar_with_back_button.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_button.dart';
import 'package:k3h_erp_app/widgets/custom_multi_file_picker.dart';
import 'package:k3h_erp_app/widgets/dropdown/custom_multi_select_pop_up.dart';
import 'package:k3h_erp_app/widgets/section_card.dart';
import 'package:k3h_erp_app/widgets/text_field/custom_text_field.dart';

class AddPurchaseOrderScreen extends StatefulWidget {
  final int projectId;
  final int materialRequisitionId;
  final String uniquekey;
  final String materialRequisitionDetailId;
  final String type;
  const AddPurchaseOrderScreen({
    super.key,
    required this.projectId,
    required this.materialRequisitionId,
    required this.uniquekey,
    required this.materialRequisitionDetailId,
    required this.type,
  });
  @override
  State<AddPurchaseOrderScreen> createState() => _AddPurchaseOrderScreenState();
}

class _AddPurchaseOrderScreenState extends State<AddPurchaseOrderScreen> {
  final TermsAndConditionsMasterRepository _termsAndConditionsRepository =
      serviceLocator<TermsAndConditionsMasterRepository>();
  late PurchaseOrderCubit _purchaseOrderCubit;
  late TextEditingController _remarksC;
  final ValueNotifier<List<Map<String, dynamic>>?> _selectedTermAndCondition =
      ValueNotifier(null);
  MultiFilePickerModel selectedDocumentFile = MultiFilePickerModel(
    fileBytesList: [],
    fileNameList: [],
    deletedFileList: "",
  );
  MultiFilePickerModel selectedSupportiveDocumentFile = MultiFilePickerModel(
    fileBytesList: [],
    fileNameList: [],
    deletedFileList: "",
  );
  final _formKey = GlobalKey<FormState>();
  @override
  void initState() {
    super.initState();
    _purchaseOrderCubit = context.read<PurchaseOrderCubit>();
    _remarksC = TextEditingController();
  }

  Future<Map<String, dynamic>> _fetchTermsAndConditions(
    int pageNumber, {
    String? value,
  }) async {
    final Map<String, dynamic> queryParams = {
      "Title": value,
      "IsCheckPermission": false,
      "ModuleName": "Material Requisition",
    };
    var result = await _termsAndConditionsRepository.getTermsAndConditionsList(
      pageNumber: pageNumber,
      pageSize: 10,
      moduleName: "MATERIAL REQUISITION",
      queryParams: queryParams,
    );
    return result.fold(
      (failure) => {
        "itemList": <Map<String, dynamic>>[],
        "totalNumberOfRecord": 0,
      },
      (response) {
        final project = response['data'] as List<TermsAndConditionsModel>;
        return {
          "itemList":
              project.map((term) {
                return {
                  "zAttributesId": term.termsAndConditionsMasterId,
                  "DisplayName": term.title,
                  "Description": term.description,
                };
              }).toList(),
          "totalNumberOfRecord": response['totalNumberOfRecord'] ?? 0,
        };
      },
    );
  }

  void _saveForm() {
    if (!_formKey.currentState!.validate()) return;
    if (widget.type.toUpperCase() == 'GENERATE') {
      _purchaseOrderCubit.generatePurchaseOrder(
        context: context,
        projectId: widget.projectId,
        materialRequisitionDetailId: widget.materialRequisitionDetailId,
        materialRequisitionId: widget.materialRequisitionId,
        uniqueKey: widget.uniquekey,
        remarks: _remarksC.text,
        termsCondition:
            _selectedTermAndCondition.value != null
                ? _selectedTermAndCondition.value!.first['Description']
                : null,
        supportiveDocument: selectedSupportiveDocumentFile,
      );
    } else {
      _purchaseOrderCubit.addPurchaseOrder(
        context: context,
        projectId: widget.projectId,
        materialRequisitionDetailId: widget.materialRequisitionDetailId,
        materialRequisitionId: widget.materialRequisitionId,
        purchaseOrder: selectedDocumentFile,
        supportiveDocument: selectedSupportiveDocumentFile,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWithBackButton(
        screenTitle: "Purchase Order",
        authorization: AuthorizationModel(),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
        child: Column(
          spacing: 12,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BlocBuilder<MaterialRequisitionCubit, MaterialRequisitionState>(
              builder: (context, state) {
                final overview = state.materialRequisitionOverview!;
                return RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: overview.systemGeneratedCode,
                        style: AppTextStyle.ts14M(color: AppColor.black),
                      ),
                      TextSpan(
                        text: " > ",
                        style: AppTextStyle.ts14M(color: AppColor.black),
                      ),
                      TextSpan(
                        text: overview.projectName,
                        style: AppTextStyle.ts14M(color: AppColor.grey),
                      ),
                      TextSpan(
                        text: " > ",
                        style: AppTextStyle.ts14M(color: AppColor.black),
                      ),
                      TextSpan(
                        text: overview.materialRequisitionStatus,
                        style: AppTextStyle.ts14M(color: AppColor.grey),
                      ),
                    ],
                  ),
                );
              },
            ),
            Text("Add Purchase Order Details", style: AppTextStyle.ts14M()),
            Container(
              decoration: commonCardDecoration(),
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    if (widget.type.toUpperCase() == 'GENERATE') ...[
                      CustomTextField(
                        title: "Remarks",
                        textController: _remarksC,
                        hint: "Enter Remarks",
                        minLines: 3,
                        maxLines: 3,
                        isRequired: true,
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return "Remarks is required.";
                          }
                          if (v.length < 25) {
                            return "Remarks must be at least 25 characters.";
                          }
                          return null;
                        },
                      ),
                      ValueListenableBuilder(
                        valueListenable: _selectedTermAndCondition,
                        builder: (context, value, child) {
                          return CustomMultipleSelectPopup(
                            title: 'Terms and Conditions',
                            isRequired: true,
                            isMultiSelect: false,
                            hintText: "Select Terms and Conditions",
                            initialValue: value,
                            dataList: const [],
                            onClear: () {
                              _selectedTermAndCondition.value = null;
                            },
                            onSelected: (value) {
                              _selectedTermAndCondition.value = value;
                            },
                            dataFetchCallBack: _fetchTermsAndConditions,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Terms & Condition is required.";
                              }
                              return null;
                            },
                          );
                        },
                      ),
                    ] else ...[
                      CustomMultiFilePicker(
                        title: "Purchase Order",
                        filePickType: FilePickType.drawingOnlyPDFDocument,
                        isRequired: true,
                        initialFileList: selectedDocumentFile.fileNameList,
                        maxFiles: 1,
                        onFilePickedCallback: (bytesList, fileNameList) {
                          selectedDocumentFile.fileNameList = fileNameList;
                          selectedDocumentFile.fileBytesList = bytesList;
                        },
                        onFileDeleteCallback: (
                          fileBytesList,
                          fileNameList,
                          deletedFile,
                        ) {
                          selectedDocumentFile.fileNameList = fileNameList;
                          selectedDocumentFile.fileBytesList = fileBytesList;
                          selectedDocumentFile.deletedFileList = deletedFile;
                        },
                        validator: (value) {
                          if ((value == null || value.isEmpty)) {
                            return "Purchase Order is required.";
                          }
                          return null;
                        },
                      ),
                    ],
                    CustomMultiFilePicker(
                      title: "Supporting Documents",
                      filePickType: FilePickType.kycDocument,
                      initialFileList:
                          selectedSupportiveDocumentFile.fileNameList,
                      maxFiles: 2,
                      onFilePickedCallback: (bytesList, fileNameList) {
                        selectedSupportiveDocumentFile.fileNameList =
                            fileNameList;
                        selectedSupportiveDocumentFile.fileBytesList =
                            bytesList;
                      },
                      onFileDeleteCallback: (
                        fileBytesList,
                        fileNameList,
                        deletedFile,
                      ) {
                        selectedSupportiveDocumentFile.fileNameList =
                            fileNameList;
                        selectedSupportiveDocumentFile.fileBytesList =
                            fileBytesList;
                        selectedSupportiveDocumentFile.deletedFileList =
                            deletedFile;
                      },
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: _selectedTermAndCondition,
                builder: (context, value, child) {
                  if (value == null || value.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  final String description = value.first['Description'] ?? "";
                  final isHtml =
                      description.contains('<') && description.contains('>');
                  return SingleChildScrollView(
                    child: SectionCard(
                      title: "Terms & Conditions",
                      titleTextColor: AppColor.black.withValues(alpha: 0.5),
                      headerBackgroundColor: AppColor.grey20,
                      maxContentHeight: 0.3.sh,
                      children: [
                        Container(
                          margin: EdgeInsets.only(bottom: 10),
                          padding: EdgeInsets.all(10.0),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8.0),
                            border: Border.all(
                              width: 1,
                              color: AppColor.grey.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 10),
                              isHtml
                                  ? Html(
                                    data: description,
                                    style: {
                                      "body": Style(
                                        fontSize: FontSize(14),
                                        margin: Margins.zero,
                                        padding: HtmlPaddings.zero,
                                      ),
                                    },
                                  )
                                  : Text(
                                    description,
                                    style: AppTextStyle.ts14R(
                                      color: AppColor.grey,
                                    ),
                                  ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            CustomButton(
              text:
                  "${widget.type.toUpperCase() == 'GENERATE' ? 'Generate' : 'Upload'} PO",
              onPressed: _saveForm,
            ),
          ],
        ),
      ),
    );
  }
}
