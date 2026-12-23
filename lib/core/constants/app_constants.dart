class AppConstants {
  // App Info
  static const String appName = 'Fasomo';
  static const String appVersion = '1.0.1';

  // Storage Keys
  static const String languageKey = 'language';
  static const String themeModeKey = 'theme_mode';
  static const String hijriOffsetKey = 'hijri_offset_days';
  static const String remindersKey = 'reminders';
  static const String permissionAskedKey = 'notification_permission_asked';
  static const String notificationToneKey = 'notification_tone';
  static const String fastLogKey = 'fast_log';
  static const String makeUpDaysKey = 'qada_made_up';
  static const String missedRamadanKey = 'qada_missed';
  static const String extraOwedKey = 'qada_extra_owed';
  static const String qadaRemindersKey = 'qada_reminders';

  // Notification
  static const String notificationChannelId = 'fasomo_fasting_reminders';
  static const String notificationChannelName = 'Fasting Reminders';
  static const String notificationChannelDescription =
      'Notifications for upcoming fasting days';

  // One channel per alarm sound: fasomo_alarms_<sound>_v1. Android fixes a channel's
  // sound when it is created, so bump the version if a sound changes.
  static const String alarmChannelId = 'fasomo_alarms';
  static const String alarmChannelName = 'Alarms';
  static const String alarmChannelDescription =
      'Qiyam and suhoor alarms, which ring until you stop them';

  // Reused by every tone preview, so a new one replaces the last. Reminder
  // ids are hashes, so a clash with this one is a one-in-two-billion chance.
  static const int tonePreviewNotificationId = 1;

  // Must match default_notification_channel_id in AndroidManifest.xml, so
  // background push messages land on the same channel.
  static const String announcementChannelId = 'fasomo_announcements';
  static const String announcementChannelName = 'Announcements';
  static const String announcementChannelDescription =
      'News such as the confirmed start of Ramadan or Eid';

  // Contact
  static const String supportEmail = 'support@fasomo.site';
  static const String website = 'fasomo.site';
}
