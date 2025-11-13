package com.sikapay

import android.content.Context
import android.util.Log
import androidx.preference.PreferenceManager
import org.json.JSONObject
import java.io.File
import java.io.FileWriter
import java.io.FileReader
import java.io.BufferedReader
import java.io.OutputStream
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.Executors

/**
 * Service pour logger les erreurs vers le backend
 * Envoie les erreurs de manière asynchrone pour ne pas bloquer l'application
 * 
 * 🔥 CRITIQUE : Si l'API URL n'est pas configurée, les erreurs sont stockées localement
 * et envoyées au backend dès que l'API URL est disponible
 */
class ErrorLogger {
    companion object {
        private const val TAG = "ErrorLogger"
        private val executor = Executors.newSingleThreadExecutor()
        private const val PENDING_ERRORS_FILE = "sikapay_pending_errors.json"
        private const val MAX_PENDING_ERRORS = 500 // Limite pour éviter de stocker trop d'erreurs
        
        /**
         * 🔥 CRITIQUE : Stocke une erreur localement pour l'envoyer plus tard
         */
        private fun storeErrorLocally(context: Context, errorMessage: String, exception: Exception? = null) {
            try {
                val errorsFile = File(context.filesDir, PENDING_ERRORS_FILE)
                val errorsList = mutableListOf<JSONObject>()
                
                // Lire les erreurs existantes
                if (errorsFile.exists()) {
                    try {
                        val content = errorsFile.readText()
                        if (content.isNotEmpty()) {
                            val jsonArray = org.json.JSONArray(content)
                            for (i in 0 until jsonArray.length()) {
                                errorsList.add(jsonArray.getJSONObject(i))
                            }
                        }
                    } catch (e: Exception) {
                        Log.w(TAG, "⚠️ Erreur lecture erreurs en attente: ${e.message}")
                    }
                }
                
                // Ajouter la nouvelle erreur
                val errorJson = JSONObject().apply {
                    put("message", errorMessage)
                    put("exception", exception?.javaClass?.simpleName ?: "N/A")
                    put("exceptionMessage", exception?.message ?: "N/A")
                    put("stackTrace", exception?.stackTraceToString() ?: "N/A")
                    put("timestamp", System.currentTimeMillis())
                }
                errorsList.add(errorJson)
                
                // Limiter le nombre d'erreurs stockées
                if (errorsList.size > MAX_PENDING_ERRORS) {
                    errorsList.removeAt(0) // Supprimer la plus ancienne
                }
                
                // Sauvegarder les erreurs
                val jsonArray = org.json.JSONArray(errorsList)
                FileWriter(errorsFile).use { it.write(jsonArray.toString()) }
                
                Log.d(TAG, "💾 Erreur stockée localement (${errorsList.size} erreurs en attente)")
            } catch (e: Exception) {
                Log.e(TAG, "❌ Erreur stockage erreur localement: ${e.message}")
            }
        }
        
        /**
         * 🔥 CRITIQUE : Envoie les erreurs en attente au backend
         */
        fun sendPendingErrors(context: Context) {
            executor.execute {
                try {
                    val prefs = PreferenceManager.getDefaultSharedPreferences(context)
                    val apiUrl = prefs.getString("sikapay_api_url", null)
                    
                    if (apiUrl == null || apiUrl.isEmpty()) {
                        Log.d(TAG, "⚠️ API URL non disponible - Erreurs en attente non envoyées")
                        return@execute
                    }
                    
                    val errorsFile = File(context.filesDir, PENDING_ERRORS_FILE)
                    if (!errorsFile.exists()) {
                        return@execute
                    }
                    
                    val errorsList = mutableListOf<JSONObject>()
                    try {
                        val content = errorsFile.readText()
                        if (content.isNotEmpty()) {
                            val jsonArray = org.json.JSONArray(content)
                            for (i in 0 until jsonArray.length()) {
                                errorsList.add(jsonArray.getJSONObject(i))
                            }
                        }
                    } catch (e: Exception) {
                        Log.w(TAG, "⚠️ Erreur lecture erreurs en attente: ${e.message}")
                        return@execute
                    }
                    
                    if (errorsList.isEmpty()) {
                        return@execute
                    }
                    
                    Log.d(TAG, "📤 Envoi de ${errorsList.size} erreurs en attente au backend...")
                    
                    val endpoint = "$apiUrl/api/logs/errors"
                    val url = URL(endpoint)
                    
                    var sentCount = 0
                    for (errorJson in errorsList) {
                        try {
                            val connection = url.openConnection() as HttpURLConnection
                            connection.requestMethod = "POST"
                            connection.setRequestProperty("Content-Type", "application/json")
                            connection.doOutput = true
                            connection.connectTimeout = 5000
                            connection.readTimeout = 5000
                            
                            val jsonData = JSONObject().apply {
                                put("message", errorJson.getString("message"))
                                put("level", "ERROR")
                                put("timestamp", errorJson.optLong("timestamp", System.currentTimeMillis()))
                            }
                            
                            val outputStream: OutputStream = connection.outputStream
                            outputStream.write(jsonData.toString().toByteArray(Charsets.UTF_8))
                            outputStream.flush()
                            outputStream.close()
                            
                            val responseCode = connection.responseCode
                            if (responseCode in 200..299) {
                                sentCount++
                            }
                            
                            connection.disconnect()
                        } catch (e: Exception) {
                            Log.w(TAG, "⚠️ Erreur envoi erreur en attente: ${e.message}")
                        }
                    }
                    
                    if (sentCount == errorsList.size) {
                        // Toutes les erreurs ont été envoyées, supprimer le fichier
                        errorsFile.delete()
                        Log.d(TAG, "✅ Toutes les erreurs en attente ont été envoyées au backend")
                    } else {
                        // Certaines erreurs n'ont pas été envoyées, les garder pour plus tard
                        Log.w(TAG, "⚠️ Seulement $sentCount/${errorsList.size} erreurs ont été envoyées")
                    }
                } catch (e: Exception) {
                    Log.e(TAG, "❌ Erreur envoi erreurs en attente: ${e.message}")
                }
            }
        }
        
        /**
         * Envoie un message d'erreur au backend de manière asynchrone
         * Si l'API URL n'est pas disponible, l'erreur est stockée localement
         * @param context Le contexte de l'application
         * @param errorMessage Le message d'erreur à logger
         * @param exception L'exception optionnelle (sera convertie en string)
         */
        fun logError(context: Context, errorMessage: String, exception: Exception? = null) {
            executor.execute {
                try {
                    val prefs = PreferenceManager.getDefaultSharedPreferences(context)
                    val apiUrl = prefs.getString("sikapay_api_url", null)
                    
                    if (apiUrl == null || apiUrl.isEmpty()) {
                        // 🔥 CRITIQUE : Stocker l'erreur localement si l'API URL n'est pas disponible
                        Log.w(TAG, "⚠️ API URL non configurée - Erreur stockée localement pour envoi ultérieur")
                        storeErrorLocally(context, errorMessage, exception)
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
                            // Si l'envoi échoue, stocker localement
                            storeErrorLocally(context, errorMessage, exception)
                        }
                    } finally {
                        connection.disconnect()
                    }
                } catch (e: Exception) {
                    // Ne pas logger l'erreur de logging pour éviter les boucles infinies
                    Log.e(TAG, "❌ Erreur lors de l'envoi de l'erreur au backend: ${e.message}")
                    // Stocker localement en cas d'erreur
                    try {
                        storeErrorLocally(context, errorMessage, exception)
                    } catch (storeError: Exception) {
                        // Ignorer si même le stockage local échoue
                    }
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
        
        /**
         * 🔥 CRITIQUE : Envoie un message d'erreur au backend de manière SYNCHRONE (bloquant)
         * Cette méthode est utilisée pour envoyer les erreurs critiques AVANT un crash
         * Si l'API URL n'est pas disponible, l'erreur est stockée localement
         * @param context Le contexte de l'application
         * @param errorMessage Le message d'erreur à logger
         * @param exception L'exception optionnelle (sera convertie en string)
         */
        fun logErrorSync(context: Context, errorMessage: String, exception: Exception? = null) {
            try {
                val prefs = PreferenceManager.getDefaultSharedPreferences(context)
                val apiUrl = prefs.getString("sikapay_api_url", null)
                
                // Construire le message complet
                val fullMessage = if (exception != null) {
                    "$errorMessage\n\nException: ${exception.javaClass.simpleName}\nMessage: ${exception.message}\nStackTrace: ${exception.stackTraceToString()}"
                } else {
                    errorMessage
                }
                
                if (apiUrl == null || apiUrl.isEmpty()) {
                    // 🔥 CRITIQUE : Stocker l'erreur localement si l'API URL n'est pas disponible
                    Log.w(TAG, "⚠️ API URL non configurée - Erreur stockée localement (SYNC)")
                    storeErrorLocally(context, errorMessage, exception)
                    return
                }
                
                val endpoint = "$apiUrl/api/logs/errors"
                Log.d(TAG, "🌍 Envoi erreur au backend (SYNC): $endpoint")
                
                val url = URL(endpoint)
                val connection = url.openConnection() as HttpURLConnection
                
                try {
                    connection.requestMethod = "POST"
                    connection.setRequestProperty("Content-Type", "application/json")
                    connection.doOutput = true
                    connection.connectTimeout = 3000 // 3 secondes max pour ne pas bloquer trop longtemps
                    connection.readTimeout = 3000
                    
                    // Créer le JSON
                    val jsonData = JSONObject().apply {
                        put("message", fullMessage)
                        put("level", "CRITICAL")
                        put("timestamp", System.currentTimeMillis())
                    }
                    
                    // Envoyer les données
                    val outputStream: OutputStream = connection.outputStream
                    outputStream.write(jsonData.toString().toByteArray(Charsets.UTF_8))
                    outputStream.flush()
                    outputStream.close()
                    
                        val responseCode = connection.responseCode
                        if (responseCode in 200..299) {
                            Log.d(TAG, "✅ Erreur loggée au backend avec succès (SYNC, code: $responseCode)")
                        } else {
                            val errorStream = connection.errorStream
                            val errorBody = errorStream?.bufferedReader()?.use { it.readText() } ?: "N/A"
                            Log.w(TAG, "⚠️ Erreur lors du log au backend (SYNC, code: $responseCode): $errorBody")
                            // Si l'envoi échoue, stocker localement
                            storeErrorLocally(context, errorMessage, exception)
                        }
                    } finally {
                        connection.disconnect()
                    }
                } catch (e: Exception) {
                    // Ne pas logger l'erreur de logging pour éviter les boucles infinies
                    // Mais on log quand même localement pour le débogage
                    Log.e(TAG, "❌ Erreur lors de l'envoi de l'erreur au backend (SYNC): ${e.message}")
                    // Stocker localement en cas d'erreur
                    try {
                        storeErrorLocally(context, errorMessage, exception)
                    } catch (storeError: Exception) {
                        // Ignorer si même le stockage local échoue
                    }
                    // Ne pas relancer l'exception pour ne pas causer un double crash
                }
            }
        }
}

