import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:k3h_erp_app/core/encryption_manager.dart';
import 'package:k3h_erp_app/core/models/file_picker.model.dart';
import 'package:k3h_erp_app/core/route_authorization.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/grn/data/model/grn.model.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/grn/presentation/cubit/grn_cubit.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/grn/presentation/pages/widgets/grn_material_card.dart';
import 'package:k3h_erp_app/routes/app_routes.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/utils/dialog_helper.dart';
import 'package:k3h_erp_app/utils/input_validator.dart';
import 'package:k3h_erp_app/widgets/app_bar/custom_app_bar_with_back_button.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_button.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_icon_button.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';
import 'package:k3h_erp_app/widgets/custom_multi_file_picker.dart';
import 'package:k3h_erp_app/widgets/text_field/custom_text_field.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';
import '../../../material_requisition/presentation/cubit/material_requisition_cubit.dart';

class AddGrnScreen extends StatefulWidget {
  final int projectId;
  final int materialRequisitionId;
  final String uniquekey;
  final GRNModel? grnModel;
  final int? index;
  const AddGrnScreen({
    super.key,
    required this.grnModel,
    required this.index,
    required this.projectId,
    required this.materialRequisitionId,
    required this.uniquekey,
  });
  @override
  State<AddGrnScreen> createState() => _AddGrnScreenState();
}

class _AddGrnScreenState extends State<AddGrnScreen> {
  late final GrnCubit _grnCubit;
  late final MaterialRequisitionCubit _materialRequisitionCubit;
  final TextEditingController _challanNumberC = TextEditingController();
  final TextEditingController _vehicleNumberC = TextEditingController();
  final TextEditingController _remarkC = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final MultiFilePickerModel _challan = MultiFilePickerModel(
    fileBytesList: [],
    fileNameList: [],
    deletedFileList: "",
  );
  final MultiFilePickerModel _proof = MultiFilePickerModel(
    fileBytesList: [],
    fileNameList: [],
    deletedFileList: "",
  );
  final ValueNotifier<int> _prefillVersion = ValueNotifier<int>(0);
  bool get _isEditMode => widget.grnModel != null;
  @override
  void initState() {
    super.initState();
    _grnCubit = context.read<GrnCubit>();
    _materialRequisitionCubit = context.read<MaterialRequisitionCubit>();
    _prefill();
  }

