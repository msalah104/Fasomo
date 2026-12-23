import AlarmKit
import AppIntents
import SwiftUI
import WidgetKit

/// The Live Activity behind a ringing Qiyam or suhoor alarm. iOS draws its
/// own alert with Stop and Snooze on top, but shows nothing without this. It
/// has both buttons too, for wherever iOS shows only this.
@available(iOS 26.0, *)
struct FasomoAlarmActivity: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: AlarmAttributes<FasomoAlarmMetadata>.self) { context in
      VStack(alignment: .leading, spacing: 12) {
        HStack(spacing: 12) {
          icon
          title(context)
        }
        buttons(context)
      }
      .padding()
    } dynamicIsland: { context in
      DynamicIsland {
        DynamicIslandExpandedRegion(.leading) { icon }
        DynamicIslandExpandedRegion(.center) { title(context) }
        DynamicIslandExpandedRegion(.bottom) { buttons(context) }
      } compactLeading: {
        icon
      } compactTrailing: {
        EmptyView()
      } minimal: {
        icon
      }
      .keylineTint(AlarmDetails.tint)
    }
  }

  private typealias Context = ActivityViewContext<AlarmAttributes<FasomoAlarmMetadata>>

  private var icon: some View {
    Image(systemName: "alarm.fill")
      .foregroundStyle(AlarmDetails.tint)
      .accessibilityHidden(true)
  }

  private func title(_ context: Context) -> some View {
    Text(context.attributes.metadata?.alarm.title ?? "").font(.headline)
  }

  @ViewBuilder
  private func buttons(_ context: Context) -> some View {
    if let alarm = context.attributes.metadata?.alarm {
      HStack(spacing: 12) {
        Button(intent: StopAlarmIntent(id: context.state.alarmID)) {
          Text(alarm.stopLabel).frame(maxWidth: .infinity)
        }
        .foregroundStyle(.black)
        if let snooze = try? alarm.encoded() {
          Button(intent: SnoozeAlarmIntent(alarm: snooze)) {
            Text(alarm.snoozeLabel).frame(maxWidth: .infinity)
          }
          .tint(.gray)
        }
      }
      .buttonStyle(.borderedProminent)
      .tint(AlarmDetails.tint)
      .font(.headline)
    }
  }
}
