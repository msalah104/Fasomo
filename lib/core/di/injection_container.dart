import 'package:clock/clock.dart';
import 'package:fasomo/app/reminder_onboarding_handoff.dart';
import 'package:fasomo/core/alarms/alarm_gateway.dart';
import 'package:fasomo/core/alarms/alarm_reconciler.dart';
import 'package:fasomo/core/alarms/sync_alarms.dart';
import 'package:fasomo/core/alarms/try_alarm.dart';
import 'package:fasomo/core/backup/backup_file_gateway.dart';
import 'package:fasomo/core/backup/backup_service.dart';
import 'package:fasomo/core/backup/backup_snapshot_store.dart';
import 'package:fasomo/core/backup/preferences_snapshot_store.dart';
import 'package:fasomo/core/calendar/adjusted_hijri_converter.dart';
import 'package:fasomo/core/calendar/fasting_calendar.dart';
import 'package:fasomo/core/calendar/hijri_converter.dart';
import 'package:fasomo/core/calendar/hijri_offset.dart';
import 'package:fasomo/core/constants/app_constants.dart';
import 'package:fasomo/core/location/device_location_gateway.dart';
import 'package:fasomo/core/location/geolocator_location_gateway.dart';
import 'package:fasomo/core/location/location_backup_section.dart';
import 'package:fasomo/core/location/location_repository.dart';
import 'package:fasomo/core/location/location_repository_impl.dart';
import 'package:fasomo/core/location/usecases/choose_city.dart';
import 'package:fasomo/core/location/usecases/get_saved_location.dart';
import 'package:fasomo/core/location/usecases/open_location_settings.dart';
import 'package:fasomo/core/location/usecases/use_device_location.dart';
import 'package:fasomo/core/notifications/notification_gateway.dart';
import 'package:fasomo/core/notifications/notification_reconciler.dart';
import 'package:fasomo/core/notifications/notification_tone.dart';
import 'package:fasomo/core/notifications/sync_notifications.dart';
import 'package:fasomo/core/prayer/prayer_backup_section.dart';
import 'package:fasomo/core/prayer/prayer_settings_repository.dart';
import 'package:fasomo/core/prayer/prayer_settings_repository_impl.dart';
import 'package:fasomo/core/prayer/usecases/get_prayer_settings.dart';
import 'package:fasomo/core/prayer/usecases/get_upcoming_nights.dart';
import 'package:fasomo/core/prayer/usecases/save_prayer_settings.dart';
import 'package:fasomo/core/push/push_messaging.dart';
import 'package:fasomo/core/push/sync_announcement_topic.dart';
import 'package:fasomo/core/services/alarms/alarm_kit_gateway.dart';
import 'package:fasomo/core/services/backup/platform_backup_file_gateway.dart';
import 'package:fasomo/core/services/home_widget/home_widget_plugin_gateway.dart';
import 'package:fasomo/core/services/notifications/fln_notification_gateway.dart';
import 'package:fasomo/core/services/push/fcm_push_messaging.dart';
import 'package:fasomo/core/services/share/overlay_widget_image_renderer.dart';
import 'package:fasomo/core/services/share/share_plus_share_service.dart';
import 'package:fasomo/core/share/share_service.dart';
import 'package:fasomo/core/share/share_widget_image.dart';
import 'package:fasomo/core/share/widget_image_renderer.dart';
import 'package:fasomo/core/time/minute_ticker.dart';
import 'package:fasomo/core/widget/home_widget_gateway.dart';
import 'package:fasomo/core/widget/sync_home_widget.dart';
import 'package:fasomo/features/alarms/presentation/bloc/alarm_access_bloc.dart';
import 'package:fasomo/features/backup/domain/usecases/export_backup.dart';
import 'package:fasomo/features/backup/domain/usecases/restore_backup.dart';
import 'package:fasomo/features/backup/presentation/bloc/backup_bloc.dart';
import 'package:fasomo/features/calendar/data/backup/calendar_backup_section.dart';
import 'package:fasomo/features/calendar/data/datasources/calendar_local_data_source.dart';
import 'package:fasomo/features/calendar/data/repositories/calendar_preferences_repository_impl.dart';
import 'package:fasomo/features/calendar/data/repositories/calendar_repository_impl.dart';
import 'package:fasomo/features/calendar/domain/repositories/calendar_preferences_repository.dart';
import 'package:fasomo/features/calendar/domain/repositories/calendar_repository.dart';
import 'package:fasomo/features/calendar/domain/usecases/get_current_hijri_month.dart';
import 'package:fasomo/features/calendar/domain/usecases/get_hijri_month.dart';
import 'package:fasomo/features/calendar/domain/usecases/get_hijri_year.dart';
import 'package:fasomo/features/calendar/domain/usecases/get_show_gregorian_days.dart';
import 'package:fasomo/features/calendar/domain/usecases/save_show_gregorian_days.dart';
import 'package:fasomo/features/calendar/presentation/bloc/calendar_bloc.dart';
import 'package:fasomo/features/duas/data/repositories/dua_repository_impl.dart';
import 'package:fasomo/features/duas/domain/repositories/dua_repository.dart';
import 'package:fasomo/features/duas/domain/usecases/get_duas.dart';
import 'package:fasomo/features/duas/domain/usecases/get_fasting_hadith.dart';
import 'package:fasomo/features/duas/presentation/bloc/duas_bloc.dart';
import 'package:fasomo/features/home/data/repositories/fasting_repository_impl.dart';
import 'package:fasomo/features/home/domain/repositories/fasting_repository.dart';
import 'package:fasomo/features/home/domain/usecases/get_current_hijri_date.dart';
import 'package:fasomo/features/home/domain/usecases/get_sky_scene.dart';
import 'package:fasomo/features/home/domain/usecases/get_upcoming_fasting_days.dart';
import 'package:fasomo/features/home/presentation/bloc/home_bloc.dart';
import 'package:fasomo/features/home/presentation/bloc/sky_bloc.dart';
import 'package:fasomo/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:fasomo/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:fasomo/features/onboarding/domain/onboarding_handoff.dart';
import 'package:fasomo/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:fasomo/features/onboarding/domain/usecases/complete_onboarding.dart';
import 'package:fasomo/features/onboarding/domain/usecases/is_onboarding_completed.dart';
import 'package:fasomo/features/onboarding/domain/usecases/start_onboarding.dart';
import 'package:fasomo/features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'package:fasomo/features/qiyam/data/backup/qiyam_backup_section.dart';
import 'package:fasomo/features/qiyam/data/repositories/qiyam_settings_repository_impl.dart';
import 'package:fasomo/features/qiyam/domain/qiyam_reminder_source.dart';
import 'package:fasomo/features/qiyam/domain/repositories/qiyam_settings_repository.dart';
import 'package:fasomo/features/qiyam/domain/usecases/get_qiyam_settings.dart';
import 'package:fasomo/features/qiyam/domain/usecases/save_qiyam_settings.dart';
import 'package:fasomo/features/qiyam/presentation/bloc/qiyam_bloc.dart';
import 'package:fasomo/features/ramadan/data/backup/ramadan_backup_section.dart';
import 'package:fasomo/features/ramadan/data/repositories/ramadan_checklist_repository_impl.dart';
import 'package:fasomo/features/ramadan/data/repositories/suhoor_iftar_settings_repository_impl.dart';
import 'package:fasomo/features/ramadan/domain/repositories/ramadan_checklist_repository.dart';
import 'package:fasomo/features/ramadan/domain/repositories/suhoor_iftar_settings_repository.dart';
import 'package:fasomo/features/ramadan/domain/suhoor_iftar_reminder_source.dart';
import 'package:fasomo/features/ramadan/domain/usecases/get_next_meals.dart';
import 'package:fasomo/features/ramadan/domain/usecases/get_ramadan_checklist.dart';
import 'package:fasomo/features/ramadan/domain/usecases/get_ramadan_overview.dart';
import 'package:fasomo/features/ramadan/domain/usecases/get_suhoor_iftar_settings.dart';
import 'package:fasomo/features/ramadan/domain/usecases/save_ramadan_checklist.dart';
import 'package:fasomo/features/ramadan/domain/usecases/save_suhoor_iftar_settings.dart';
import 'package:fasomo/features/ramadan/presentation/bloc/ramadan_bloc.dart';
import 'package:fasomo/features/ramadan/presentation/bloc/suhoor_iftar_bloc.dart';
import 'package:fasomo/features/reminders/data/backup/reminders_backup_section.dart';
import 'package:fasomo/features/reminders/data/datasources/reminder_local_data_source.dart';
import 'package:fasomo/features/reminders/data/repositories/reminder_repository_impl.dart';
import 'package:fasomo/features/reminders/domain/fasting_reminder_source.dart';
import 'package:fasomo/features/reminders/domain/repositories/reminder_repository.dart';
import 'package:fasomo/features/reminders/domain/usecases/get_notification_tone.dart';
import 'package:fasomo/features/reminders/domain/usecases/get_reminders.dart';
import 'package:fasomo/features/reminders/domain/usecases/prompt_notification_permission_once.dart';
import 'package:fasomo/features/reminders/domain/usecases/save_notification_tone.dart';
import 'package:fasomo/features/reminders/domain/usecases/save_reminder.dart';
import 'package:fasomo/features/reminders/presentation/bloc/notification_tone_bloc.dart';
import 'package:fasomo/features/reminders/presentation/bloc/reminder_bloc.dart';
import 'package:fasomo/features/settings/data/backup/settings_backup_section.dart';
import 'package:fasomo/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:fasomo/features/settings/domain/repositories/settings_repository.dart';
import 'package:fasomo/features/settings/domain/usecases/get_hijri_offset.dart';
import 'package:fasomo/features/settings/domain/usecases/get_language.dart';
import 'package:fasomo/features/settings/domain/usecases/get_theme_mode.dart';
import 'package:fasomo/features/settings/domain/usecases/get_today_hijri_date.dart';
import 'package:fasomo/features/settings/domain/usecases/save_hijri_offset.dart';
import 'package:fasomo/features/settings/domain/usecases/save_language.dart';
import 'package:fasomo/features/settings/domain/usecases/save_theme_mode.dart';
import 'package:fasomo/features/settings/presentation/bloc/hijri_adjustment_bloc.dart';
import 'package:fasomo/features/settings/presentation/bloc/language_bloc.dart';
import 'package:fasomo/features/settings/presentation/bloc/prayer_settings_bloc.dart';
import 'package:fasomo/features/settings/presentation/bloc/theme_bloc.dart';
import 'package:fasomo/features/tracker/data/backup/tracker_backup_section.dart';
import 'package:fasomo/features/tracker/data/datasources/fast_log_local_data_source.dart';
import 'package:fasomo/features/tracker/data/datasources/qada_reminder_local_data_source.dart';
import 'package:fasomo/features/tracker/data/repositories/fast_log_repository_impl.dart';
import 'package:fasomo/features/tracker/data/repositories/qada_reminder_repository_impl.dart';
import 'package:fasomo/features/tracker/domain/qada_pace_planner.dart';
import 'package:fasomo/features/tracker/domain/qada_reminder_planner.dart';
import 'package:fasomo/features/tracker/domain/qada_reminder_source.dart';
import 'package:fasomo/features/tracker/domain/repositories/fast_log_repository.dart';
import 'package:fasomo/features/tracker/domain/repositories/qada_reminder_repository.dart';
import 'package:fasomo/features/tracker/domain/usecases/can_make_up_on.dart';
import 'package:fasomo/features/tracker/domain/usecases/get_fast_log_summary.dart';
import 'package:fasomo/features/tracker/domain/usecases/get_qada_pace.dart';
import 'package:fasomo/features/tracker/domain/usecases/get_qada_reminder_settings.dart';
import 'package:fasomo/features/tracker/domain/usecases/save_qada_reminder_settings.dart';
import 'package:fasomo/features/tracker/domain/usecases/set_day_fasted.dart';
import 'package:fasomo/features/tracker/domain/usecases/set_extra_qada_owed.dart';
import 'package:fasomo/features/tracker/domain/usecases/set_make_up_fast.dart';
import 'package:fasomo/features/tracker/domain/usecases/set_ramadan_day_missed.dart';
import 'package:fasomo/features/tracker/presentation/bloc/tracker_bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GetIt sl = GetIt.instance;