  Future<void> _prefill() async {
    final grnModel = widget.grnModel;
    if (grnModel == null) return;
    final overlayShown = Completer<void>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        DialogHelper.showProcessingOverlay(context);
      }
      overlayShown.complete();
    });
    try {
      final grn = await _grnCubit.getGrnById(
        context: context,
        projectId: widget.projectId,
        materialRequisitionId: widget.materialRequisitionId,
        uniquekey: widget.uniquekey,
        materialRequisitionGrnId: grnModel.materialRequisitionGrnId,
      );
      if (!mounted) return;
      if (grn == null) {
        _grnCubit.clearMaterialList();
        return;
      }
      _grnCubit.initializeMaterialList(grn.materialRequisitionDetailGrnData);
      _challan.fileNameList =
          grn.uploadChallanUrl.isEmpty
              ? []
              : grn.uploadChallanUrl
                  .split(",")
                  .map((e) => e.trim())
                  .where((e) => e.isNotEmpty)
                  .toList();
      _proof.fileNameList =
          grn.proofOfDocumentUrl.isEmpty
              ? []
              : grn.proofOfDocumentUrl
                  .split(",")
                  .map((e) => e.trim())
                  .where((e) => e.isNotEmpty)
                  .toList();
      _prefillVersion.value++;
      _remarkC.text = grn.remarks;
      _challanNumberC.text = grn.challanNumber;
      _vehicleNumberC.text = grn.vehicleNumber;
    } catch (e, st) {
      debugPrint('GRN prefill failed: $e\n$st');
    } finally {
      await overlayShown.future;
      if (mounted) {
        goRouter.pop();
      }
    }
  }

  @override
  void dispose() {
    _prefillVersion.dispose();
    _remarkC.dispose();
    _vehicleNumberC.dispose();
    _challanNumberC.dispose();
    super.dispose();
  }

  void _saveForm() {
    if (!_formKey.currentState!.validate()) return;
    final materials = _grnCubit.state.materialList;
    if (materials.isEmpty) {
      showErrorMessage(context, 'Error', "At least one material is required");
      return;
    }
    final grn = widget.grnModel;
    final uniquekey =
        _materialRequisitionCubit
            .state
            .materialRequisitionOverview
            ?.uniquekey ??
        widget.uniquekey;
    // ONE GRN HOLDS ONE VENDOR AND ONE PO.
    final vendorId = grn?.vendorId ?? materials.first.vendorId;
    final poCode =
        grn?.poSystemGeneratedCode ?? materials.first.poSystemGeneratedCode;
    if (grn != null) {
      _grnCubit.updateGRN(
        context: context,
        projectId: widget.projectId,
        materialRequisitionId: widget.materialRequisitionId,
        materialRequisitionGRNId: grn.materialRequisitionGrnId,
        vendorId: vendorId,
        poSystemGeneratedCode: poCode,
        materialRequisitionDetailGRNJSON: materials,
        challanNumber: _challanNumberC.text.trim(),
        vehicleNumber: _vehicleNumberC.text.trim(),
        remark: _remarkC.text.trim(),
        challan: _challan,
        proofOfDocument: _proof,
        materialRequisitonUniqueKey: uniquekey,
        index: widget.index!,
        uniquekey: grn.uniquekey,
      );
    } else {
      _grnCubit.addGRN(
        context: context,
        projectId: widget.projectId,
        materialRequisitionId: widget.materialRequisitionId,
        vendorId: vendorId,
        poSystemGeneratedCode: poCode,
        materialRequisitionDetailGRNJSON: materials,
        challanNumber: _challanNumberC.text.trim(),
        vehicleNumber: _vehicleNumberC.text.trim(),
        remark: _remarkC.text.trim(),
        challan: _challan,
        proofOfDocument: _proof,
        materialRequisitonUniqueKey: uniquekey,
      );
    }
  }

  Future<void> _openMaterialScreen({
    MaterialRequisitionDetailGrnDatum? material,
    int? index,
  }) async {
    if (material == null) {
      await _materialRequisitionCubit.getMaterialRequisitionOverview(
        context: context,
        projectId: widget.projectId,
        materialRequisitionId: widget.materialRequisitionId,
      );
    }
    if (!mounted) return;
    await goRouter.pushNamed(
      AppRoutes.addGrnMaterial,
      queryParameters:
          material == null
              ? <String, String>{}
              : {
                "material": Uri.encodeQueryComponent(
                  EncryptionManager.encryptData(jsonEncode(material.toJson())),
                ),
                'index': index.toString(),
                'isEdit': true.toString(),
              },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWithBackButton(
        screenTitle: "Goods Receipt Note",
        authorization: AuthorizationModel(),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Form(
          key: _formKey,
          child: Column(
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
              verticalSpacing(),
              Text(
                _isEditMode ? "Update GRN Details" : "Add GRN Details",
                style: AppTextStyle.ts14M(),
              ),
              verticalSpacing(),
              BlocBuilder<GrnCubit, GrnState>(
                builder: (context, state) {
                  return Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: commonCardDecoration(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Material Details",
                              style: AppTextStyle.ts14M(color: AppColor.black),
                            ),
                            CustomButton(
                              isDisable: _isEditMode,
                              text: "Add Material",
                              onPressed: _openMaterialScreen,
                            ),
                          ],
                        ),
                        if (state.materialList.isNotEmpty) ...[
                          Container(
                            decoration: BoxDecoration(
                              color: AppColor.grey2.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            margin: EdgeInsets.symmetric(vertical: 12),
                            padding: EdgeInsets.all(12.w),
                            child: Column(
                              spacing: 4,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.materialList.first.vendorCompanyName,
                                  style: AppTextStyle.ts14M(),
                                ),
                                vendorNameTile(
                                  companyName:
                                      state.materialList.first.vendorName,
                                ),
                              ],
                            ),
                          ),
                          ConstrainedBox(
                            constraints: BoxConstraints(maxHeight: 350.h),
                            child: ListView.separated(
                              shrinkWrap: true,
                              itemCount: state.materialList.length,
                              separatorBuilder:
                                  (_, __) => SizedBox(height: 10.h),
                              itemBuilder: (context, index) {
                                final material = state.materialList[index];
                                return Container(
                                  padding: EdgeInsets.all(10.w),
                                  decoration: BoxDecoration(
                                    color: AppColor.lightBlue.withValues(
                                      alpha: 0.5,
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: GrnMaterialCard(
                                    material: material,
                                    actions: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      spacing: 10.w,
                                      children: [
                                        CustomIconButton.edit(
                                          onPressed:
                                              () => _openMaterialScreen(
                                                material: material,
                                                index: index,
                                              ),
                                        ),
                                        CustomIconButton.delete(
                                          isDisabled: _isEditMode,
                                          onPressed: () async {
                                            final result =
                                                await DialogHelper.deleteDialog(
                                                  context,
                                                  'You are about to delete a material?',
                                                  'Deleting this material will permanently remove its contents.',
                                                );
                                            if (result && mounted) {
                                              _grnCubit.deleteMaterial(index);
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
              verticalSpacing(),
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: commonCardDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Document Details",
                      style: AppTextStyle.ts14M(color: AppColor.black),
                    ),
                    verticalSpacing(),
                    CustomTextField(
                      title: "Challan Number",
                      hint: "Enter Challan Number",
                      isRequired: true,
                      textController: _challanNumberC,
                      inputFormatterList:
                          InputValidator.challanInputFormatters(),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Challan Number is required.";
                        }
                        return null;
                      },
                    ),
                    _filePicker(
                      title: "Challan",
                      document: _challan,
                      error: "Challan Document is required.",
                      maxFiles: 1,
                    ),
                    CustomTextField(
                      title: "Vehicle Number",
                      hint: "Enter Vehicle Number",
                      textController: _vehicleNumberC,
                      inputFormatterList:
                          InputValidator.vehicleInputFormatters(),
                      validator: (value) {
                        if (value == null || value.isEmpty) return null;
                        if (!InputValidator.isValidVehicle(value)) {
                          return "Invalid vehicle number format. Examples: MH12AB1234, 21 BH 0001 AA";
                        }
                        return null;
                      },
                    ),
                    _filePicker(
                      title:
                          "Proof Of Document (Vehicle Loading & Unloading Images)",
                      document: _proof,
                      error:
                          "Proof of document (Vehical Loading & Unloading Images) is required.",
                      maxFiles: 10,
                    ),
                    CustomTextField(
                      title: "Remark",
                      hint: "Enter Remark",
                      textController: _remarkC,
                      maxLines: 10,
                      minLines: 3,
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
            leading: Icon(
              _isEditMode ? Icons.edit : Icons.add,
              size: 18,
              color: AppColor.white,
            ),
            text: _isEditMode ? "Update" : "Add",
            onPressed: _saveForm,
          ),
        ),
      ),
    );
  }

  Widget _filePicker({
    required String title,
    required MultiFilePickerModel document,
    required String error,
    required int maxFiles,
  }) {
    return ValueListenableBuilder<int>(
      valueListenable: _prefillVersion,
      builder: (context, version, _) {
        return CustomMultiFilePicker(
          key: ValueKey('$title-$version'),
          title: title,
          isRequired: true,
          maxFiles: maxFiles,
          filePickType: FilePickType.kycDocument,
          initialFileList: document.fileNameList,
          onFilePickedCallback: (bytesList, fileNameList) {
            document.fileNameList = fileNameList;
            document.fileBytesList = bytesList;
          },
          onFileDeleteCallback: (fileBytesList, fileNameList, deletedFile) {
            document.fileNameList = fileNameList;
            document.fileBytesList = fileBytesList;
            document.deletedFileList = deletedFile;
          },
          validator:
              (fileList) =>
                  (fileList == null || fileList.isEmpty) ? error : null,
        );
      },
    );
  }
}
