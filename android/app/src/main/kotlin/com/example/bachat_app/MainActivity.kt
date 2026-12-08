package com.example.bachat_app

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.speech.RecognizerIntent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val SPEECH_CHANNEL = "bachat_app/speech"
        private const val SHARE_CHANNEL = "bachat_app/share"
        private const val SPEECH_REQUEST_CODE = 4019
    }

    private var pendingSpeechResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SPEECH_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "listenOnce") {
                    val locale = call.argument<String>("locale") ?: "en-US"
                    val prompt = call.argument<String>("prompt") ?: "Speak"
                    launchSpeechRecognizer(locale, prompt, result)
                } else {
                    result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SHARE_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openWhatsApp" -> {
                        val phone = call.argument<String>("phone") ?: ""
                        val text = call.argument<String>("text") ?: ""
                        result.success(launchWhatsApp(phone, text))
                    }
                    "shareText" -> {
                        val title = call.argument<String>("title") ?: "Share"
                        val text = call.argument<String>("text") ?: ""
                        result.success(launchTextShare(title, text))
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun launchWhatsApp(phone: String, text: String): Boolean {
        val encodedText = Uri.encode(text)
        val url = if (phone.isNotEmpty()) {
            "https://wa.me/$phone?text=$encodedText"
        } else {
            "https://wa.me/?text=$encodedText"
        }
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
        return try {
            startActivity(intent)
            true
        } catch (_: Exception) {
            launchTextShare("WhatsApp", text)
        }
    }

    private fun launchTextShare(title: String, text: String): Boolean {
        val sendIntent = Intent(Intent.ACTION_SEND).apply {
            type = "text/plain"
            putExtra(Intent.EXTRA_TEXT, text)
        }
        return try {
            startActivity(Intent.createChooser(sendIntent, title))
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun launchSpeechRecognizer(
        locale: String,
        prompt: String,
        result: MethodChannel.Result
    ) {
        pendingSpeechResult?.success(null)
        pendingSpeechResult = result

        val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
            putExtra(
                RecognizerIntent.EXTRA_LANGUAGE_MODEL,
                RecognizerIntent.LANGUAGE_MODEL_FREE_FORM
            )
            putExtra(RecognizerIntent.EXTRA_LANGUAGE, locale)
            putExtra(RecognizerIntent.EXTRA_LANGUAGE_PREFERENCE, locale)
            putExtra(RecognizerIntent.EXTRA_ONLY_RETURN_LANGUAGE_PREFERENCE, locale)
            putExtra(RecognizerIntent.EXTRA_PROMPT, prompt)
        }

        try {
            @Suppress("DEPRECATION")
            startActivityForResult(intent, SPEECH_REQUEST_CODE)
        } catch (e: ActivityNotFoundException) {
            pendingSpeechResult?.error("UNAVAILABLE", e.message, null)
            pendingSpeechResult = null
        }
    }

    @Deprecated("Required for compatibility with FlutterActivity")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == SPEECH_REQUEST_CODE) {
            val callback = pendingSpeechResult
            pendingSpeechResult = null
            if (resultCode == Activity.RESULT_OK && data != null) {
                val matches = data.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS)
                callback?.success(matches?.firstOrNull())
            } else {
                callback?.success(null)
            }
        }
    }
}
