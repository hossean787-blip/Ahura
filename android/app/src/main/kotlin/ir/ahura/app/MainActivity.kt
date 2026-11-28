package ir.ahura.app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val assessmentAudio = AssessmentAmbientAudio()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "ir.ahura.app/assessment_audio",
        ).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "start" -> {
                        val volume = call.argument<Double>("volume") ?: 0.12
                        assessmentAudio.start(volume)
                        result.success(null)
                    }
                    "setVolume" -> {
                        val volume = call.argument<Double>("volume") ?: 0.12
                        assessmentAudio.setVolume(volume)
                        result.success(null)
                    }
                    "stop" -> {
                        assessmentAudio.stop()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            } catch (error: Exception) {
                result.error("ASSESSMENT_AUDIO_ERROR", error.message, null)
            }
        }
    }

    override fun onPause() {
        assessmentAudio.stop()
        super.onPause()
    }

    override fun onDestroy() {
        assessmentAudio.stop()
        super.onDestroy()
    }
}
