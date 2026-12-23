part of 'fln_notification_gateway.dart';

/// Rings an alarm again after "Snooze" on its notification. The OS runs this
/// in a background isolate, without the app: it only sets the next alarm,
/// from what the notification itself carries.
@pragma('vm:entry-point')
Future<void> onAlarmActionInBackground(NotificationResponse response) async {
  if (response.actionId != FlnAlarmGateway.snoozeActionId) return;
  final alarm = AlarmPayload.decode(response.payload);
  if (alarm == null) return;
  DartPluginRegistrant.ensureInitialized();
  await FlnAlarmGateway(
    FlutterLocalNotificationsPlugin(),
  ).schedule(alarm.snoozedAt(const Clock().now()));
}

/// Android alarms: a notification set with `setAlarmClock`, that repeats its
/// sound on the alarm volume until it is stopped, and covers the lock screen
/// with the app's ringing screen where the user allows it.
class FlnAlarmGateway
    implements AlarmGateway, AlarmAccessGateway, RingingAlarms {
  new(
    this._plugin, {
    this._channel = const AlarmChannel(),
    this._clock = const Clock(),
  });

  static const String stopActionId = 'alarm.stop';
  static const String snoozeActionId = 'alarm.snooze';

  /// Android's `FLAG_INSISTENT`: repeat the sound until it is cancelled.
  static const int _insistent = 4;

  final FlutterLocalNotificationsPlugin _plugin;
  final AlarmChannel _channel;
  final Clock _clock;
  final StreamController<ScheduledAlarm> _opened =
      StreamController<ScheduledAlarm>.broadcast();

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  /// A notification was opened while the app runs.
  void onResponse(NotificationResponse response) {
    if (AlarmPayload.decode(response.payload) case final alarm?) {
      _opened.add(alarm);
    }
  }

  static NotificationDetails _alarmDetails(ScheduledAlarm alarm) {
    final tone = alarm.sound.tone;
    return NotificationDetails(
      android: AndroidNotificationDetails(
        '${AppConstants.alarmChannelId}_${alarm.sound.name}_v1',
        '${AppConstants.alarmChannelName} (${alarm.sound.name})',
        channelDescription: AppConstants.alarmChannelDescription,
        importance: Importance.max,
        priority: Priority.max,
        icon: '@mipmap/ic_launcher',
        category: AndroidNotificationCategory.alarm,
        visibility: NotificationVisibility.public,
        audioAttributesUsage: AudioAttributesUsage.alarm,
        sound: tone == null
            ? const UriAndroidNotificationSound(
                'content://settings/system/alarm_alert',
              )
            : RawResourceAndroidNotificationSound(
                NotificationToneChannel.of(tone).androidSound,
              ),
        additionalFlags: Int32List.fromList(const [_insistent]),
        fullScreenIntent: true,
        ongoing: true,
        autoCancel: false,
        timeoutAfter: ScheduledAlarm.ringsFor.inMilliseconds,
        actions: [
          AndroidNotificationAction(stopActionId, alarm.stopLabel),
          AndroidNotificationAction(snoozeActionId, alarm.snoozeLabel),
        ],
      ),
    );
  }

  @override
  Future<Result<void, NotificationFailure>> schedule(ScheduledAlarm alarm) =>
      _guard(
        'schedule',
        () => _plugin.zonedSchedule(
          id: alarm.id,
          title: alarm.title,
          body: alarm.body,
          payload: AlarmPayload.encode(alarm),
          // An instant, not a wall-clock time: it follows the sun.
          scheduledDate: tz.TZDateTime.from(alarm.ringAt, tz.UTC),
          notificationDetails: _alarmDetails(alarm),
          androidScheduleMode: AndroidScheduleMode.alarmClock,
        ),
      );

  @override
  Future<Result<void, NotificationFailure>> cancel(int id) =>
      _guard('cancel', () => _plugin.cancel(id: id));

  @override
  Future<Result<Set<int>, NotificationFailure>> getPending() async {
    try {
      final pending = await _plugin.pendingNotificationRequests();
      return Ok({
        for (final request in pending)
          if (AlarmPayload.decode(request.payload)?.origin ==
              AlarmOrigin.schedule)
            request.id,
      });
    } on PlatformException catch (e, st) {
      AppLog.error('alarms.pending', e, st);
      return const Err(NotificationPlatformFailed('alarms.pending'));
    }
  }

  @override
  Future<AlarmAccess> read() async {
    try {
      // An alarm is a notification here, so it needs both.
      final canRing =
          (await _android?.areNotificationsEnabled() ?? false) &&
          (await _android?.canScheduleExactNotifications() ?? false);
      return AlarmAccess(
        permission: canRing
            ? AlarmPermission.allowed
            : AlarmPermission.notAllowed,
        showsOnLockScreen: await _channel.canUseFullScreenIntent(),
      );
    } on PlatformException catch (e, st) {
      AppLog.error('alarms.access', e, st);
      return const AlarmAccess(
        permission: AlarmPermission.notAllowed,
        showsOnLockScreen: false,
      );
    }
  }

  @override
  Future<AlarmAccess> requestAlarms() => _request(() async {
    await _android?.requestNotificationsPermission();
    await _android?.requestExactAlarmsPermission();
  });

  @override
  Future<AlarmAccess> requestLockScreen() => _request(() async {
    await _android?.requestFullScreenIntentPermission();
  });

  Future<AlarmAccess> _request(Future<void> Function() ask) async {
    try {
      await ask();
    } on PlatformException catch (e, st) {
      AppLog.error('alarms.request', e, st);
    }
    return await read();
  }

  @override
  Stream<ScheduledAlarm> get opened => _opened.stream;

  @override
  Future<ScheduledAlarm?> launchAlarm() async {
    try {
      final details = await _plugin.getNotificationAppLaunchDetails();
      if (!(details?.didNotificationLaunchApp ?? false)) return null;
      final alarm = AlarmPayload.decode(
        details?.notificationResponse?.payload,
      );
      if (alarm == null) return null;
      // Android repeats the launch intent when the app is reopened from the
      // recent apps, long after the alarm has ended.
      final active = await _android?.getActiveNotifications() ?? const [];
      if (active.any((shown) => shown.id == alarm.id)) return alarm;
      await _channel.endRinging();
      return null;
    } on PlatformException catch (e, st) {
      AppLog.error('alarms.launch', e, st);
      return null;
    }
  }

  @override
  Future<void> stop(ScheduledAlarm alarm) async {
    await cancel(alarm.id);
    await _guard('endRinging', _channel.endRinging);
  }

  @override
  Future<void> snooze(ScheduledAlarm alarm) async {
    // Set the next one first, so a failure never leaves the user with none.
    await schedule(alarm.snoozedAt(_clock.now()));
    await stop(alarm);
  }

  static Future<Result<void, NotificationFailure>> _guard(
    String operation,
    Future<void> Function() call,
  ) async {
    try {
      await call();
      return const Ok(null);
    } on PlatformException catch (e, st) {
      AppLog.error('alarms.$operation', e, st);
      return Err(NotificationPlatformFailed('alarms.$operation'));
    }
  }
}
