package com.example.data

import android.content.Context
import androidx.datastore.preferences.core.booleanPreferencesKey
import androidx.datastore.preferences.core.doublePreferencesKey
import androidx.datastore.preferences.core.edit
import androidx.datastore.preferences.core.longPreferencesKey
import androidx.datastore.preferences.core.stringPreferencesKey
import androidx.datastore.preferences.preferencesDataStore
import com.example.domain.WhatsAppMode
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map

private val Context.jinawiDataStore by preferencesDataStore(name = "jinawi_prefs")

data class StoredPrefs(
    val darkTheme: Boolean = false,
    val language: String = "Bahasa Indonesia",
    val notificationsEnabled: Boolean = true,
    val ownerName: String = "Budi Santoso",
    val businessName: String = "Warung Nasi Sari Rasa",
    val sellPrice: Long = 18_000L,
    val maxCostRatio: Double = 0.40,
    val dailySpendCap: Long = 2_000_000L,
    val whatsappMode: WhatsAppMode = WhatsAppMode.SIM
)

class JinawiPreferences(private val context: Context) {
    private object Keys {
        val DARK_THEME = booleanPreferencesKey("dark_theme")
        val LANGUAGE = stringPreferencesKey("language")
        val NOTIFICATIONS = booleanPreferencesKey("notifications_enabled")
        val OWNER_NAME = stringPreferencesKey("owner_name")
        val BUSINESS_NAME = stringPreferencesKey("business_name")
        val SELL_PRICE = longPreferencesKey("sell_price")
        val MAX_COST_RATIO = doublePreferencesKey("max_cost_ratio")
        val DAILY_CAP = longPreferencesKey("daily_spend_cap")
        val WA_MODE = stringPreferencesKey("whatsapp_mode")
    }

    val prefsFlow: Flow<StoredPrefs> = context.jinawiDataStore.data.map { prefs ->
        val waCode = prefs[Keys.WA_MODE] ?: WhatsAppMode.SIM.code
        StoredPrefs(
            darkTheme = prefs[Keys.DARK_THEME] ?: false,
            language = prefs[Keys.LANGUAGE] ?: "Bahasa Indonesia",
            notificationsEnabled = prefs[Keys.NOTIFICATIONS] ?: true,
            ownerName = prefs[Keys.OWNER_NAME] ?: "Budi Santoso",
            businessName = prefs[Keys.BUSINESS_NAME] ?: "Warung Nasi Sari Rasa",
            sellPrice = prefs[Keys.SELL_PRICE] ?: 18_000L,
            maxCostRatio = prefs[Keys.MAX_COST_RATIO] ?: 0.40,
            dailySpendCap = prefs[Keys.DAILY_CAP] ?: 2_000_000L,
            whatsappMode = when (waCode) {
                WhatsAppMode.TELEGRAM.code -> WhatsAppMode.TELEGRAM
                WhatsAppMode.LINK.code -> WhatsAppMode.LINK
                else -> WhatsAppMode.SIM
            }
        )
    }

    suspend fun setDarkTheme(enabled: Boolean) {
        context.jinawiDataStore.edit { it[Keys.DARK_THEME] = enabled }
    }

    suspend fun setLanguage(lang: String) {
        context.jinawiDataStore.edit { it[Keys.LANGUAGE] = lang }
    }

    suspend fun setNotificationsEnabled(enabled: Boolean) {
        context.jinawiDataStore.edit { it[Keys.NOTIFICATIONS] = enabled }
    }

    suspend fun updateBusinessSettings(
        ownerName: String,
        businessName: String,
        sellPrice: Long,
        maxCostRatio: Double,
        dailySpendCap: Long,
        whatsappMode: WhatsAppMode
    ) {
        context.jinawiDataStore.edit {
            it[Keys.OWNER_NAME] = ownerName
            it[Keys.BUSINESS_NAME] = businessName
            it[Keys.SELL_PRICE] = sellPrice
            it[Keys.MAX_COST_RATIO] = maxCostRatio
            it[Keys.DAILY_CAP] = dailySpendCap
            it[Keys.WA_MODE] = whatsappMode.code
        }
    }
}
