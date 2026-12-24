import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:k3h_erp_app/core/models/file_picker.model.dart';
import 'package:k3h_erp_app/core/route_authorization.dart';
import 'package:k3h_erp_app/features/project_document/drawing_document/presentation/pages/widget/expandable_text_row.dart';
import 'package:k3h_erp_app/features/tax_tracker/data/model/tax_tracker.model.dart';
import 'package:k3h_erp_app/features/tax_tracker/presentation/cubit/tax_tracker_cubit.dart';
import 'package:k3h_erp_app/routes/app_routes.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/widgets/app_bar/custom_app_bar_with_back_button.dart';
import 'package:k3h_erp_app/widgets/buttons/custom_button.dart';
import 'package:k3h_erp_app/widgets/checkbox/custom_checkbox.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';
import 'package:k3h_erp_app/widgets/custom_multi_file_picker.dart';
import 'package:k3h_erp_app/widgets/status/status.dart';
import 'package:k3h_erp_app/widgets/text_field/custom_text_field.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';

class NoticeCycle {
  final String cycleKey;
  final List<TaxTrackerModel> docs;
  final int cycleNumber;

  const NoticeCycle({
    required this.cycleKey,
    required this.docs,
    required this.cycleNumber,
  });

  TaxTrackerModel get anchorDoc => docs.first;
}

List<NoticeCycle> groupIntoCycles(TaxTrackerModel tracker) {
  final documentDetails = tracker.taxTrackerDocumentDetailsData;

  if (documentDetails.isEmpty) return [];

  final cycles = <NoticeCycle>[];
  var currentCycle = <TaxTrackerDocumentDetails>[];
  var currentHasReopen = false;

  TaxTrackerModel modelForCycle(List<TaxTrackerDocumentDetails> cycleDocs) {
    return TaxTrackerModel(
      taxTrackerId: tracker.taxTrackerId,
      uniquekey: tracker.uniquekey,
      governmentCompliance: tracker.governmentCompliance,
      companyId: tracker.companyId,
      companyName: tracker.companyName,
      financialYear: tracker.financialYear,
      responsiblePersonId: tracker.responsiblePersonId,
      responsiblePerson: tracker.responsiblePerson,
      noticeType: tracker.noticeType,
      noticeSectionMasterId: tracker.noticeSectionMasterId,
      noticeSection: tracker.noticeSection,
      authority: tracker.authority,
      noticeDate: tracker.noticeDate,
      dueDate: tracker.dueDate,
      noticeStatus: tracker.noticeStatus,
      taxTrackerDocumentDetailsData: List.of(cycleDocs),
      isDelete: tracker.isDelete,
      createdById: tracker.createdById,
      createdBy: tracker.createdBy,
      createdDate: tracker.createdDate,
      modifiedById: tracker.modifiedById,
      modifiedBy: tracker.modifiedBy,
      modifiedDate: tracker.modifiedDate,
    );
  }

  void pushCycle() {
    if (currentCycle.isEmpty) return;

    final cycleModel = modelForCycle(currentCycle);

    cycles.add(
      NoticeCycle(
        cycleKey: currentCycle.first.taxTrackerDocumentId.toString(),
        docs: [cycleModel],
        cycleNumber: cycles.length + 1,
      ),
    );
  }

  for (final doc in documentDetails) {
    final requestType = doc.requestType;
    final isNotice = requestType.isEmpty || requestType == 'Notice';

    if (isNotice && currentCycle.isEmpty) {
      currentCycle.add(doc);
    } else if (isNotice && currentHasReopen) {
      pushCycle();
      currentCycle = [doc];
      currentHasReopen = false;
    } else {
      currentCycle.add(doc);

      if (requestType == 'Reopen') {
        currentHasReopen = true;
      }
    }
  }

  pushCycle();
  return cycles;
}

class ViewTaxTrackerMainScreen extends StatefulWidget {
  final int taxTrackerId;
  final TaxTrackerModel? taxTrackerModel;
  const ViewTaxTrackerMainScreen({
    super.key,
    this.taxTrackerModel,
    required this.taxTrackerId,
  });

  @override
  State<ViewTaxTrackerMainScreen> createState() =>
      _ViewTaxTrackerMainScreenState();
}

