package com.sikapay

import android.content.Context
import android.util.Log
import androidx.preference.PreferenceManager
import org.json.JSONObject
import java.io.OutputStream
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.Executors

/**
 * Service pour logger les erreurs vers le backend
 * Envoie les erreurs de manière asynchrone pour ne pas bloquer l'application
 */
class ErrorLogger {
    companion object {
        private const val TAG = "ErrorLogger"
        private val executor = Executors.newSingleThreadExecutor()
        
        /**
         * Envoie un message d'erreur au backend de manière asynchrone
         * @param context Le contexte de l'application
         * @param errorMessage Le message d'erreur à logger
         * @param exception L'exception optionnelle (sera convertie en string)
         */
        fun logError(context: Context, errorMessage: String, exception: Exception? = null) {
            executor.execute {
                try {
                    val prefs = PreferenceManager.getDefaultSharedPreferences(context)
                    val apiUrl = prefs.getString("sikapay_api_url", null)
                    
                    if (apiUrl == null) {
                        Log.w(TAG, "⚠️ API URL non configurée - Erreur non loggée au backend")
                        return@execute
                    }
                    
                    // Construire le message complet
                    val fullMessage = if (exception != null) {
                        "$errorMessage\n\nException: ${exception.javaClass.simpleName}\nMessage: ${exception.message}\nStackTrace: ${exception.stackTraceToString()}"
                    } else {
                        errorMessage
                    }
                    
                    val endpoint = "$apiUrl/api/logs/errors"
                    Log.d(TAG, "🌍 Envoi erreur au backend: $endpoint")
                    
                    val url = URL(endpoint)
                    val connection = url.openConnection() as HttpURLConnection
                    
                    try {
                        connection.requestMethod = "POST"
                        connection.setRequestProperty("Content-Type", "application/json")
                        connection.doOutput = true
                        connection.connectTimeout = 5000 // 5 secondes max pour ne pas bloquer
                        connection.readTimeout = 5000
                        
                        // Créer le JSON
                        val jsonData = JSONObject().apply {
                            put("message", fullMessage)
                        }
                        
                        // Envoyer les données
                        val outputStream: OutputStream = connection.outputStream
                        outputStream.write(jsonData.toString().toByteArray(Charsets.UTF_8))
                        outputStream.flush()
                        outputStream.close()
                        
                        val responseCode = connection.responseCode
                        if (responseCode in 200..299) {
                            Log.d(TAG, "✅ Erreur loggée au backend avec succès (code: $responseCode)")
                        } else {
                            val errorStream = connection.errorStream
                            val errorBody = errorStream?.bufferedReader()?.use { it.readText() } ?: "N/A"
                            Log.w(TAG, "⚠️ Erreur lors du log au backend (code: $responseCode): $errorBody")
                        }
                    } finally {
                        connection.disconnect()
                    }
                } catch (e: Exception) {
                    // Ne pas logger l'erreur de logging pour éviter les boucles infinies
                    Log.e(TAG, "❌ Erreur lors de l'envoi de l'erreur au backend: ${e.message}")
                }
            }
        }
        
        /**
         * Envoie un message d'erreur simple au backend
         * @param context Le contexte de l'application
         * @param errorMessage Le message d'erreur à logger
         */
        fun logError(context: Context, errorMessage: String) {
            logError(context, errorMessage, null)
        }
    }
}

