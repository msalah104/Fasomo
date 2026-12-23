package app.fasomo.fasomo

import android.app.Activity
import android.app.KeyguardManager
import android.content.Intent
import android.os.Build
import android.view.WindowManager

/**
 * Lets the app cover the lock screen while an alarm rings, and only then:
 * nothing else in the app may be used without unlocking the phone.
 */
class AlarmLockScreen(private val activity: Activity) {
    /** Covers the lock screen when [intent] opens a ringing alarm. */
    fun showFor(intent: Intent?) {
        val payload = intent?.getStringExtra(PAYLOAD_EXTRA)
        setShown(payload?.startsWith(ALARM_PREFIX) == true)
    }

    /** Ends the ringing screen; on a locked phone, back to the lock screen. */
    fun end() {
        val keyguard = activity.getSystemService(KeyguardManager::class.java)
        if (keyguard?.isKeyguardLocked == true) activity.moveTaskToBack(true)
        setShown(false)
    }

    private fun setShown(shown: Boolean) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            activity.setShowWhenLocked(shown)
            activity.setTurnScreenOn(shown)
            setFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON, shown)
        } else {
            @Suppress("DEPRECATION")
            setFlags(
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                    WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON or
                    WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON,
                shown,
            )
        }
    }

    private fun setFlags(flags: Int, on: Boolean) {
        if (on) activity.window.addFlags(flags) else activity.window.clearFlags(flags)
    }

    private companion object {
        /** Set by flutter_local_notifications on the intent it opens. */
        const val PAYLOAD_EXTRA = "payload"

        /** `AlarmPayload.prefix` in lib/core/alarms/alarm_payload.dart. */
        const val ALARM_PREFIX = "alarm?"
    }
}
