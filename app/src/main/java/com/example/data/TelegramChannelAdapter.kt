package com.example.data

import com.example.BuildConfig
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import org.json.JSONObject
import java.util.concurrent.TimeUnit

sealed class ChannelSendResult {
    data class SentTelegram(val note: String) : ChannelSendResult()
    data class FallbackToSim(val reason: String) : ChannelSendResult()
}

/**
 * Lightweight, safe HTTP adapter for the official Telegram Bot API.
 * Reads TELEGRAM_BOT_TOKEN exclusively from BuildConfig (configured via AI Studio Secrets / .env).
 * Never logs or exposes the token in errors or UI. Falls back gracefully to simulation if unset/offline.
 */
object TelegramChannelAdapter {

    private val client = OkHttpClient.Builder()
        .connectTimeout(8, TimeUnit.SECONDS)
        .readTimeout(8, TimeUnit.SECONDS)
        .writeTimeout(8, TimeUnit.SECONDS)
        .build()

    private val jsonMediaType = "application/json; charset=utf-8".toMediaType()
    private val validChatIdRegex = Regex("^-?\\d{5,20}$")

    private const val DEFAULT_PLACEHOLDER = "TELEGRAM_BOT_TOKEN_DEFAULT_VALUE"

    private fun normalizedToken(): String {
        val raw = BuildConfig.TELEGRAM_BOT_TOKEN.trim().removeSurrounding("\"")
        return if (raw.isEmpty() || raw == DEFAULT_PLACEHOLDER) "" else raw
    }

    fun isConfigured(): Boolean = normalizedToken().isNotEmpty()

    suspend fun sendMessage(
        chatId: String?,
        text: String
    ): ChannelSendResult = withContext(Dispatchers.IO) {
        val token = normalizedToken()
        if (token.isEmpty()) {
            return@withContext ChannelSendResult.FallbackToSim(
                "Token Telegram belum diatur di Secrets — memakai balasan simulasi."
            )
        }
        val cleanChatId = chatId?.trim().orEmpty()
        if (!validChatIdRegex.matches(cleanChatId)) {
            return@withContext ChannelSendResult.FallbackToSim(
                "Toko uji belum terhubung ke Bot Telegram (Start dulu) — memakai simulasi."
            )
        }
        return@withContext runCatching {
            val payload = JSONObject()
                .put("chat_id", cleanChatId)
                .put("text", text.take(3500))
                .toString()
            val request = Request.Builder()
                .url("https://api.telegram.org/bot$token/sendMessage")
                .post(payload.toRequestBody(jsonMediaType))
                .build()
            client.newCall(request).execute().use { response ->
                if (!response.isSuccessful) {
                    ChannelSendResult.FallbackToSim(
                        "Telegram HTTP ${response.code} — otomatis beralih ke balasan simulasi."
                    )
                } else {
                    val body = response.body?.string().orEmpty()
                    val ok = runCatching { JSONObject(body).optBoolean("ok", false) }.getOrDefault(false)
                    if (ok) {
                        ChannelSendResult.SentTelegram("Pesan terkirim lewat Telegram Bot API.")
                    } else {
                        ChannelSendResult.FallbackToSim(
                            "Respon Telegram tidak valid — otomatis beralih ke simulasi."
                        )
                    }
                }
            }
        }.getOrElse {
            ChannelSendResult.FallbackToSim(
                "Koneksi Telegram tidak tersedia — otomatis memakai balasan simulasi."
            )
        }
    }
}
