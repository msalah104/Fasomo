import 'package:equatable/equatable.dart';

/// Whether this phone lets the app ring alarms.
enum AlarmPermission {
  /// The OS has no alarms for apps (iOS before 26).
  unsupported,

  /// Not allowed yet; asking can still show the system's question.
  notAllowed,

  /// Refused; only the phone's settings can change it.
  refused,

  allowed,
}

/// What the app may do to wake the user.
final class AlarmAccess extends Equatable {
  const new({required this.permission, this.showsOnLockScreen});

  static const unsupported = AlarmAccess(
    permission: AlarmPermission.unsupported,
  );

  final AlarmPermission permission;

  /// Whether a ringing alarm may cover the lock screen, or `null` where that
  /// isn't a separate permission (iOS).
  final bool? showsOnLockScreen;

  bool get canRing => permission == AlarmPermission.allowed;

  bool get isSupported => permission != AlarmPermission.unsupported;

  /// Whether there is anything left to ask the user for.
  bool get isComplete => canRing && (showsOnLockScreen ?? true);

  @override
  List<Object?> get props => [permission, showsOnLockScreen];
}
