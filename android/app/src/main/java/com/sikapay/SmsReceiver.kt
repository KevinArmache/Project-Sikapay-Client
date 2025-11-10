package com.sikapay

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.telephony.SmsMessage
import android.util.Log
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.plugin.common.MethodChannel
import android.content.SharedPreferences
import androidx.preference.PreferenceManager

class SmsReceiver : BroadcastReceiver() {

    companion object {
        private const val TAG = "SmsReceiver"
        private const val CHANNEL = "sikapay/sms"
        private const val FALLBACK_PREF_KEY = "sikapay_pending_sms"
    }

    override fun onReceive(context: Context, intent: Intent) {
        Log.d(TAG, "📱 SMS reçu, action: ${intent.action}")

        // Vérifier si c'est un SMS reçu
        if (intent.action != "android.provider.Telephony.SMS_RECEIVED") {
            return
        }

        val bundle: Bundle? = intent.extras
        if (bundle == null) {
            Log.w(TAG, "Bundle null")
            return
        }

        try {
            val pdus = bundle["pdus"] as? Array<*>
            if (pdus == null || pdus.isEmpty()) {
                Log.w(TAG, "Aucun PDU trouvé")
                return
            }

            // Traiter le SMS
            val sb = StringBuilder()
            var sender: String? = null
            val format = bundle.getString("format") // Déplacer en dehors de la boucle

            for (pdu in pdus) {
                val sms: SmsMessage = if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.M) {
                    SmsMessage.createFromPdu(pdu as ByteArray, format)
                } else {
                    @Suppress("DEPRECATION")
                    SmsMessage.createFromPdu(pdu as ByteArray)
                }
                if (sender == null) sender = sms.originatingAddress
                sb.append(sms.messageBody)
            }

            val body = sb.toString()
            val from = sender ?: "inconnu"

            Log.d(TAG, "✅ SMS capturé de $from : $body")

            // Traiter TOUS les SMS - le filtrage sera fait côté backend
            Log.d(TAG, "📨 SMS détecté, envoi au backend pour traitement...")
            processSms(context, from, body)

        } catch (e: Exception) {
            Log.e(TAG, "❌ Erreur lors du traitement SMS : ${e.message}", e)
        }
    }

    private fun processSms(context: Context, sender: String, body: String) {
        // 🔥 CRITIQUE : Démarrer le service foreground pour maintenir l'app active
        try {
            SmsForegroundService.startService(context)
            Log.d(TAG, "🚀 Service foreground démarré depuis SmsReceiver")
        } catch (e: Exception) {
            Log.e(TAG, "❌ Erreur démarrage service: ${e.message}")
        }
        
        // 🔥 CRITIQUE : Envoyer directement au backend depuis Android natif
        // Cela fonctionne même si Flutter n'est pas disponible (important pour Tecno, Xiaomi, etc.)
        try {
            SmsBackendService.sendSmsToBackend(context, sender, body)
            Log.d(TAG, "📤 SMS envoyé au backend depuis Android natif")
        } catch (e: Exception) {
            Log.e(TAG, "❌ Erreur envoi au backend depuis Android: ${e.message}")
        }
        
        // Essayer d'envoyer directement via FlutterEngine (pour l'UI)
        val engine: FlutterEngine? = FlutterEngineCache.getInstance().get("sikapay_engine")
        
        if (engine != null) {
            Log.d(TAG, "🚀 FlutterEngine actif - envoi immédiat")
            sendToFlutter(engine, sender, body)
        } else {
            Log.d(TAG, "⏳ FlutterEngine non disponible - sauvegarde pour traitement ultérieur")
            savePendingSms(context, sender, body)
            // Ne pas relancer l'app automatiquement (restrictions Android)
            // Le service foreground maintiendra l'app active
            // Le SMS a déjà été envoyé au backend ci-dessus, donc pas de problème
        }
    }

    private fun sendToFlutter(engine: FlutterEngine, sender: String, body: String) {
        try {
            val channel = MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
            val payload = mapOf(
                "sender" to sender, 
                "body" to body, 
                "received_at" to System.currentTimeMillis()
            )
            
            channel.invokeMethod("onSmsReceived", payload)
            Log.d(TAG, "✅ SMS envoyé à Flutter avec succès")
        } catch (e: Exception) {
            Log.e(TAG, "❌ Erreur lors de l'envoi à Flutter: ${e.message}")
        }
    }

    private fun savePendingSms(context: Context, sender: String, body: String) {
        val prefs: SharedPreferences = PreferenceManager.getDefaultSharedPreferences(context)
        val existing = prefs.getString(FALLBACK_PREF_KEY, "")
        val newEntry = "{\"sender\":\"${sender}\",\"body\":\"${body}\",\"ts\":${System.currentTimeMillis()}}"
        
        val toSave = if (existing.isNullOrEmpty()) newEntry else "$existing||$newEntry"
        prefs.edit().putString(FALLBACK_PREF_KEY, toSave).apply()
        
        Log.d(TAG, "💾 SMS sauvegardé: $toSave")
    }

}