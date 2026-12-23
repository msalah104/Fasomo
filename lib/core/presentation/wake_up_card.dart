import 'package:fasomo/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// One reminder on the Reminders tab that is timed from Maghrib or Fajr:
/// what it is, when it comes next, and its switch. Tapping it opens its
/// settings.
class WakeUpCard extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.badge,
    required this.when,
    required this.detail,
    required this.isOn,
    required this.onToggle,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;

  /// Whether it comes as an alarm or a notification.
  final Widget badge;

  /// e.g. "Tonight at 1:14 AM".
  final String when;

  /// e.g. "Last third of the night, every night".
  final String detail;
  final bool isOn;
  final ValueChanged<bool> onToggle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 12, 12),
            child: Row(
              children: [
                Icon(icon, color: isOn ? colors.accent : colors.onSurfaceMuted),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(title, style: theme.textTheme.titleMedium),
                          if (isOn) badge,
                        ],
                      ),
                      Text(
                        when,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                      if (isOn)
                        Text(
                          detail,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceMuted,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Semantics(
                  label: title,
                  child: Switch(value: isOn, onChanged: onToggle),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
