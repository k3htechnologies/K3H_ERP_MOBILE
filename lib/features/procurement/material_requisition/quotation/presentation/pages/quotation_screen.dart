import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/material_requisition/presentation/cubit/material_requisition_cubit.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/quotation/presentation/cubit/quotation_cubit.dart';
import 'package:k3h_erp_app/features/procurement/material_requisition/quotation/presentation/cubit/quotation_state.dart';
import 'package:k3h_erp_app/routes/app_routes.dart';
import 'package:k3h_erp_app/routes/route_delegate.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';

class QuotationScreen extends StatefulWidget {
  const QuotationScreen({super.key});

  @override
  State<QuotationScreen> createState() => _QuotationScreenState();
}

class _QuotationScreenState extends State<QuotationScreen> {
  late QuotationCubit _quotationCubit;
  late MaterialRequisitionCubit _materialRequisitionCubit;

  @override
  void initState() {
    _quotationCubit = context.read<QuotationCubit>();
    _materialRequisitionCubit = context.read<MaterialRequisitionCubit>();
    _quotationCubit.getSelectedVendorForQuotation(
      context: context,
      materialRequisitionId:
          _materialRequisitionCubit
              .state
              .materialRequisitionOverview
              ?.materialRequisitionId ??
          0,
      uniqueKey:
          _materialRequisitionCubit
              .state
              .materialRequisitionOverview
              ?.uniquekey ??
          '',
      projectId:
          _materialRequisitionCubit
              .state
              .materialRequisitionOverview
              ?.projectId ??
          0,
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: BlocBuilder<QuotationCubit, QuotationState>(
            builder: (context, state) {
              if (state.isLoading ?? false) {
                return loader();
              }
              return ListView.separated(
                shrinkWrap: true,
                itemCount: state.vendorQuotationList.length,
                separatorBuilder:
                    (context, index) => verticalSpacing(height: 12),
                itemBuilder: (context, index) {
                  final vendorQuotation = state.vendorQuotationList[index];
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 16,
                    ),
                    decoration: commonCardDecoration(),
                    child: Column(
                      children: [
                        Row(
                          spacing: 10,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Row(
                                spacing: 10,
                                children: [
                                  CircleAvatar(
                                    backgroundColor: AppColor.lightBlue,
                                    child: Text(
                                      getInitials(vendorQuotation.vendorName),
                                      style: AppTextStyle.ts12SB(
                                        color: AppColor.primary,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        GestureDetector(
                                          onTap: () {
                                            _quotationCubit.selectVendor(
                                              vendorQuotation,
                                            );
                                            goRouter.pushNamed(
                                              AppRoutes.quotationDetails,
                                              extra: {
                                                'vendorId':
                                                    vendorQuotation.vendorId,
                                                'materialRequisitionId':
                                                    _materialRequisitionCubit
                                                        .state
                                                        .materialRequisitionOverview
                                                        ?.materialRequisitionId ??
                                                    0,
                                                'uniqueKey':
                                                    vendorQuotation.uniquekey,
                                                'projectId':
                                                    _materialRequisitionCubit
                                                        .state
                                                        .materialRequisitionOverview
                                                        ?.projectId ??
                                                    0,
                                              },
                                            );
                                            _quotationCubit.clearSelection();
                                          },
                                          child: Text(
                                            vendorQuotation.vendorName,
                                            style: AppTextStyle.ts14M(
                                              color: AppColor.primary,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Text(
                                          vendorQuotation.companyName,
                                          style: AppTextStyle.ts12M(
                                            color: AppColor.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                copy(
                                  context: context,
                                  snackBarTitle: 'Magic Link',
                                  text: vendorQuotation.magicLinkUrl,
                                );
                              },
                              child: const Padding(
                                padding: EdgeInsets.all(5),
                                child: Icon(
                                  Icons.copy,
                                  size: 16,
                                  color: AppColor.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        infoCard(
                          bgColor: AppColor.lightGreyBackground,
                          borderColor: AppColor.grey2,
                          [
                            {
                              "title": "GST Number",
                              "value": vendorQuotation.gstNumber,
                            },
                            {
                              "title": "Grand Total",
                              "value":
                                  vendorQuotation.grandTotal.toIndianCurrency(),
                            },
                          ],
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
