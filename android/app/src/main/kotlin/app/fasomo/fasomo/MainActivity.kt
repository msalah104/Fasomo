package app.fasomo.fasomo

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private val lockScreen by lazy { AlarmLockScreen(this) }

    override fun onCreate(savedInstanceState: Bundle?) {
        lockScreen.showFor(intent)
        super.onCreate(savedInstanceState)
    }

    override fun onNewIntent(intent: Intent) {
        lockScreen.showFor(intent)
        super.onNewIntent(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        AlarmChannel(this, lockScreen).register(flutterEngine.dartExecutor.binaryMessenger)
    }
}
