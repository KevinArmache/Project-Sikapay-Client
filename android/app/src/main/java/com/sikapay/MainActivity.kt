package com.sikapay

import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.plugin.common.MethodChannel
import android.util.Log
import androidx.preference.PreferenceManager
import org.json.JSONObject
import org.json.JSONException

class MainActivity : FlutterActivity() {
    companion object {
        private const val TAG = "MainActivity"
        private const val ENGINE_ID = "sikapay_engine"
        private const val CHANNEL = "sikapay/sms"
        private const val CONFIG_CHANNEL = "sikapay/config"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        // Enregistrer l'engine dans le cache
        FlutterEngineCache.getInstance().put(ENGINE_ID, flutterEngine)
        Log.d(TAG, "✅ FlutterEngine configuré et mis en cache")

        // Configurer le MethodChannel pour les SMS
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        
        // Configurer le MethodChannel pour la configuration (credentials)
        val configChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CONFIG_CHANNEL)
        configChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "saveCredentials" -> {
                    try {
                        @Suppress("UNCHECKED_CAST")
                        val args = call.arguments as? Map<String, Any?>
                        val apiUrl = args?.get("apiUrl") as? String
                        val token = args?.get("token") as? String
                        val userId = args?.get("userId") as? String
                        
                        val prefs = PreferenceManager.getDefaultSharedPreferences(this)
                        val editor = prefs.edit()
                        
                        if (apiUrl != null) {
                            editor.putString("sikapay_api_url", apiUrl)
                            Log.d(TAG, "✅ API URL sauvegardée dans SharedPreferences")
                        }
                        if (token != null) {
                            editor.putString("sikapay_auth_token", token)
                            Log.d(TAG, "✅ Token sauvegardé dans SharedPreferences")
                        }
                        if (userId != null) {
                            editor.putString("sikapay_user_id", userId)
                            Log.d(TAG, "✅ User ID sauvegardé dans SharedPreferences")
                        }
                        
                        editor.apply()
                        result.success(true)
                        Log.d(TAG, "✅ Credentials synchronisés vers SharedPreferences")
                    } catch (e: Exception) {
                        Log.e(TAG, "❌ Erreur sauvegarde credentials: ${e.message}", e)
                        ErrorLogger.logError(this, "MainActivity - Erreur sauvegarde credentials", e)
                        result.error("SAVE_ERROR", e.message, null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
        
        // Traiter les SMS en attente au démarrage
        processPendingSms(flutterEngine)
        
        // Démarrer le service foreground
        startSmsService()
    }

    private fun processPendingSms(flutterEngine: FlutterEngine) {
        // 🔥 CRITIQUE : Traiter les SMS en attente de manière sécurisée
        // Utiliser un délai pour s'assurer que Flutter est complètement initialisé
        android.os.Handler(android.os.Looper.getMainLooper()).postDelayed({
            try {
                val prefs = PreferenceManager.getDefaultSharedPreferences(this)
                val pendingSms = prefs.getString("sikapay_pending_sms", "")
                
                if (pendingSms != null && pendingSms.isNotEmpty()) {
                    Log.d(TAG, "📨 Traitement des SMS en attente: ${pendingSms.length} caractères")
                    
                    // Vérifier que FlutterEngine est toujours valide
                    if (flutterEngine.dartExecutor.binaryMessenger == null) {
                        Log.w(TAG, "⚠️ FlutterEngine non valide - SMS en attente non traités")
                        return@postDelayed
                    }
                    
                    val smsList = pendingSms.split("||")
                    val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
                    
                    var processedCount = 0
                    for (smsJson in smsList) {
                        try {
                            if (smsJson.isBlank()) continue
                            
                            val json = JSONObject(smsJson)
                            val sender = json.getString("sender")
                            val body = json.getString("body")
                            val timestamp = json.getLong("ts")
                            
                            val payload: Map<String, Any> = mapOf(
                                "sender" to sender,
                                "body" to body,
                                "received_at" to timestamp
                            )
                            
                            channel.invokeMethod("onSmsReceived", payload)
                            processedCount++
                            Log.d(TAG, "✅ SMS en attente traité: $sender")
                            
                            // Petite pause entre chaque SMS pour éviter la surcharge
                            Thread.sleep(100)
                        } catch (e: JSONException) {
                            Log.e(TAG, "❌ Erreur parsing JSON SMS en attente: ${e.message}")
                            ErrorLogger.logError(this, "MainActivity - Erreur parsing JSON SMS en attente", e)
                        } catch (e: Exception) {
                            Log.e(TAG, "❌ Erreur traitement SMS en attente: ${e.message}", e)
                            ErrorLogger.logError(this, "MainActivity - Erreur traitement SMS en attente", e)
                        }
                    }
                    
                    // Nettoyer après traitement seulement si tout s'est bien passé
                    if (processedCount > 0) {
                        val editor = prefs.edit()
                        editor.remove("sikapay_pending_sms")
                        editor.apply()
                        Log.d(TAG, "🧹 $processedCount SMS en attente nettoyés")
                    }
                }
            } catch (e: Exception) {
                Log.e(TAG, "❌ Erreur lors du traitement des SMS en attente: ${e.message}", e)
                ErrorLogger.logError(this, "MainActivity - Erreur lors du traitement des SMS en attente", e)
            }
        }, 2000) // Attendre 2 secondes pour que Flutter soit complètement prêt
    }

    private fun startSmsService() {
        try {
            // Le service sera démarré par SikapayApplication.onCreate()
            // Mais on le démarre aussi ici pour être sûr qu'il est actif
            SmsForegroundService.startService(this)
            Log.d(TAG, "🚀 Service SMS démarré depuis MainActivity")
        } catch (e: Exception) {
            Log.e(TAG, "❌ Erreur démarrage service: ${e.message}", e)
            ErrorLogger.logError(this, "MainActivity - Erreur démarrage service", e)
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        FlutterEngineCache.getInstance().remove(ENGINE_ID)
        Log.d(TAG, "🧹 FlutterEngine retiré du cache")
    }
}