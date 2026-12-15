import 'package:flutter/material.dart';
import 'package:k3h_erp_app/style/text_style.dart';
import 'package:k3h_erp_app/widgets/custom_common_widget.dart';

class ExpandableTextColumn extends StatefulWidget {
  final String title;
  final String value;
  final TextStyle? titleTextStyle;
  final TextStyle? valueTextStyle;
  final bool splitByComma;
  final int collapsedItemCount;
  final int collapsedMaxLines;

  const ExpandableTextColumn({
    super.key,
    this.titleTextStyle,
    this.valueTextStyle,
    required this.title,
    required this.value,
    this.splitByComma = false,
    this.collapsedItemCount = 2,
    this.collapsedMaxLines = 2,
  });

  @override
  State<ExpandableTextColumn> createState() => _ExpandableTextColumnState();
}

class _ExpandableTextColumnState extends State<ExpandableTextColumn> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final items =
        widget.splitByComma
            ? widget.value
                .split(',')
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty)
                .toList()
            : <String>[];

    final hasMore =
        widget.splitByComma ? items.length > widget.collapsedItemCount : false;

    final displayValue =
        widget.splitByComma
            ? (_isExpanded || !hasMore
                ? items.join(', ')
                : items.take(widget.collapsedItemCount).join(', '))
            : widget.value;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: buildColumnTitleValue(
        title: widget.title,
        value: displayValue,
        titleTextStyle: widget.titleTextStyle,
        removeExpanded: true,
        customValueWidget:
            displayValue.isEmpty
                ? null
                : LayoutBuilder(
                  builder: (context, constraints) {
                    final textStyle =
                        widget.valueTextStyle ?? AppTextStyle.ts14M();

                    final textPainter = TextPainter(
                      text: TextSpan(text: displayValue, style: textStyle),
                      maxLines: widget.collapsedMaxLines,
                      textDirection: Directionality.of(context),
                      textScaler: MediaQuery.textScalerOf(context),
                    )..layout(maxWidth: constraints.maxWidth);

                    final isOverflowing = textPainter.didExceedMaxLines;

                    final showViewMore =
                        widget.splitByComma ? hasMore : isOverflowing;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          displayValue,
                          style: textStyle,
                          softWrap: true,
                          maxLines:
                              _isExpanded || !isOverflowing
                                  ? null
                                  : widget.collapsedMaxLines,
                          overflow:
                              _isExpanded || !isOverflowing
                                  ? TextOverflow.visible
                                  : TextOverflow.ellipsis,
                        ),

                        if (showViewMore)
                          InkWell(
                            onTap: () {
                              setState(() {
                                _isExpanded = !_isExpanded;
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _isExpanded ? 'View less' : 'View more',
                                    style: const TextStyle(
                                      color: Colors.blue,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    _isExpanded
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    size: 17,
                                    color: Colors.blue,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
      ),
    );
  }
}
