import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:k3h_erp_app/style/app_color.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/utils/functions/common_function.dart';
import 'package:k3h_erp_app/widgets/card_header_tile.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';

class SectionCard extends StatelessWidget {
  final Object? title;
  final IconData? icon;

  final TextStyle? titleTextStyle;

  final Color? titleTextColor;

  final Color? iconContainerColor;

  final Color? iconColor;

  final Color? headerBackgroundColor;

  final double? childSpacing;

  final Widget? suffix;

  final List<Widget> children;

  final double? margin;
  final BoxBorder? border;
  final double? maxContentHeight;
  final Widget? footer;
  const SectionCard({
    super.key,
    required this.title,
    required this.children,
    this.icon,
    this.titleTextStyle,
    this.titleTextColor,
    this.iconContainerColor = AppColor.lightBlue,
    this.iconColor,
    this.headerBackgroundColor,
    this.suffix,
    this.childSpacing,
    this.margin,
    this.border,
    this.maxContentHeight,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return icon == null ? _buildViewCard() : _buildNormalCard();
  }

  Widget _buildTitle() {
    if (title is Widget) {
      return title as Widget;
    }

    return Text(
      title?.toString() ?? '',
      style: AppTextStyle.ts14SB(color: titleTextColor ?? AppColor.primary),
    );
  }

  Widget _buildFooter() {
    return SizedBox(width: double.infinity, child: footer);
  }

  Widget _buildViewCard() {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: margin ?? 16.h),
      clipBehavior: Clip.antiAlias,
      decoration: commonCardDecoration().copyWith(border: border),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildViewHeader(),
          _buildViewContent(),
          if (footer != null)
            Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: _buildFooter(),
            ),
        ],
      ),
    );
  }

  Widget _buildViewHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: headerBackgroundColor ?? AppColor.lightBlue,
      child: Row(
        children: [Expanded(child: _buildTitle()), if (suffix != null) suffix!],
      ),
    );
  }

  Widget _buildViewContent() {
    final hasMax = maxContentHeight != null;

    final list = ListView.separated(
      shrinkWrap: true,
      physics:
          hasMax
              ? const ClampingScrollPhysics()
              : const NeverScrollableScrollPhysics(),
      itemCount: children.length,
      separatorBuilder:
          (_, __) => Divider(height: 20.h, color: AppColor.lightBlue),
      itemBuilder: (context, index) => children[index],
    );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child:
          hasMax
              ? ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxContentHeight!),
                child: list,
              )
              : list,
    );
  }

  Widget _buildNormalCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: commonCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardHeaderTile(
            title: title ?? _buildTitle(),
            textStyle:
                titleTextStyle ?? AppTextStyle.ts14SB(color: titleTextColor),
            icon: icon,
            backgroundColor: iconContainerColor ?? AppColor.lightBlue,
            iconColor: iconColor,
            suffix: suffix,
          ),
          verticalSpacing(),
          _buildNormalContent(),
          if (footer != null) ...[verticalSpacing(), _buildFooter()],
        ],
      ),
    );
  }

  Widget _buildNormalContent() {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(children.length, (index) {
        final isLastItem = index == children.length - 1;

        return Padding(
          padding: EdgeInsets.only(
            bottom: isLastItem ? 0 : childSpacing ?? 10.h,
          ),
          child: children[index],
        );
      }),
    );

    if (maxContentHeight == null) return content;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxContentHeight!),
      child: SingleChildScrollView(child: content),
    );
  }
}
