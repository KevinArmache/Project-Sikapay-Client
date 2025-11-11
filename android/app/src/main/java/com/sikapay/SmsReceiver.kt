package com.sikapay

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.os.PowerManager
import android.telephony.SmsMessage
import android.util.Log
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.plugin.common.MethodChannel
import android.content.SharedPreferences
import androidx.preference.PreferenceManager
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

class SmsReceiver : BroadcastReceiver() {

    companion object {
        private const val TAG = "SmsReceiver"
        private const val CHANNEL = "sikapay/sms"
        private const val FALLBACK_PREF_KEY = "sikapay_pending_sms"
        private val executor: ExecutorService = Executors.newSingleThreadExecutor()
    }

    override fun onReceive(context: Context, intent: Intent) {
        // 🔥 CRITIQUE : Tout entourer dans un try-catch pour éviter les crashes
        try {
            Log.d(TAG, "📱 ========== SMS RECU ==========")
            Log.d(TAG, "📱 Action: ${intent.action}")
            Log.d(TAG, "📱 Context: ${context.javaClass.simpleName}")
            Log.d(TAG, "📱 Package: ${context.packageName}")

            // Vérifier si c'est un SMS reçu
            if (intent.action != "android.provider.Telephony.SMS_RECEIVED") {
                Log.d(TAG, "⚠️ Action non SMS_RECEIVED, ignoré")
                return
            }

            val bundle: Bundle? = intent.extras
            if (bundle == null) {
                Log.w(TAG, "Bundle null")
                return
            }

            // 🔥 CRITIQUE : Utiliser goAsync() pour traitement asynchrone
            // Cela garantit que le receiver fonctionne même quand l'app est fermée
            // et permet un traitement plus long sans être tué par le système
            val pendingResult = try {
                goAsync()
            } catch (e: Exception) {
                Log.e(TAG, "❌ Erreur goAsync(): ${e.message}", e)
                ErrorLogger.logError(context, "SmsReceiver - Erreur goAsync()", e)
                null
            }
            
            // Traiter le SMS dans un thread séparé pour éviter de bloquer le receiver
            executor.execute {
                var processingSuccessful = false
                try {
                    val pdus = bundle["pdus"] as? Array<*>
                    if (pdus == null || pdus.isEmpty()) {
                        Log.w(TAG, "Aucun PDU trouvé")
                        try {
                            pendingResult?.finish()
                        } catch (e: Exception) {
                            Log.e(TAG, "❌ Erreur finish() pendingResult: ${e.message}")
                            ErrorLogger.logError(context, "SmsReceiver - Erreur finish() pendingResult", e)
                        }
                        return@execute
                    }

                    // Traiter le SMS
                    val sb = StringBuilder()
                    var sender: String? = null
                    val format = bundle.getString("format")

                    for (pdu in pdus) {
                        try {
                            val sms: SmsMessage = if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.M) {
                                SmsMessage.createFromPdu(pdu as ByteArray, format)
                            } else {
                                @Suppress("DEPRECATION")
                                SmsMessage.createFromPdu(pdu as ByteArray)
                            }
                            if (sender == null) sender = sms.originatingAddress
                            sb.append(sms.messageBody)
                        } catch (e: Exception) {
                            Log.e(TAG, "❌ Erreur parsing PDU: ${e.message}", e)
                            ErrorLogger.logError(context, "SmsReceiver - Erreur parsing PDU", e)
                        }
                    }

                    val body = sb.toString()
                    val from = sender ?: "inconnu"

                    Log.d(TAG, "✅ SMS capturé de $from : $body")
                    Log.d(TAG, "📱 Longueur du message: ${body.length} caractères")

                    // Traiter TOUS les SMS - le filtrage sera fait côté backend
                    Log.d(TAG, "📨 SMS détecté, envoi au backend pour traitement...")
                    processSms(context, from, body)
                    processingSuccessful = true
                    Log.d(TAG, "📱 ========== TRAITEMENT SMS TERMINE ==========")
                    
                } catch (e: Exception) {
                    Log.e(TAG, "❌ Erreur lors du traitement SMS : ${e.message}", e)
                    e.printStackTrace()
                    ErrorLogger.logError(context, "SmsReceiver - Erreur lors du traitement SMS", e)
                    processingSuccessful = false
                } finally {
                    // Toujours terminer le traitement, même en cas d'erreur
                    try {
                        pendingResult?.finish()
                        Log.d(TAG, if (processingSuccessful) "✅ Traitement SMS terminé avec succès" else "⚠️ Traitement SMS terminé avec erreurs")
                    } catch (e: Exception) {
                        Log.e(TAG, "❌ Erreur lors de la finalisation: ${e.message}", e)
                        ErrorLogger.logError(context, "SmsReceiver - Erreur lors de la finalisation", e)
                    }
                }
            }
        } catch (e: Exception) {
            // 🔥 CRITIQUE : Capturer TOUTES les exceptions pour éviter les crashes
            Log.e(TAG, "❌ ERREUR CRITIQUE dans onReceive: ${e.message}", e)
            e.printStackTrace()
            ErrorLogger.logError(context, "SmsReceiver - ERREUR CRITIQUE dans onReceive", e)
        }
    }

    private fun processSms(context: Context, sender: String, body: String) {
        // 🔥 CRITIQUE : Tout entourer dans un try-catch pour éviter les crashes
        try {
            // 🔥 CRITIQUE : Envoyer directement au backend EN PREMIER
            // Cela garantit que le SMS est envoyé même si le service ne démarre pas
            // et même si l'app est fermée
            try {
                SmsBackendService.sendSmsToBackend(context, sender, body)
                Log.d(TAG, "📤 SMS envoyé au backend depuis Android natif")
            } catch (e: Exception) {
                Log.e(TAG, "❌ Erreur envoi au backend depuis Android: ${e.message}", e)
                e.printStackTrace()
                ErrorLogger.logError(context, "SmsReceiver - Erreur envoi au backend", e)
                // Si l'envoi échoue, le ContentObserver le capturera plus tard
            }
            
            // 🔥 CRITIQUE : Démarrer le service foreground
            // Cela garantit que le service est actif pour le ContentObserver
            // même si l'app n'a jamais été ouverte
            try {
                SmsForegroundService.startService(context)
                Log.d(TAG, "🚀 Service foreground démarré depuis SmsReceiver")
            } catch (e: Exception) {
                Log.e(TAG, "❌ Erreur démarrage service: ${e.message}", e)
                e.printStackTrace()
                ErrorLogger.logError(context, "SmsReceiver - Erreur démarrage service", e)
                // Continuer même si le service ne démarre pas - le SMS est déjà envoyé au backend
            }
            
            // 🔥 CRITIQUE : NE PAS essayer d'accéder à FlutterEngine quand l'app est fermée
            // Cela cause des crashes. On vérifie d'abord si le MainLooper existe
            // SIMPLIFIÉ : On ne tente plus d'accéder à FlutterEngine pour éviter les crashes
            // Le SMS est déjà envoyé au backend, donc pas besoin de Flutter
            Log.d(TAG, "⏳ SMS traité - Backend notifié, service démarré")
            
        } catch (e: Exception) {
            // 🔥 CRITIQUE : Capturer TOUTES les exceptions pour éviter les crashes
            Log.e(TAG, "❌ ERREUR CRITIQUE dans processSms: ${e.message}", e)
            e.printStackTrace()
            ErrorLogger.logError(context, "SmsReceiver - ERREUR CRITIQUE dans processSms", e)
        }
    }

    private fun sendToFlutter(context: Context, engine: FlutterEngine, sender: String, body: String) {
        // 🔥 CRITIQUE : Flutter MethodChannel DOIT être appelé depuis le thread principal
        // Mais on doit vérifier que le MainLooper existe avant
        try {
            val mainLooper = try {
                android.os.Looper.getMainLooper()
            } catch (e: Exception) {
                Log.w(TAG, "⚠️ MainLooper non disponible - app probablement fermée")
                return
            }
            
            if (mainLooper == null) {
                Log.w(TAG, "⚠️ MainLooper est null - app probablement fermée")
                return
            }
            
            val mainHandler = android.os.Handler(mainLooper)
            mainHandler.post {
                try {
                    // Vérifier que l'engine est toujours valide
                    if (engine.dartExecutor.binaryMessenger == null) {
                        Log.w(TAG, "⚠️ FlutterEngine binaryMessenger est null")
                        return@post
                    }
                    
                    val channel = MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
                    val payload = mapOf(
                        "sender" to sender, 
                        "body" to body, 
                        "received_at" to System.currentTimeMillis()
                    )
                    
                    channel.invokeMethod("onSmsReceived", payload)
                    Log.d(TAG, "✅ SMS envoyé à Flutter avec succès")
                } catch (e: Exception) {
                    Log.e(TAG, "❌ Erreur lors de l'envoi à Flutter: ${e.message}", e)
                    ErrorLogger.logError(context, "SmsReceiver - Erreur lors de l'envoi à Flutter", e)
                    // Ne pas sauvegarder - le SMS est déjà envoyé au backend
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "❌ Erreur création Handler pour Flutter: ${e.message}", e)
            ErrorLogger.logError(context, "SmsReceiver - Erreur création Handler pour Flutter", e)
            // Ne pas crash - le SMS est déjà envoyé au backend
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