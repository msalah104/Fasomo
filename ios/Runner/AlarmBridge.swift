import AlarmKit
import Flutter
import UIKit

/// The iOS side of `lib/native/alarm_channel.dart`: real alarms through
/// AlarmKit, which exists from iOS 26. Older versions answer `unsupported`.
enum AlarmBridge {
  private static let channelName = "app.fasomo/alarms"

  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: channelName, binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      if call.method == "openSettings" {
        openSettings()
        result(nil)
      } else if #available(iOS 26.0, *) {
        // On the main actor, where Flutter expects its answers.
        Task { @MainActor in result(await answer(call)) }
      } else {
        result(call.method == "permission" || call.method == "requestPermission" ? "unsupported" : nil)
      }
    }
  }

  private static func openSettings() {
    guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
    UIApplication.shared.open(url)
  }

  @available(iOS 26.0, *)
  @MainActor
  private static func answer(_ call: FlutterMethodCall) async -> Any? {
    do {
      switch call.method {
      case "permission":
        return name(of: AlarmManager.shared.authorizationState)
      case "requestPermission":
        return name(of: try await AlarmManager.shared.requestAuthorization())
      case "schedule":
        guard let details = AlarmDetails(arguments: call.arguments) else { return badArguments(call) }
        try await details.schedule()
        return nil
      case "cancel":
        guard let id = call.arguments as? Int else { return badArguments(call) }
        try AlarmManager.shared.cancel(id: AlarmDetails.uuid(id: id, origin: .schedule))
        return nil
      case "pending":
        // A ringing alarm isn't pending: cancelling it would silence it.
        return try AlarmManager.shared.alarms
          .filter { $0.state == .scheduled }
          .compactMap { AlarmDetails.scheduledId(from: $0.id) }
      default:
        return FlutterMethodNotImplemented
      }
    } catch {
      return FlutterError(code: "alarmkit", message: "\(error)", details: call.method)
    }
  }

  private static func badArguments(_ call: FlutterMethodCall) -> FlutterError {
    FlutterError(code: "arguments", message: "Unexpected arguments", details: call.method)
  }

  @available(iOS 26.0, *)
  private static func name(of state: AlarmManager.AuthorizationState) -> String {
    switch state {
    case .authorized: return "authorized"
    case .denied: return "denied"
    case .notDetermined: return "notDetermined"
    @unknown default: return "denied"
    }
  }
}
