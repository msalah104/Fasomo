import 'package:fasomo/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// The bottom sheet with one wake-up's settings: its name, its switch and,
/// while it is on, its [children].
class WakeUpSheet extends StatelessWidget {
  const new({
    required this.title,
    required this.subtitle,
    required this.isOn,
    required this.onToggle,
    required this.children,
    super.key,
  });

  /// Opens [builder]'s sheet.
  static Future<void> show(BuildContext context, WidgetBuilder builder) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: builder,
      );

  final String title;
  final String subtitle;
  final bool isOn;
  final ValueChanged<bool> onToggle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MergeSemantics(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: theme.textTheme.displaySmall),
                        Text(subtitle, style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                  Switch(value: isOn, onChanged: onToggle),
                ],
              ),
            ),
            if (isOn) ...children,
          ],
        ),
      ),
    );
  }
}

/// The lead times on offer, as chips. A chosen chip shows a tick, so the
/// choice is not colour alone.
class LeadTimeChips extends StatelessWidget {
  const new({
    required this.options,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    super.key,
  });

  final List<int> options;
  final int? selected;
  final String Function(int minutes) labelOf;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final minutes in options)
          ChoiceChip(
            label: Text(labelOf(minutes)),
            selected: minutes == selected,
            selectedColor: AppColors.of(context).accentContainer,
            onSelected: (_) => onSelected(minutes),
          ),
      ],
    );
  }
}
