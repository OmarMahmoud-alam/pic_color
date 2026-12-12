package com.omar.pic_color.overlay

import android.content.Context
import android.media.AudioAttributes
import android.speech.tts.TextToSpeech
import android.speech.tts.Voice
import android.util.Log
import java.util.Locale

/**
 * F24: says a color's name with the system's TextToSpeech (on-device
 * voices). Started when the setting turns on, so the first word is not
 * delayed by the engine's start-up.
 */
class ColorSpeaker(private val context: Context) {
    private var tts: TextToSpeech? = null
    private var ready = false
    private var pending: Pair<String, String>? = null

    fun setEnabled(enabled: Boolean) {
        if (enabled && tts == null) {
            tts = TextToSpeech(context) { status ->
                ready = status == TextToSpeech.SUCCESS
                tts?.setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_ASSISTANCE_ACCESSIBILITY)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                        .build(),
                )
                pending?.let { (text, language) -> speak(text, language) }
                pending = null
            }
        } else if (!enabled) {
            shutdown()
        }
    }

    fun speak(text: String, language: String) {
        val engine = tts ?: return
        if (!ready) {
            pending = text to language
            return
        }
        // On-device voices only: the app never reaches the network, and a
        // server voice would also be slower than 300 ms.
        val voice = offlineVoice(engine, language) ?: run {
            Log.i(TAG, "No on-device voice for $language")
            return
        }
        if (engine.voice != voice) engine.voice = voice
        // FLUSH: a new pick cuts the previous name off.
        engine.speak(text, TextToSpeech.QUEUE_FLUSH, null, "color")
    }

    companion object {
        private const val TAG = "ColorSpeaker"

        /** An installed voice for [language] that needs no network. */
        fun offlineVoice(engine: TextToSpeech, language: String): Voice? {
            val wanted = Locale.forLanguageTag(language).language
            return engine.voices.orEmpty()
                .filter { !it.isNetworkConnectionRequired && it.locale.language == wanted }
                .filterNot { it.features.orEmpty().contains(TextToSpeech.Engine.KEY_FEATURE_NOT_INSTALLED) }
                .maxByOrNull { it.quality }
        }

        /** Answers once the engine has started, then frees it. */
        fun hasOfflineVoice(context: Context, language: String, answer: (Boolean) -> Unit) {
            lateinit var engine: TextToSpeech
            engine = TextToSpeech(context) { status ->
                val found = status == TextToSpeech.SUCCESS && offlineVoice(engine, language) != null
                engine.shutdown()
                answer(found)
            }
        }
    }

    fun shutdown() {
        tts?.shutdown()
        tts = null
        ready = false
        pending = null
    }
}
