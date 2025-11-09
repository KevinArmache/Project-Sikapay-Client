package com.sikapay

import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.plugin.common.MethodChannel
import android.util.Log
import androidx.preference.PreferenceManager
import org.json.JSONObject

class MainActivity : FlutterActivity() {
    companion object {
        private const val TAG = "MainActivity"
        private const val ENGINE_ID = "sikapay_engine"
        private const val CHANNEL = "sikapay/sms"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        // Enregistrer l'engine dans le cache
        FlutterEngineCache.getInstance().put(ENGINE_ID, flutterEngine)
        Log.d(TAG, "✅ FlutterEngine configuré et mis en cache")

        // Configurer le MethodChannel
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        
        // Traiter les SMS en attente au démarrage
        processPendingSms(flutterEngine)
        
        // Démarrer le service foreground
        startSmsService()
    }

    private fun processPendingSms(flutterEngine: FlutterEngine) {
        try {
            val prefs = PreferenceManager.getDefaultSharedPreferences(this)
            val pendingSms = prefs.getString("sikapay_pending_sms", "")
            
            if (!pendingSms.isNullOrEmpty()) {
                Log.d(TAG, "📨 Traitement des SMS en attente: $pendingSms")
                
                val smsList = pendingSms.split("||")
                val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
                
                for (smsJson in smsList) {
                    try {
                        val json = JSONObject(smsJson)
                        val sender = json.getString("sender")
                        val body = json.getString("body")
                        val timestamp = json.getLong("ts")
                        
                        val payload = mapOf(
                            "sender" to sender,
                            "body" to body,
                            "received_at" to timestamp
                        )
                        
                        channel.invokeMethod("onSmsReceived", payload)
                        Log.d(TAG, "✅ SMS en attente traité: $sender")
                    } catch (e: Exception) {
                        Log.e(TAG, "❌ Erreur traitement SMS en attente: ${e.message}")
                    }
                }
                
                // Nettoyer après traitement
                prefs.edit().remove("sikapay_pending_sms").apply()
                Log.d(TAG, "🧹 SMS en attente nettoyés")
            }
        } catch (e: Exception) {
            Log.e(TAG, "❌ Erreur lors du traitement des SMS en attente: ${e.message}")
        }
    }

    private fun startSmsService() {
        try {
            // Le service sera démarré par SikapayApplication.onCreate()
            // Mais on le démarre aussi ici pour être sûr qu'il est actif
            SmsForegroundService.startService(this)
            Log.d(TAG, "🚀 Service SMS démarré depuis MainActivity")
        } catch (e: Exception) {
            Log.e(TAG, "❌ Erreur démarrage service: ${e.message}", e)
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        FlutterEngineCache.getInstance().remove(ENGINE_ID)
        Log.d(TAG, "🧹 FlutterEngine retiré du cache")
    }
}