/// The services that need a real device: OS notifications, push and the
/// home-screen widget.
///
/// [init] builds the real ones by default; a harness that runs the app
/// without a device (e.g. the screenshot tool) passes fakes instead.
final class PlatformServices {
  const new({
    required this.notifications,
    required this.notificationPermission,
    required this.tonePreview,
    required this.push,
    required this.homeWidget,
    required this.alarms,
    required this.alarmAccess,
    this.ringingAlarms = const NoRingingAlarms(),
  });

  final NotificationGateway notifications;
  final NotificationPermission notificationPermission;
  final NotificationTonePreview tonePreview;
  final PushMessaging push;
  final HomeWidgetGateway homeWidget;
  final AlarmGateway alarms;
  final AlarmAccessGateway alarmAccess;

  /// Where the app draws the ringing screen itself (Android).
  final RingingAlarms ringingAlarms;
}

/// The composition root: the only place concrete implementations are chosen.
Future<void> init({PlatformServices? platform}) async {
  // ============ Features ============

  // --- Home ---
  sl
    ..registerFactory(
      () => HomeBloc(getCurrentHijriDate: sl(), getUpcomingFastingDays: sl()),
    )
    ..registerLazySingleton(() => GetUpcomingFastingDays(sl()))
    ..registerLazySingleton(() => GetCurrentHijriDate(sl()))
    ..registerLazySingleton<FastingRepository>(
      () => FastingRepositoryImpl(calendar: sl(), clock: sl()),
    )
    // --- Calendar ---
    ..registerFactory(
      () => CalendarBloc(
        getCurrentHijriMonth: sl(),
        getHijriMonth: sl(),
        getHijriYear: sl(),
        getShowGregorianDays: sl(),
        saveShowGregorianDays: sl(),
      ),
    )
    ..registerLazySingleton(() => GetCurrentHijriMonth(sl()))
    ..registerLazySingleton(() => GetHijriMonth(sl()))
    ..registerLazySingleton(() => GetHijriYear(sl()))
    ..registerLazySingleton(() => GetShowGregorianDays(sl()))
    ..registerLazySingleton(() => SaveShowGregorianDays(sl()))
    ..registerLazySingleton<CalendarRepository>(
      () => CalendarRepositoryImpl(calendar: sl(), clock: sl()),
    )
    ..registerLazySingleton<CalendarPreferencesRepository>(
      () => CalendarPreferencesRepositoryImpl(localDataSource: sl()),
    )
    ..registerLazySingleton<CalendarLocalDataSource>(
      () => CalendarLocalDataSourceImpl(sharedPreferences: sl()),
    )
    // --- Reminders ---
    ..registerFactory(
      () => ReminderBloc(
        getReminders: sl(),
        saveReminder: sl(),
        syncNotifications: sl(),
        notificationPermission: sl(),
        promptPermissionOnce: sl(),
      ),
    )
    ..registerLazySingleton(
      () => FastingReminderSource(repository: sl(), calendar: sl()),
    )
    ..registerLazySingleton(() => GetReminders(sl()))
    ..registerLazySingleton(() => SaveReminder(sl()))
    ..registerLazySingleton(
      () =>
          PromptNotificationPermissionOnce(repository: sl(), permission: sl()),
    )
    ..registerFactory(
      () => NotificationToneBloc(
        getNotificationTone: sl(),
        saveNotificationTone: sl(),
        permission: sl(),
        tonePreview: sl(),
      ),
    )
    ..registerLazySingleton(() => GetNotificationTone(sl()))
    ..registerLazySingleton(() => SaveNotificationTone(sl()))
    // One instance is both the reminder store and the tone the notification
    // sync reads, so a saved tone applies at the next sync.
    ..registerLazySingleton(
      () => ReminderRepositoryImpl(localDataSource: sl()),
    )
    ..registerLazySingleton<ReminderRepository>(sl.get<ReminderRepositoryImpl>)
    ..registerLazySingleton<NotificationToneSource>(
      sl.get<ReminderRepositoryImpl>,
    )
    ..registerLazySingleton<ReminderLocalDataSource>(
      () => ReminderLocalDataSourceImpl(sharedPreferences: sl()),
    )
    // --- Tracker ---
    ..registerFactory(
      () => TrackerBloc(
        getSummary: sl(),
        setDayFasted: sl(),
        setRamadanDayMissed: sl(),
        setMakeUpFast: sl(),
        setExtraQadaOwed: sl(),
        canMakeUpOnDay: sl(),
        getQadaReminders: sl(),
        saveQadaReminders: sl(),
        getQadaPace: sl(),
      ),
    )
    ..registerLazySingleton(
      () => QadaReminderSource(settings: sl(), fastLog: sl(), planner: sl()),
    )
    ..registerLazySingleton(() => QadaReminderPlanner(sl(), sl()))
    ..registerLazySingleton(() => QadaPacePlanner(sl()))
    ..registerLazySingleton(() => GetQadaPace(planner: sl(), clock: sl()))
    ..registerLazySingleton(() => GetQadaReminderSettings(sl()))
    ..registerLazySingleton(() => SaveQadaReminderSettings(sl()))
    ..registerLazySingleton<QadaReminderRepository>(
      () => QadaReminderRepositoryImpl(localDataSource: sl()),
    )
    ..registerLazySingleton<QadaReminderLocalDataSource>(
      () => QadaReminderLocalDataSourceImpl(sharedPreferences: sl()),
    )
    ..registerLazySingleton(() => CanMakeUpOn(sl()))
    ..registerLazySingleton(() => GetFastLogSummary(sl()))
    ..registerLazySingleton(() => SetDayFasted(sl()))
    ..registerLazySingleton(() => SetRamadanDayMissed(sl()))
    ..registerLazySingleton(() => SetMakeUpFast(sl()))
    ..registerLazySingleton(() => SetExtraQadaOwed(sl()))
    ..registerLazySingleton<FastLogRepository>(
      () => FastLogRepositoryImpl(
        localDataSource: sl(),
        calendar: sl(),
        clock: sl(),
      ),
    )
    ..registerLazySingleton<FastLogLocalDataSource>(
      () => FastLogLocalDataSourceImpl(sharedPreferences: sl()),
    )
    // --- Duas ---
    ..registerFactory(() => DuasBloc(getDuas: sl()))
    ..registerLazySingleton(() => GetDuas(sl()))
    ..registerLazySingleton(() => GetFastingHadith(sl()))
    ..registerLazySingleton<DuaRepository>(DuaRepositoryImpl.new)
    // --- Settings ---
    ..registerFactory(() => LanguageBloc(getLanguage: sl(), saveLanguage: sl()))
    ..registerLazySingleton(() => GetLanguage(sl()))
    ..registerLazySingleton(() => SaveLanguage(sl()))
    ..registerFactory(
      () => ThemeBloc(getThemeMode: sl(), saveThemeMode: sl()),
    )
    ..registerLazySingleton(() => GetThemeMode(sl()))
    ..registerLazySingleton(() => SaveThemeMode(sl()))
    ..registerFactory(
      () => HijriAdjustmentBloc(
        getHijriOffset: sl(),
        saveHijriOffset: sl(),
        getTodayHijriDate: sl(),
      ),
    )
    ..registerLazySingleton(() => GetHijriOffset(sl()))
    ..registerLazySingleton(() => SaveHijriOffset(sl()))
    ..registerLazySingleton(
      () => GetTodayHijriDate(converter: sl(), clock: sl()),
    )
    // One instance is both the settings store and the offset the Hijri
    // converter reads, so a saved adjustment applies straight away.
    ..registerLazySingleton(
      () => SettingsRepositoryImpl(sharedPreferences: sl()),
    )
    ..registerLazySingleton<SettingsRepository>(sl.get<SettingsRepositoryImpl>)
    ..registerLazySingleton<HijriOffsetSource>(sl.get<SettingsRepositoryImpl>)
    // --- Backup ---
    ..registerFactory(() => BackupBloc(exportBackup: sl(), restoreBackup: sl()))
    ..registerLazySingleton(() => ExportBackup(service: sl(), files: sl()))
    ..registerLazySingleton(() => RestoreBackup(service: sl(), files: sl()))
    // Each feature's part of the backup file. A new section is one line here.
    ..registerLazySingleton(
      () => BackupService(
        sections: [
          SettingsBackupSection(sl()),
          RemindersBackupSection(sl()),
          TrackerBackupSection(fastLog: sl(), qadaReminders: sl()),
          CalendarBackupSection(sl()),
          LocationBackupSection(sl()),
          PrayerBackupSection(sl()),
          RamadanBackupSection(checklist: sl(), reminders: sl()),
          QiyamBackupSection(sl()),
        ],
        snapshots: sl(),
        clock: sl(),
        appVersion: AppConstants.appVersion,
      ),
    )
    ..registerLazySingleton<BackupSnapshotStore>(
      () => PreferencesSnapshotStore(sl()),
    )
    ..registerLazySingleton<BackupFileGateway>(
      () => const PlatformBackupFileGateway(),
    )
    // --- Onboarding ---
    ..registerFactory(
      () => OnboardingBloc(
        startOnboarding: sl(),
        completeOnboarding: sl(),
        useDeviceLocation: sl(),
        chooseCity: sl(),
        handoff: sl(),
      ),
    )
    ..registerLazySingleton(() => IsOnboardingCompleted(sl()))
    ..registerLazySingleton(() => StartOnboarding(sl()))
    ..registerLazySingleton(() => CompleteOnboarding(sl()))
    // Composed in the app layer from the reminders feature's use cases.
    ..registerLazySingleton<OnboardingHandoff>(
      () => ReminderOnboardingHandoff(
        getReminders: sl(),
        saveReminder: sl(),
        promptPermissionOnce: sl(),
      ),
    )
    ..registerLazySingleton<OnboardingRepository>(
      () => OnboardingRepositoryImpl(localDataSource: sl()),
    )
    ..registerLazySingleton<OnboardingLocalDataSource>(
      () => OnboardingLocalDataSourceImpl(sharedPreferences: sl()),
    )
    // ============ Core ============
    ..registerLazySingleton<Clock>(() => const Clock())
    // Every Hijri date in the app goes through the user's adjustment.
    ..registerLazySingleton<HijriConverter>(
      () => AdjustedHijriConverter(const UmmAlQuraHijriConverter(), sl()),
    )
    ..registerLazySingleton(() => FastingCalendar(sl()))
    // Sharing opens the OS sheet only when asked, so no device check is
    // needed to construct it.
    ..registerLazySingleton<ShareService>(SharePlusShareService.new)
    ..registerLazySingleton<WidgetImageRenderer>(
      OverlayWidgetImageRenderer.new,
    )
    ..registerLazySingleton(
      () => ShareWidgetImage(renderer: sl(), shareService: sl()),
    );

  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);

  // --- Location (shared by the sky and, later, prayer times) ---
  sl
    ..registerLazySingleton<DeviceLocationGateway>(
      () => const GeolocatorLocationGateway(),
    )
    ..registerLazySingleton<LocationRepository>(
      () => LocationRepositoryImpl(sharedPreferences: sl(), gateway: sl()),
    )
    ..registerLazySingleton(() => UseDeviceLocation(sl()))
    ..registerLazySingleton(() => GetSavedLocation(sl()))
    ..registerLazySingleton(() => ChooseCity(sl()))
    ..registerLazySingleton(() => OpenLocationSettings(sl()))
    // --- Home sky ---
    ..registerFactory(
      () => SkyBloc(
        getSkyScene: sl(),
        useDeviceLocation: sl(),
        chooseCity: sl(),
        openLocationSettings: sl(),
        ticker: sl(),
      ),
    )
    ..registerLazySingleton(
      () => GetSkyScene(clock: sl(), locationRepository: sl()),
    )
    ..registerLazySingleton<MinuteTicker>(() => PeriodicMinuteTicker(sl()))
    // --- Prayer times (shared by Settings and Ramadan) ---
    ..registerFactory(
      () => PrayerSettingsBloc(
        getPrayerSettings: sl(),
        savePrayerSettings: sl(),
        getSavedLocation: sl(),
      ),
    )
    ..registerLazySingleton(() => GetPrayerSettings(sl()))
    ..registerLazySingleton(() => SavePrayerSettings(sl()))
    ..registerLazySingleton<PrayerSettingsRepository>(
      () => PrayerSettingsRepositoryImpl(sharedPreferences: sl()),
    )
    // --- Ramadan ---
    ..registerFactory(
      () => RamadanBloc(
        getOverview: sl(),
        getChecklist: sl(),
        saveChecklist: sl(),
        ticker: sl(),
      ),
    )
    ..registerLazySingleton(
      () => GetRamadanOverview(
        calendar: sl(),
        prayerSettings: sl(),
        locationRepository: sl(),
        clock: sl(),
      ),
    )
    ..registerLazySingleton(() => GetRamadanChecklist(sl()))
    ..registerLazySingleton(() => SaveRamadanChecklist(sl()))
    ..registerLazySingleton<RamadanChecklistRepository>(
      () => RamadanChecklistRepositoryImpl(sharedPreferences: sl()),
    )
    ..registerFactory(
      () => SuhoorIftarBloc(
        getSettings: sl(),
        saveSettings: sl(),
        getUpcomingNights: sl(),
        getNextMeals: sl(),
      ),
    )
    ..registerLazySingleton(() => GetNextMeals(source: sl(), clock: sl()))
    ..registerLazySingleton(() => GetSuhoorIftarSettings(sl()))
    ..registerLazySingleton(() => SaveSuhoorIftarSettings(sl()))
    ..registerLazySingleton<SuhoorIftarSettingsRepository>(
      () => SuhoorIftarSettingsRepositoryImpl(sharedPreferences: sl()),
    )
    ..registerLazySingleton(
      () => SuhoorIftarReminderSource(
        settings: sl(),
        prayerSettings: sl(),
        locationRepository: sl(),
        calendar: sl(),
      ),
    );

  // --- Qiyam ---
  sl
    ..registerFactory(
      () => QiyamBloc(
        getSettings: sl(),
        saveSettings: sl(),
        getUpcomingNights: sl(),
        clock: sl(),
      ),
    )
    ..registerLazySingleton(() => GetQiyamSettings(sl()))
    ..registerLazySingleton(() => SaveQiyamSettings(sl()))
    ..registerLazySingleton<QiyamSettingsRepository>(
      () => QiyamSettingsRepositoryImpl(sharedPreferences: sl()),
    )
    ..registerLazySingleton(
      () => QiyamReminderSource(
        settings: sl(),
        prayerSettings: sl(),
        locationRepository: sl(),
      ),
    )
    ..registerLazySingleton(
      () => GetUpcomingNights(
        prayerSettings: sl(),
        locationRepository: sl(),
        clock: sl(),
      ),
    );

  final services = platform ?? await _devicePlatformServices();
  sl
    ..registerLazySingleton<NotificationGateway>(() => services.notifications)
    ..registerLazySingleton<NotificationPermission>(
      () => services.notificationPermission,
    )
    ..registerLazySingleton<NotificationTonePreview>(
      () => services.tonePreview,
    )
    ..registerLazySingleton(() => NotificationReconciler(sl()))
    // --- Alarms ---
    ..registerFactory(() => AlarmAccessBloc(gateway: sl(), tryAlarm: sl()))
    ..registerLazySingleton<AlarmGateway>(() => services.alarms)
    ..registerLazySingleton<AlarmAccessGateway>(() => services.alarmAccess)
    ..registerLazySingleton<RingingAlarms>(() => services.ringingAlarms)
    ..registerLazySingleton(() => TryAlarm(gateway: sl(), clock: sl()))
    ..registerLazySingleton(
      () => SyncAlarms(access: sl(), reconciler: AlarmReconciler(sl())),
    )
    // Every feature that schedules notifications is a source of the one sync,
    // because the reconciler owns the whole OS pending set.
    ..registerLazySingleton(
      () => SyncNotifications(
        sources: [
          sl<FastingReminderSource>(),
          sl<QadaReminderSource>(),
          sl<SuhoorIftarReminderSource>(),
          sl<QiyamReminderSource>(),
        ],
        reconciler: sl(),
        syncAlarms: sl(),
        toneSource: sl(),
        clock: sl(),
      ),
    )
    ..registerLazySingleton<PushMessaging>(() => services.push)
    ..registerLazySingleton(() => SyncAnnouncementTopic(sl()))
    ..registerLazySingleton<HomeWidgetGateway>(() => services.homeWidget)
    ..registerLazySingleton(
      () => SyncHomeWidget(calendar: sl(), gateway: sl(), clock: sl()),
    );
}

Future<PlatformServices> _devicePlatformServices() async {
  final notifications = FlnNotificationGateway();
  await notifications.initialize();
  // Requires Firebase.initializeApp to have run (see main.dart).
  final push = FcmPushMessaging(presenter: notifications);
  await push.initialize();
  final homeWidget = HomeWidgetPluginGateway();
  await homeWidget.initialize();
  final isIos = defaultTargetPlatform == TargetPlatform.iOS;
  const alarmKit = AlarmKitGateway();
  final androidAlarms = notifications.alarms;
  return PlatformServices(
    notifications: notifications,
    notificationPermission: notifications,
    tonePreview: notifications,
    push: push,
    homeWidget: homeWidget,
    alarms: isIos ? alarmKit : androidAlarms,
    alarmAccess: isIos ? alarmKit : androidAlarms,
    // iOS draws the ringing screen itself.
    ringingAlarms: isIos ? const NoRingingAlarms() : androidAlarms,
  );
}
