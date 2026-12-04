package com.example.aurora_mobile

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "aurora/inference"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getRuntimeStatus" -> result.success(
                        mapOf(
                            "available" to false,
                            "runtimeId" to "none",
                            "reason" to "No native inference engine has been installed."
                        )
                    )
                    "loadModel" -> result.success(
                        mapOf(
                            "loaded" to false,
                            "message" to "Native inference engine is not installed."
                        )
                    )
                    "generate" -> result.error(
                        "RUNTIME_UNAVAILABLE",
                        "Native inference engine is not installed.",
                        null
                    )
                    "unloadModel" -> result.success(null)
                    else -> result.notImplemented()
                }
            }
    }
}
