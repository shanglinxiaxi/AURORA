package com.example.aurora_mobile

import com.google.ai.edge.litertlm.Backend
import com.google.ai.edge.litertlm.Conversation
import com.google.ai.edge.litertlm.ConversationConfig
import com.google.ai.edge.litertlm.Contents
import com.google.ai.edge.litertlm.SamplerConfig
import com.google.ai.edge.litertlm.Engine
import com.google.ai.edge.litertlm.EngineConfig
import java.io.File
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import java.util.concurrent.Future
import java.util.concurrent.TimeUnit
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "aurora/inference"
    private val inferenceExecutor: ExecutorService = Executors.newSingleThreadExecutor()
    private var engine: Engine? = null
    private var conversation: Conversation? = null
    private var loadedModelId: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                inferenceExecutor.execute {
                    try {
                        when (call.method) {
                            "getRuntimeStatus" -> result.success(
                                mapOf(
                                    "available" to true,
                                    "runtimeId" to "litert-lm",
                                    "modelLoaded" to (engine != null),
                                    "modelId" to loadedModelId
                                )
                            )
                            "loadModel" -> loadModel(call.argument<String>("modelPath"),
                                call.argument<String>("modelId"), result)
                            "generate" -> generate(
                                call.argument<String>("prompt"),
                                call.argument<String>("systemPrompt"),
                                call.argument<Int>("maxOutputTokens") ?: 512,
                                call.argument<Double>("temperature") ?: 0.2,
                                result
                            )
                            "unloadModel" -> {
                                unloadModel()
                                result.success(null)
                            }
                            else -> result.notImplemented()
                        }
                    } catch (error: Throwable) {
                        result.error("INFERENCE_ERROR", error.message ?: error.javaClass.simpleName, null)
                    }
                }
            }
    }

    private fun loadModel(modelPath: String?, modelId: String?, result: MethodChannel.Result) {
        require(!modelPath.isNullOrBlank()) { "Model path is required." }
        require(!modelId.isNullOrBlank()) { "Model ID is required." }
        val file = File(modelPath).canonicalFile
        require(file.isFile && file.canRead()) { "Model file does not exist or cannot be read." }
        require(file.extension.equals("litertlm", ignoreCase = true)) {
            "Unsupported model format. Expected .litertlm."
        }
        unloadModel()
        val candidate = Engine(EngineConfig(
            modelPath = file.absolutePath,
            backend = Backend.CPU(),
            cacheDir = cacheDir.absolutePath
        ))
        // Store only after successful initialization. Failed initialization must not be closed.
        candidate.initialize()
        engine = candidate
        loadedModelId = modelId
        conversation = candidate.createConversation(ConversationConfig(
            maxOutputToken = 512
        ))
        result.success(mapOf("loaded" to true, "modelId" to modelId, "runtimeId" to "litert-lm"))
    }

    private fun generate(
        prompt: String?,
        systemPrompt: String?,
        maxOutputTokens: Int,
        temperature: Double,
        result: MethodChannel.Result
    ) {
        require(engine != null && conversation != null) { "No model is loaded." }
        require(!prompt.isNullOrBlank()) { "Prompt must not be blank." }
        require(maxOutputTokens in 1..4096) { "maxOutputTokens must be between 1 and 4096." }
        require(temperature in 0.0..2.0) { "temperature must be between 0 and 2." }
        val activeEngine = engine!!
        val requestConversation = activeEngine.createConversation(ConversationConfig(
            systemInstruction = systemPrompt?.takeIf { it.isNotBlank() }?.let { Contents.of(it) },
            samplerConfig = SamplerConfig(topK = 40, topP = 0.9, temperature = temperature),
            maxOutputToken = maxOutputTokens
        ))
        val started = System.nanoTime()
        try {
            val response = requestConversation.sendMessage(prompt)
            val elapsed = TimeUnit.NANOSECONDS.toMillis(System.nanoTime() - started).toInt()
            result.success(mapOf(
                "text" to response.text,
                "runtimeId" to "litert-lm-cpu",
                "elapsedMilliseconds" to elapsed,
                "inputTokens" to 0,
                "outputTokens" to 0
            ))
        } finally {
            requestConversation.close()
        }
    }

    private fun unloadModel() {
        conversation?.let { it.close() }
        conversation = null
        engine?.let { it.close() }
        engine = null
        loadedModelId = null
    }

    override fun onDestroy() {
        try {
            val cleanup: Future<*> = inferenceExecutor.submit { unloadModel() }
            cleanup.get(5, TimeUnit.SECONDS)
        } catch (_: Throwable) {
            // Activity teardown must continue even if native cleanup fails.
        } finally {
            inferenceExecutor.shutdown()
            super.onDestroy()
        }
    }
}
