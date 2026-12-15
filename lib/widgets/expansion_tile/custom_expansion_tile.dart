import 'package:flutter/material.dart';
import 'package:k3h_erp_app/widgets/utils_widgets.dart';

import '../../utils/functions/common_function.dart';

class CustomExpandableCard extends StatefulWidget {
  final Widget header;
  final Widget body;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? headerPadding;
  final EdgeInsetsGeometry? bodyPadding;
  final EdgeInsetsGeometry? margin;
  final bool initiallyExpanded;
  final ValueChanged<bool>? onExpansionChanged;
  final Decoration? decoration;
  final Widget? headerBottom;

  const CustomExpandableCard({
    super.key,
    required this.header,
    required this.body,
    this.padding,
    this.headerPadding,
    this.bodyPadding,
    this.margin,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
    this.decoration,
    this.headerBottom,
  });

  @override
  State<CustomExpandableCard> createState() => _CustomExpandableCardState();
}

class _CustomExpandableCardState extends State<CustomExpandableCard>
    with SingleTickerProviderStateMixin {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
  }

  void _toggle() {
    final newValue = !_expanded;

    setState(() {
      _expanded = newValue;
    });

    widget.onExpansionChanged?.call(newValue);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: widget.margin ?? const EdgeInsets.only(bottom: 10),
      padding: widget.padding ?? const EdgeInsets.all(16),
      decoration: widget.decoration ?? commonCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Padding(
            padding: widget.headerPadding ?? EdgeInsets.zero,
            child: InkWell(
              onTap: _toggle,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: widget.header),
                  horizontalSpacing(),
                  Padding(
                    padding: const EdgeInsets.only(top: 2.0),
                    child: AnimatedRotation(
                      turns: _expanded ? .5 : 0,
                      duration: const Duration(milliseconds: 250),
                      child: const Icon(Icons.keyboard_arrow_down),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (widget.headerBottom != null)
            SizedBox(width: double.infinity, child: widget.headerBottom),
          ClipRect(
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 300),
              alignment: Alignment.topCenter,
              heightFactor: _expanded ? 1 : 0,
              child: Padding(
                padding: widget.bodyPadding ?? const EdgeInsets.only(top: 12),
                child: widget.body,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
