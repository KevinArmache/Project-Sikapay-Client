package com.sikapay

import android.content.Context
import android.util.Log
import androidx.preference.PreferenceManager
import org.json.JSONObject
import java.io.OutputStream
import java.net.HttpURLConnection
import java.net.URL
import java.text.SimpleDateFormat
import java.util.*
import java.util.concurrent.Executors

/**
 * Service pour envoyer les SMS directement au backend depuis Android
 * Fonctionne même si Flutter n'est pas disponible
 */
class SmsBackendService {
    companion object {
        private const val TAG = "SmsBackendService"
        private val executor = Executors.newSingleThreadExecutor()
        
        /**
         * Envoie un SMS au backend de manière asynchrone
         */
        fun sendSmsToBackend(context: Context, sender: String, body: String) {
            executor.execute {
                try {
                    val prefs = PreferenceManager.getDefaultSharedPreferences(context)
                    val apiUrl = prefs.getString("sikapay_api_url", null)
                    val token = prefs.getString("sikapay_auth_token", null)
                    val userId = prefs.getString("sikapay_user_id", null)
                    
                    if (apiUrl == null) {
                        Log.w(TAG, "⚠️ API URL non configurée - SMS non envoyé au backend")
                        return@execute
                    }
                    
                    val endpoint = "$apiUrl/api/messages/parse-sms/"
                    Log.d(TAG, "🌍 Envoi SMS au backend: $endpoint")
                    
                    val url = URL(endpoint)
                    val connection = url.openConnection() as HttpURLConnection
                    
                    try {
                        connection.requestMethod = "POST"
                        connection.setRequestProperty("Content-Type", "application/json")
                        if (token != null) {
                            connection.setRequestProperty("Authorization", "Bearer $token")
                        }
                        connection.doOutput = true
                        connection.connectTimeout = 10000
                        connection.readTimeout = 10000
                        
                        // Créer le JSON
                        val jsonData = JSONObject().apply {
                            put("sender", sender)
                            put("content", body)
                            if (userId != null) {
                                put("user_id", userId)
                            }
                            val sdf = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", Locale.US)
                            sdf.timeZone = TimeZone.getTimeZone("UTC")
                            put("received_at", sdf.format(Date()))
                        }
                        
                        // Envoyer les données
                        val outputStream: OutputStream = connection.outputStream
                        outputStream.write(jsonData.toString().toByteArray(Charsets.UTF_8))
                        outputStream.flush()
                        outputStream.close()
                        
                        val responseCode = connection.responseCode
                        if (responseCode in 200..299) {
                            Log.d(TAG, "✅ SMS envoyé au backend avec succès (code: $responseCode)")
                        } else {
                            val errorStream = connection.errorStream
                            val errorBody = errorStream?.bufferedReader()?.use { it.readText() } ?: "N/A"
                            Log.w(TAG, "⚠️ Erreur backend (code: $responseCode): $errorBody")
                        }
                    } finally {
                        connection.disconnect()
                    }
                } catch (e: Exception) {
                    Log.e(TAG, "❌ Erreur lors de l'envoi au backend: ${e.message}", e)
                    ErrorLogger.logError(context, "SmsBackendService - Erreur lors de l'envoi au backend", e)
                }
            }
        }
    }
}

