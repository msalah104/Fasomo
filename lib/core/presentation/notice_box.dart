import 'package:fasomo/core/theme/app_colors.dart';
import 'package:fasomo/core/theme/app_shapes.dart';
import 'package:flutter/material.dart';

/// Something the user should know about their reminders, with an optional
/// button that puts it right.
class NoticeBox extends StatelessWidget {
  const new({
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.accentContainer,
        borderRadius: AppShapes.of(context).cardRadius,
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colors.onAccentContainer,
              ),
            ),
            if (actionLabel case final label?)
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: colors.onAccentContainer,
                  padding: EdgeInsets.zero,
                ),
                onPressed: onAction,
                child: Text(label),
              ),
          ],
        ),
      ),
    );
  }
}
