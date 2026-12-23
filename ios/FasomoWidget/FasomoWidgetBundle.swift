import SwiftUI
import WidgetKit

/// Everything the extension draws: the home-screen widget and, where iOS has
/// AlarmKit, a ringing alarm.
@main
struct FasomoWidgetBundle: WidgetBundle {
  var body: some Widget {
    FasomoWidget()
    if #available(iOS 26.0, *) {
      FasomoAlarmActivity()
    }
  }
}
