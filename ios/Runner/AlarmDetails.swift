import ActivityKit
import AlarmKit
import AppIntents
import SwiftUI

/// One alarm as Dart describes it. Codable, because a ringing alarm has to
/// carry it: Snooze works without the app running.
///
/// In both the app and the widget extension: the app sets the alarm, and the
/// extension draws it while it rings.
struct AlarmDetails: Codable, Hashable, Sendable {
  /// `AlarmOrigin` in lib/core/alarms/scheduled_alarm.dart.
  enum Origin: String, Codable, CaseIterable {
    case schedule, snooze, trial
  }

  var id: Int
  var ringAt: Date
  var title: String
  var snoozeLabel: String
  var stopLabel: String
  var snoozeSeconds: Int
  var origin: Origin
  var sound: String?

  init?(arguments: Any?) {
    guard let map = arguments as? [String: Any],
      let id = map["id"] as? Int,
      let ringAt = map["ringAt"] as? Int,
      let title = map["title"] as? String,
      let snoozeLabel = map["snoozeLabel"] as? String,
      let stopLabel = map["stopLabel"] as? String,
      let snoozeSeconds = map["snoozeSeconds"] as? Int,
      let origin = (map["origin"] as? String).flatMap(Origin.init(rawValue:))
    else { return nil }
    self.id = id
    self.ringAt = Date(timeIntervalSince1970: Double(ringAt) / 1000)
    self.title = title
    self.snoozeLabel = snoozeLabel
    self.stopLabel = stopLabel
    self.snoozeSeconds = snoozeSeconds
    self.origin = origin
    sound = map["sound"] as? String
  }

  var uuid: UUID { Self.uuid(id: id, origin: origin) }

  /// AlarmKit names alarms by UUID; ours holds the 31-bit id and the origin.
  static func uuid(id: Int, origin: Origin) -> UUID {
    let index = Origin.allCases.firstIndex(of: origin)!
    let text = String(format: "FA50A000-0000-4000-80%02X-0000%08X", index, UInt32(truncatingIfNeeded: id))
    return UUID(uuidString: text)!
  }

  /// The id in [uuid] when it is an alarm from the settings.
  static func scheduledId(from uuid: UUID) -> Int? {
    guard let id = Int(uuid.uuidString.suffix(8), radix: 16),
      Self.uuid(id: id, origin: .schedule) == uuid
    else { return nil }
    return id
  }
}

/// What AlarmKit hands to the extension that draws the alarm.
@available(iOS 26.0, *)
struct FasomoAlarmMetadata: AlarmMetadata {
  var alarm: AlarmDetails
}

@available(iOS 26.0, *)
extension AlarmDetails {
  static let tint = Color(red: 0.90, green: 0.72, blue: 0.36)

  func schedule() async throws {
    let snooze = AlarmButton(
      text: LocalizedStringResource(stringLiteral: snoozeLabel),
      textColor: .white,
      systemImageName: "zzz"
    )
    let attributes = AlarmAttributes<FasomoAlarmMetadata>(
      presentation: AlarmPresentation(alert: alert(snooze: snooze)),
      metadata: FasomoAlarmMetadata(alarm: self),
      tintColor: Self.tint
    )
    let configuration = AlarmManager.AlarmConfiguration<FasomoAlarmMetadata>.alarm(
      schedule: .fixed(ringAt),
      attributes: attributes,
      secondaryIntent: SnoozeAlarmIntent(alarm: try encoded()),
      sound: sound.map { .named($0) } ?? .default
    )
    _ = try await AlarmManager.shared.schedule(id: uuid, configuration: configuration)
  }

  private func alert(snooze: AlarmButton) -> AlarmPresentation.Alert {
    let title = LocalizedStringResource(stringLiteral: title)
    // Snoozing through an intent instead of `.countdown`, which would need a
    // countdown Live Activity.
    if #available(iOS 26.1, *) {
      return AlarmPresentation.Alert(
        title: title, secondaryButton: snooze, secondaryButtonBehavior: .custom)
    }
    let stop = AlarmButton(
      text: LocalizedStringResource(stringLiteral: stopLabel),
      textColor: .white,
      systemImageName: "stop.fill"
    )
    return AlarmPresentation.Alert(
      title: title, stopButton: stop, secondaryButton: snooze, secondaryButtonBehavior: .custom)
  }

  func encoded() throws -> String {
    String(decoding: try JSONEncoder().encode(self), as: UTF8.self)
  }

  /// This alarm again after the snooze, as one the app's sync leaves alone.
  func snoozed(from now: Date) -> AlarmDetails {
    var next = self
    next.origin = .snooze
    // Never the id of the alarm that is ringing now.
    next.id = (id + 1) & 0x7FFF_FFFF
    next.ringAt = now.addingTimeInterval(TimeInterval(snoozeSeconds))
    return next
  }
}

/// "Snooze" on the ringing alarm: rings it again later. The system runs it
/// without opening the app.
@available(iOS 26.0, *)
struct SnoozeAlarmIntent: LiveActivityIntent {
  static let title: LocalizedStringResource = "Snooze alarm"
  static let isDiscoverable = false

  @Parameter(title: "Alarm")
  var alarm: String

  init() {}

  init(alarm: String) {
    self.alarm = alarm
  }

  func perform() async throws -> some IntentResult {
    let details = try JSONDecoder().decode(AlarmDetails.self, from: Data(alarm.utf8))
    // Set first, so a failure never leaves the user with no alarm.
    try await details.snoozed(from: Date()).schedule()
    try? AlarmManager.shared.stop(id: details.uuid)
    return .result()
  }
}

/// "Stop" on the lock screen, next to the one iOS draws itself.
@available(iOS 26.0, *)
struct StopAlarmIntent: LiveActivityIntent {
  static let title: LocalizedStringResource = "Stop alarm"
  static let isDiscoverable = false

  @Parameter(title: "Alarm")
  var id: String

  init() {}

  init(id: UUID) {
    self.id = id.uuidString
  }

  func perform() async throws -> some IntentResult {
    if let id = UUID(uuidString: id) { try AlarmManager.shared.stop(id: id) }
    return .result()
  }
}
