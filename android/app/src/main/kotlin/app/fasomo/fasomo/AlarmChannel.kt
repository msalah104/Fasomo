package app.fasomo.fasomo

import android.app.NotificationManager
import android.content.Context
import android.os.Build
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/** The Android side of lib/native/alarm_channel.dart. */
class AlarmChannel(
    private val context: Context,
    private val lockScreen: AlarmLockScreen,
) {
    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, NAME).setMethodCallHandler { call, result ->
            when (call.method) {
                "canUseFullScreenIntent" -> result.success(canUseFullScreenIntent())
                "endRinging" -> {
                    lockScreen.end()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    /** Only Android 14 and later ask the user for it. */
    private fun canUseFullScreenIntent(): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE ||
            context.getSystemService(NotificationManager::class.java)
                .canUseFullScreenIntent()

    private companion object {
        const val NAME = "app.fasomo/alarms"
    }
}
