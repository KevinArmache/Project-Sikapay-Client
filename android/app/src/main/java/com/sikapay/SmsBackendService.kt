package com.sikapay

import android.content.Context
import android.util.Log
import androidx.preference.PreferenceManager
import org.json.JSONObject
import java.io.OutputStream
import java.net.HttpURLConnection
import java.net.SocketException
import java.net.SocketTimeoutException
import java.net.UnknownHostException
import java.net.URL
import java.text.SimpleDateFormat
import java.util.*
import java.util.concurrent.Executors

/**
 * Service pour envoyer les SMS directement au backend depuis Android
 * Fonctionne même si Flutter n'est pas disponible
 * Gère les erreurs réseau avec retry automatique
 */
class SmsBackendService {
    companion object {
        private const val TAG = "SmsBackendService"
        private val executor = Executors.newSingleThreadExecutor()
        private const val MAX_RETRIES = 3 // Nombre maximum de tentatives
        private const val RETRY_DELAY_MS = 2000L // Délai entre les tentatives (2 secondes)
        private const val CONNECT_TIMEOUT = 15000 // 15 secondes
        private const val READ_TIMEOUT = 15000 // 15 secondes
        
        /**
         * Envoie un SMS au backend de manière asynchrone avec retry automatique
         * @param onSuccess Callback appelé si l'envoi réussit
         * @param onError Callback appelé si l'envoi échoue après toutes les tentatives
         */
        fun sendSmsToBackend(
            context: Context, 
            sender: String, 
            body: String,
            onSuccess: (() -> Unit)? = null,
            onError: ((Exception?) -> Unit)? = null
        ) {
            executor.execute {
                var lastException: Exception? = null
                
                for (attempt in 1..MAX_RETRIES) {
                    try {
                        val prefs = PreferenceManager.getDefaultSharedPreferences(context)
                        val apiUrl = prefs.getString("sikapay_api_url", null)
                        val token = prefs.getString("sikapay_auth_token", null)
                        val userId = prefs.getString("sikapay_user_id", null)
                        
                        if (apiUrl == null) {
                            Log.w(TAG, "⚠️ API URL non configurée - SMS non envoyé au backend")
                            ErrorLogger.logError(context, "SmsBackendService - API URL non configurée", null)
                            onError?.invoke(Exception("API URL non configurée"))
                            return@execute
                        }
                        
                        val endpoint = "$apiUrl/api/messages/parse-sms/"
                        if (attempt == 1) {
                            Log.d(TAG, "🌍 Envoi SMS au backend: $endpoint")
                        } else {
                            Log.d(TAG, "🔄 Tentative $attempt/$MAX_RETRIES - Envoi SMS au backend: $endpoint")
                        }
                        
                        val url = URL(endpoint)
                        var connection: HttpURLConnection? = null
                        
                        try {
                            connection = url.openConnection() as HttpURLConnection
                            
                            // Configuration de la connexion avec timeouts augmentés
                            connection.requestMethod = "POST"
                            connection.setRequestProperty("Content-Type", "application/json")
                            connection.setRequestProperty("Connection", "close") // Fermer la connexion après usage
                            if (token != null) {
                                connection.setRequestProperty("Authorization", "Bearer $token")
                            }
                            connection.doOutput = true
                            connection.connectTimeout = CONNECT_TIMEOUT
                            connection.readTimeout = READ_TIMEOUT
                            connection.useCaches = false // Désactiver le cache
                            connection.instanceFollowRedirects = false
                            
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
                            val jsonBytes = jsonData.toString().toByteArray(Charsets.UTF_8)
                            connection.setRequestProperty("Content-Length", jsonBytes.size.toString())
                            
                            val outputStream: OutputStream = connection.outputStream
                            outputStream.write(jsonBytes)
                            outputStream.flush()
                            outputStream.close()
                            
                            // Lire la réponse
                            val responseCode = connection.responseCode
                            if (responseCode in 200..299) {
                                Log.d(TAG, "✅ SMS envoyé au backend avec succès (code: $responseCode, tentative: $attempt)")
                                onSuccess?.invoke()
                                return@execute // Succès, sortir de la boucle
                            } else if (responseCode == 404) {
                                // Erreur 404 = SMS reçu par le backend mais opérateur non reconnu
                                // On considère cela comme un succès car le SMS a bien été transmis
                                val errorStream = connection.errorStream
                                val errorBody = errorStream?.bufferedReader()?.use { it.readText() } ?: "N/A"
                                Log.d(TAG, "✅ SMS transmis au backend (code: 404 - opérateur non reconnu): $errorBody")
                                onSuccess?.invoke() // Traiter comme un succès
                                return@execute
                            } else {
                                val errorStream = connection.errorStream
                                val errorBody = errorStream?.bufferedReader()?.use { it.readText() } ?: "N/A"
                                Log.w(TAG, "⚠️ Erreur backend (code: $responseCode): $errorBody")
                                lastException = Exception("Erreur backend: code $responseCode - $errorBody")
                                
                                // Pour les autres erreurs 4xx (client), ne pas retry
                                if (responseCode in 400..499) {
                                    ErrorLogger.logError(context, "SmsBackendService - Erreur client (code: $responseCode): $errorBody", lastException)
                                    onError?.invoke(lastException)
                                    return@execute
                                }
                                // Pour les erreurs 5xx (serveur), retry
                            }
                        } catch (e: SocketException) {
                            lastException = e
                            Log.w(TAG, "⚠️ SocketException (tentative $attempt/$MAX_RETRIES): ${e.message}")
                            
                            // Si c'est la dernière tentative, logger l'erreur
                            if (attempt == MAX_RETRIES) {
                                ErrorLogger.logError(context, "SmsBackendService - SocketException après $MAX_RETRIES tentatives: ${e.message}", e)
                            }
                        } catch (e: SocketTimeoutException) {
                            lastException = e
                            Log.w(TAG, "⚠️ SocketTimeoutException (tentative $attempt/$MAX_RETRIES): ${e.message}")
                            
                            if (attempt == MAX_RETRIES) {
                                ErrorLogger.logError(context, "SmsBackendService - SocketTimeoutException après $MAX_RETRIES tentatives: ${e.message}", e)
                            }
                        } catch (e: UnknownHostException) {
                            lastException = e
                            Log.w(TAG, "⚠️ UnknownHostException/DNS erreur (tentative $attempt/$MAX_RETRIES): ${e.message}")
                            
                            // Erreur DNS - retry car c'est souvent temporaire
                            if (attempt == MAX_RETRIES) {
                                ErrorLogger.logError(context, "SmsBackendService - UnknownHostException après $MAX_RETRIES tentatives: ${e.message}", e)
                            }
                        } catch (e: Exception) {
                            lastException = e
                            Log.e(TAG, "❌ Erreur réseau (tentative $attempt/$MAX_RETRIES): ${e.message}", e)
                            
                            // Si c'est une erreur non-réseau, ne pas retry
                            if (e !is SocketException && e !is SocketTimeoutException && e !is java.net.ConnectException && e !is UnknownHostException) {
                                ErrorLogger.logError(context, "SmsBackendService - Erreur lors de l'envoi au backend: ${e.message}", e)
                                onError?.invoke(e)
                                return@execute
                            }
                            
                            if (attempt == MAX_RETRIES) {
                                ErrorLogger.logError(context, "SmsBackendService - Erreur après $MAX_RETRIES tentatives: ${e.message}", e)
                            }
                        } finally {
                            // Fermer proprement la connexion
                            try {
                                connection?.disconnect()
                            } catch (e: Exception) {
                                // Ignorer les erreurs de fermeture
                            }
                        }
                        
                        // Si ce n'est pas la dernière tentative, attendre avant de réessayer
                        if (attempt < MAX_RETRIES) {
                            try {
                                Thread.sleep(RETRY_DELAY_MS)
                            } catch (e: InterruptedException) {
                                Thread.currentThread().interrupt()
                                onError?.invoke(Exception("Interruption lors du retry"))
                                return@execute
                            }
                        }
                        
                    } catch (e: Exception) {
                        lastException = e
                        Log.e(TAG, "❌ Erreur critique (tentative $attempt/$MAX_RETRIES): ${e.message}", e)
                        if (attempt == MAX_RETRIES) {
                            ErrorLogger.logError(context, "SmsBackendService - Erreur critique après $MAX_RETRIES tentatives: ${e.message}", e)
                        }
                        
                        if (attempt < MAX_RETRIES) {
                            try {
                                Thread.sleep(RETRY_DELAY_MS)
                            } catch (ie: InterruptedException) {
                                Thread.currentThread().interrupt()
                                onError?.invoke(Exception("Interruption lors du retry"))
                                return@execute
                            }
                        }
                    }
                }
                
                // Si on arrive ici, toutes les tentatives ont échoué
                Log.e(TAG, "❌ Échec après $MAX_RETRIES tentatives: ${lastException?.message}")
                onError?.invoke(lastException)
            }
        }
    }
}

