import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:k3h_erp_app/core/route_authorization.dart';
import 'package:k3h_erp_app/features/tax_tracker/data/model/tax_tracker.model.dart';
import 'package:k3h_erp_app/features/tax_tracker/presentation/cubit/tax_tracker_cubit.dart';
import 'package:k3h_erp_app/routes/app_routes.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/widgets/app_bar/custom_app_bar_with_back_button.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';
import 'package:k3h_erp_app/widgets/status/status.dart';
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

  @override
  void initState() {
    _taxTrackerCubit = context.read<TaxTrackerCubit>();
    _taxTrackerCubit.getTaxTrackerListById(
      context,
      1,
      taxTrackerId: widget.taxTrackerId,
    );
    super.initState();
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
        authorization: AuthorizationModel(),
        isMenuButton: false,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 12.sp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.taxTrackerModel!.noticeType,
              style: AppTextStyle.ts14M(color: AppColor.grey),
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
                  buildRowTitleValue(
                    title: "Responsible Person",
                    value: widget.taxTrackerModel!.responsiblePerson
                        .split(',')
                        .map((name) => name.trim())
                        .where((name) => name.isNotEmpty)
                        .join(', '),
                    singleLine: false,
                  ),
                ],
              ),
            ),
            verticalSpacing(),
            Expanded(
              child: ListView.separated(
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
                      borderRadius: BorderRadius.circular(8.sp),
                      border: Border(
                        left: BorderSide(width: 4.sp, color: AppColor.primary),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        buildColumnTitleValue(
                          title: "Notice Title",
                          value: doc.noticeType,
                          customValueWidget: GestureDetector(
                            onTap: () {
                              goRouter.pushNamed(
                                AppRoutes.viewTaxTracker,
                                extra: {
                                  'taxTrackerModel': tracker,
                                  'cycle': cycle,
                                  'taxTrackerDocumentDetails':
                                      doc.taxTrackerDocumentDetailsData,
                                },
                              );
                            },
                            child: Text(
                              doc.noticeType,
                              style: AppTextStyle.ts14M(
                                color: AppColor.primary,
                              ),
                            ),
                          ),
                          removeExpanded: true,
                        ),
                        verticalSpacing(),
                        buildColumnTitleValue(
                          title: "Government Compliance",
                          value: doc.governmentCompliance,
                          removeExpanded: true,
                        ),
                        verticalSpacing(),
                        buildColumnTitleValue(
                          title: "Notice -U/S",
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
            ),
          ],
        ),
      ),
    );
  }
}