class _ViewTaxTrackerMainScreenState extends State<ViewTaxTrackerMainScreen> {
  late TaxTrackerCubit _taxTrackerCubit;
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _remarkC;
  late AuthorizationModel _routeAuthorizationModel;
  MultiFilePickerModel closureFiles = MultiFilePickerModel(
    fileBytesList: [],
    fileNameList: [],
    deletedFileList: "",
  );

  final ValueNotifier<bool> _isReopen = ValueNotifier(false);

  @override
  void initState() {
    _taxTrackerCubit = context.read<TaxTrackerCubit>();
    _remarkC = TextEditingController();
    _routeAuthorizationModel =
        Authorization.routeAuthorizationMap[AppRoutes.taxTracker] ??
        AuthorizationModel();
    _taxTrackerCubit.getTaxTrackerListById(
      context,
      1,
      taxTrackerId: widget.taxTrackerId,
    );
    super.initState();
  }

  @override
  void dispose() {
    _remarkC.dispose();
    _isReopen.dispose();
    super.dispose();
  }

  // ADD/UPDATE CLOSURE
  Future<void> _showClosurePopup({int? index}) async {
    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Form(
            key: _formKey,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.8,
                  maxWidth: 400,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Reopen Tax Tracker",
                        style: AppTextStyle.ts16SB(),
                      ),
                    ),
                    verticalSpacing(height: 16),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomMultiFilePicker(
                              title: "Document",
                              isRequired: true,
                              maxFiles: 5,
                              initialFileList: closureFiles.fileNameList,
                              onFilePickedCallback: (bytes, names) {
                                closureFiles.fileBytesList = bytes;
                                closureFiles.fileNameList = names;
                              },
                              onFileDeleteCallback: (bytes, names, deleted) {
                                closureFiles.fileBytesList = bytes;
                                closureFiles.fileNameList = names;
                                closureFiles.deletedFileList = deleted;
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return "Document is required";
                                }
                                return null;
                              },
                            ),
                            CustomTextField(
                              title: "Remark",
                              isRequired: true,
                              hint: "Enter Remark",
                              textController: _remarkC,
                              maxLines: 3,
                              minLines: 3,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return "Remark is required.";
                                }
                                return null;
                              },
                            ),
                            ValueListenableBuilder(
                              valueListenable: _isReopen,
                              builder: (context, isReopenedCase, _) {
                                return Column(
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        CustomCheckBox(
                                          isSelected: isReopenedCase,
                                          onChanged: (value) {
                                            _isReopen.value = value;
                                          },
                                        ),
                                        horizontalSpacing(width: 10.0),
                                        Expanded(
                                          child: Text(
                                            'Are you sure you want to reopen this case?',
                                            style: AppTextStyle.ts14R(),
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
                      ),
                    ),
                    verticalSpacing(height: 20),
                    ValueListenableBuilder<bool>(
                      valueListenable: _isReopen,
                      builder: (context, value, child) {
                        if (!value) {
                          return const SizedBox.shrink();
                        }

                        return Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            CustomButton(
                              text: "Reopen",
                              onPressed: () => _submitClosure(index: index),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    _clearClosureForm();
  }

  // SUBMIT CLOSURE
  void _submitClosure({int? index}) {
    if (!_formKey.currentState!.validate()) return;

    _taxTrackerCubit.reopenTaxTracker(
      context: context,
      taxTrackerId: widget.taxTrackerId,
      requestType: "Reopen",
      noticeStatus: "Reopened",
      authorityType:
          widget
              .taxTrackerModel!
              .taxTrackerDocumentDetailsData
              .first
              .authorityType,
      noticeDescription: _remarkC.text.trim(),
      noticeDocument: closureFiles,
    );
  }

  /// CLEAR CLOSURE FORM
  void _clearClosureForm() {
    _remarkC.clear();
    closureFiles.fileBytesList.clear();
    closureFiles.fileNameList.clear();
    closureFiles.deletedFileList = "";
  }

  @override
  Widget build(BuildContext context) {
    final tracker = widget.taxTrackerModel;

    if (tracker == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final cycles = groupIntoCycles(tracker);

    return Scaffold(
      appBar: CustomAppBarWithBackButton(
        screenTitle: "Tax Tracker",
        authorization: _routeAuthorizationModel,
        isMenuButton: false,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 12.sp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  flex: 3,
                  child: Text(
                    widget.taxTrackerModel!.noticeType,

                    style: AppTextStyle.ts14M(color: AppColor.grey),
                  ),
                ),
                if (widget
                        .taxTrackerModel!
                        .taxTrackerDocumentDetailsData
                        .last
                        .requestType
                        .toLowerCase() ==
                    "close-notice") ...{
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomButton(
                          text: "Reopen",
                          isDisable: !_routeAuthorizationModel.isAction,
                          onPressed: () {
                            _showClosurePopup();
                          },
                        ),
                      ],
                    ),
                  ),
                },
              ],
            ),
            verticalSpacing(),
            Container(
              padding: EdgeInsets.all(16),
              decoration: commonCardDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildRowTitleValue(
                    title: "Company Name",
                    value: widget.taxTrackerModel!.companyName,
                    singleLine: false,
                  ),
                  buildRowTitleValue(
                    title: "Financial Year",
                    value: widget.taxTrackerModel!.financialYear,
                    singleLine: false,
                  ),
                  buildRowTitleValue(
                    title: "Notice Status",
                    value: widget.taxTrackerModel!.noticeStatus,
                    customValueWidget: taxTrackerNoticeStatusWidget(
                      widget.taxTrackerModel!.noticeStatus,
                    ),
                    singleLine: false,
                  ),
                  buildRowTitleValue(
                    title: "Authority Type",
                    value: widget.taxTrackerModel!.authority,
                    singleLine: false,
                  ),
                  // TODO: CHECK
                  ExpandableTextRow(
                    title: "Responsible Person",
                    value: widget.taxTrackerModel!.responsiblePerson
                        .split(',')
                        .map((name) => name.trim())
                        .where((name) => name.isNotEmpty)
                        .join(', '),
                  ),
                ],
              ),
            ),
            verticalSpacing(),
            ListView.separated(
              itemCount: cycles.length,
              shrinkWrap: true,
              physics: AlwaysScrollableScrollPhysics(),
              separatorBuilder:
                  (context, index) => verticalSpacing(height: 12.sp),
              itemBuilder: (context, index) {
                final cycle = cycles[index];
                final doc = cycle.anchorDoc;

                return Container(
                  padding: EdgeInsets.all(12.sp),
                  decoration: BoxDecoration(
                    color: AppColor.white,
                    borderRadius: BorderRadius.circular(8.sp),
                    border: Border(
                      left: BorderSide(width: 4.sp, color: AppColor.primary),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () {
                          goRouter.pushNamed(
                            AppRoutes.viewTaxTracker,
                            extra: {
                              'taxTrackerModel': tracker,
                              'cycle': cycle,
                              'taxTrackerDocumentDetails':
                                  doc.taxTrackerDocumentDetailsData,
                              'taxTrackerDocumentId':
                                  doc
                                      .taxTrackerDocumentDetailsData
                                      .first
                                      .taxTrackerDocumentId,
                            },
                          );
                        },
                        child: Text(
                          doc.noticeType,
                          style: AppTextStyle.ts14M(
                            color:
                                doc.noticeType.isNotEmpty
                                    ? AppColor.primary
                                    : AppColor.black,
                          ).copyWith(
                            decoration:
                                doc.noticeType.isNotEmpty
                                    ? TextDecoration.underline
                                    : TextDecoration.none,
                            decorationColor: AppColor.primary,
                          ),
                        ),
                      ),

                      verticalSpacing(),
                      buildColumnTitleValue(
                        title: "Government Compliance",
                        value: doc.governmentCompliance,
                        removeExpanded: true,
                      ),
                      verticalSpacing(),
                      buildColumnTitleValue(
                        title: "Notice U/S",
                        value: doc.noticeSection,
                        removeExpanded: true,
                      ),
                      verticalSpacing(),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          buildColumnTitleValue(
                            title: "Notice Date",
                            value: formatDateTimeAsDDMMMYYYY(doc.noticeDate),
                            removeExpanded: false,
                          ),
                          buildColumnTitleValue(
                            title: "Reply Due Date",
                            value: formatDateTimeAsDDMMMYYYY(doc.dueDate),
                            removeExpanded: false,
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
