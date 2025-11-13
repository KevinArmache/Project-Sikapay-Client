package com.sikapay

import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import android.os.Bundle
import android.util.Log
import androidx.preference.PreferenceManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.plugin.common.MethodChannel
import org.json.JSONException

/**
 * Activité principale avec gestion SMS simplifiée
 * - Récupère uniquement les SMS reçus APRÈS l'installation de l'application
 * - Ignore définitivement tous les anciens SMS présents avant l'installation
 * - Enregistre automatiquement la date d'installation lors du premier lancement
 * - Détecte les nouveaux SMS quand l'app est ouverte
 * - Envoie les SMS au backend un par un sans doublons
 */
class MainActivity : FlutterActivity() {
    companion object {
        private const val TAG = "MainActivity"
        private const val ENGINE_ID = "sikapay_engine"
        private const val CHANNEL = "sikapay/sms"
        private const val CONFIG_CHANNEL = "sikapay/config"
        private const val STATS_CHANNEL = "sikapay/stats"
    }
    
    private var smsReceiver: SimpleSmsReceiver? = null
    private var smsManager: SmsManager? = null
    private var notificationManager: SmsNotificationManager? = null
    private var statsChannel: MethodChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        try {
            super.onCreate(savedInstanceState)
            Log.d(TAG, "✅ MainActivity.onCreate() appelé")
            
            // Envoyer les erreurs en attente au backend
            ErrorLogger.sendPendingErrors(this)
            
            // Initialiser les gestionnaires
            smsManager = SmsManager.getInstance(this)
            notificationManager = SmsNotificationManager.getInstance(this)
            
            // Initialiser la date d'installation si ce n'est pas déjà fait
            // Cette date sera utilisée pour filtrer les SMS (seulement ceux reçus après l'installation)
            smsManager?.getOrInitializeInstallDate()
            
            // Afficher la notification
            notificationManager?.showNotification()
            
            // S'assurer que le callback du compteur est configuré dès onCreate
            // (il sera réassigné dans configureFlutterEngine mais on veut être sûr qu'il est prêt)
            smsManager?.onSmsCounterUpdate = { sentCount, totalCount ->
                // Le callback sera configuré dans configureFlutterEngine avec le channel
                Log.d(TAG, "📊 Callback compteur appelé dans onCreate: $sentCount/$totalCount")
            }
            
        } catch (e: Throwable) {
            val exception = if (e is Exception) e else Exception("Throwable non-Exception: ${e.javaClass.name}", e)
            Log.e(TAG, "❌ ERREUR CRITIQUE dans MainActivity.onCreate(): ${e.message}", e)
            e.printStackTrace()
            ErrorLogger.logError(this, "MainActivity - ERREUR CRITIQUE dans onCreate()", exception)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        try {
            super.configureFlutterEngine(flutterEngine)
            
            // Envoyer les erreurs en attente au backend
            ErrorLogger.sendPendingErrors(this)
            
            // Enregistrer l'engine dans le cache
            FlutterEngineCache.getInstance().put(ENGINE_ID, flutterEngine)
            Log.d(TAG, "✅ FlutterEngine configuré et mis en cache")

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
                                Log.d(TAG, "✅ API URL sauvegardée dans SharedPreferences: $apiUrl")
                            }
                            if (token != null) {
                                editor.putString("sikapay_auth_token", token)
                                Log.d(TAG, "✅ Token sauvegardé dans SharedPreferences")
                            }
                            if (userId != null) {
                                editor.putString("sikapay_user_id", userId)
                                Log.d(TAG, "✅ User ID sauvegardé dans SharedPreferences: $userId")
                            }
                            
                            // Utiliser commit() au lieu de apply() pour garantir que les données sont écrites immédiatement
                            val committed = editor.commit()
                            if (committed) {
                                Log.d(TAG, "✅ Credentials synchronisés vers SharedPreferences (commit réussi)")
                                
                                // Maintenant que les credentials sont sauvegardés, on peut envoyer les erreurs et les SMS
                                if (apiUrl != null) {
                                    // Envoyer les erreurs en attente au backend maintenant que l'API URL est disponible
                                    ErrorLogger.sendPendingErrors(this@MainActivity)
                                    
                                    // Récupérer uniquement les nouveaux SMS (depuis l'installation) maintenant que l'API URL est configurée
                                    // Démarrer la récupération immédiatement
                                    Log.d(TAG, "🚀 Démarrage récupération SMS après sauvegarde credentials")
                                    smsManager?.fetchAllSmsAndSendNew()
                                }
                            } else {
                                Log.e(TAG, "❌ Échec du commit des credentials dans SharedPreferences")
                            }
                            
                            result.success(committed)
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
            
            // Configurer le MethodChannel pour les statistiques SMS
            statsChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, STATS_CHANNEL)
            statsChannel?.setMethodCallHandler { call, result ->
                when (call.method) {
                    "getSmsStats" -> {
                        try {
                            val (sentCount, totalCount) = smsManager?.getSmsStats() ?: Pair(0, 0)
                            result.success(mapOf(
                                "sentCount" to sentCount,
                                "totalCount" to totalCount
                            ))
                        } catch (e: Exception) {
                            Log.e(TAG, "❌ Erreur récupération stats: ${e.message}", e)
                            ErrorLogger.logError(this, "MainActivity - Erreur récupération stats", e)
                            result.error("STATS_ERROR", e.message, null)
                        }
                    }
                    else -> {
                        result.notImplemented()
                    }
                }
            }
            
            // Configurer le callback pour les mises à jour du compteur SMS (après création du channel)
            smsManager?.onSmsCounterUpdate = { sentCount, totalCount ->
                // Envoyer les stats à Flutter sur le thread principal
                android.os.Handler(android.os.Looper.getMainLooper()).post {
                    try {
                        statsChannel?.invokeMethod("onSmsCounterUpdate", mapOf(
                            "sentCount" to sentCount,
                            "totalCount" to totalCount
                        ))
                        Log.d(TAG, "📊 Stats envoyées à Flutter: $sentCount/$totalCount")
                    } catch (e: Exception) {
                        Log.e(TAG, "❌ Erreur envoi stats à Flutter: ${e.message}", e)
                    }
                }
            }
            
            // Envoyer les stats initiales à Flutter
            try {
                val (sentCount, totalCount) = smsManager?.getSmsStats() ?: Pair(0, 0)
                statsChannel?.invokeMethod("onSmsCounterUpdate", mapOf(
                    "sentCount" to sentCount,
                    "totalCount" to totalCount
                ))
                Log.d(TAG, "📊 Stats initiales envoyées à Flutter: $sentCount/$totalCount")
            } catch (e: Exception) {
                Log.e(TAG, "❌ Erreur envoi stats initiales: ${e.message}", e)
            }
            
        } catch (e: Throwable) {
            val exception = if (e is Exception) e else Exception("Throwable non-Exception: ${e.javaClass.name}", e)
            Log.e(TAG, "❌ ERREUR CRITIQUE dans configureFlutterEngine(): ${e.message}", e)
            e.printStackTrace()
            ErrorLogger.logError(this, "MainActivity - ERREUR CRITIQUE dans configureFlutterEngine()", exception)
        }
    }

    override fun onResume() {
        try {
            super.onResume()
            Log.d(TAG, "✅ MainActivity.onResume() appelé")
            
            // Envoyer les erreurs en attente au backend
            ErrorLogger.sendPendingErrors(this)
            
            // Afficher la notification
            notificationManager?.showNotification()
            
            // Enregistrer le receiver pour détecter les nouveaux SMS
            registerSmsReceiver()
            
            // Récupérer tous les SMS et envoyer les nouveaux au backend
            // Vérifier d'abord que l'API URL est configurée avant d'essayer d'envoyer des SMS
            android.os.Handler(android.os.Looper.getMainLooper()).postDelayed({
                try {
                    val prefs = PreferenceManager.getDefaultSharedPreferences(this)
                    val apiUrl = prefs.getString("sikapay_api_url", null)
                    
                    if (apiUrl != null && apiUrl.isNotEmpty()) {
                        smsManager?.fetchAllSmsAndSendNew()
                        Log.d(TAG, "✅ Récupération des nouveaux SMS démarrée (API URL configurée)")
                    } else {
                        Log.w(TAG, "⚠️ API URL non configurée - Attente de la synchronisation depuis Flutter...")
                        // Réessayer après 2 secondes si l'API URL n'est pas encore configurée
                        android.os.Handler(android.os.Looper.getMainLooper()).postDelayed({
                            val retryApiUrl = prefs.getString("sikapay_api_url", null)
                            if (retryApiUrl != null && retryApiUrl.isNotEmpty()) {
                                smsManager?.fetchAllSmsAndSendNew()
                                Log.d(TAG, "✅ Récupération des nouveaux SMS démarrée (après attente)")
                            } else {
                                Log.w(TAG, "⚠️ API URL toujours non configurée après attente")
                            }
                        }, 2000)
                    }
                } catch (e: Exception) {
                    Log.e(TAG, "❌ Erreur récupération SMS: ${e.message}", e)
                    ErrorLogger.logError(this, "MainActivity - Erreur récupération SMS", e)
                }
            }, 2000) // Délai augmenté à 2 secondes pour laisser le temps à Flutter de synchroniser
            
        } catch (e: Throwable) {
            val exception = if (e is Exception) e else Exception("Throwable non-Exception: ${e.javaClass.name}", e)
            Log.e(TAG, "❌ ERREUR CRITIQUE dans MainActivity.onResume(): ${e.message}", e)
            e.printStackTrace()
            ErrorLogger.logError(this, "MainActivity - ERREUR CRITIQUE dans onResume()", exception)
        }
    }
    
    override fun onPause() {
        try {
            super.onPause()
            Log.d(TAG, "✅ MainActivity.onPause() appelé")
            
            // Désenregistrer le receiver quand l'app passe en arrière-plan
            unregisterSmsReceiver()
            
            // Cacher la notification
            notificationManager?.hideNotification()
            
        } catch (e: Throwable) {
            val exception = if (e is Exception) e else Exception("Throwable non-Exception: ${e.javaClass.name}", e)
            Log.e(TAG, "❌ ERREUR CRITIQUE dans MainActivity.onPause(): ${e.message}", e)
            e.printStackTrace()
            ErrorLogger.logError(this, "MainActivity - ERREUR CRITIQUE dans onPause()", exception)
        }
    }

    override fun onDestroy() {
        try {
            super.onDestroy()
            
            // Désenregistrer le receiver
            unregisterSmsReceiver()
            
            // Cacher la notification
            notificationManager?.hideNotification()
            
            // Retirer l'engine du cache
            FlutterEngineCache.getInstance().remove(ENGINE_ID)
            Log.d(TAG, "🧹 FlutterEngine retiré du cache")
            
        } catch (e: Throwable) {
            val exception = if (e is Exception) e else Exception("Throwable non-Exception: ${e.javaClass.name}", e)
            Log.e(TAG, "❌ ERREUR CRITIQUE dans MainActivity.onDestroy(): ${e.message}", e)
            e.printStackTrace()
            ErrorLogger.logError(this, "MainActivity - ERREUR CRITIQUE dans onDestroy()", exception)
        }
    }
    
    /**
     * Enregistre le BroadcastReceiver pour détecter les nouveaux SMS
     */
    private fun registerSmsReceiver() {
        try {
            if (smsReceiver == null) {
                smsReceiver = SimpleSmsReceiver()
                val filter = IntentFilter("android.provider.Telephony.SMS_RECEIVED")
                filter.priority = 2147483647 // Priorité maximale
                
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    // Android 13+
                    registerReceiver(smsReceiver, filter, android.Manifest.permission.RECEIVE_SMS, null, Context.RECEIVER_EXPORTED)
                } else {
                    // Android < 13
                    registerReceiver(smsReceiver, filter, android.Manifest.permission.RECEIVE_SMS, null)
                }
                Log.d(TAG, "✅ SimpleSmsReceiver enregistré")
            } else {
                Log.d(TAG, "⚠️ SimpleSmsReceiver déjà enregistré")
            }
        } catch (e: Exception) {
            Log.e(TAG, "❌ Erreur enregistrement SimpleSmsReceiver: ${e.message}", e)
            ErrorLogger.logError(this, "MainActivity - Erreur enregistrement SimpleSmsReceiver", e)
        }
    }
    
    /**
     * Désenregistre le BroadcastReceiver
     */
    private fun unregisterSmsReceiver() {
        try {
            smsReceiver?.let {
                unregisterReceiver(it)
                smsReceiver = null
                Log.d(TAG, "✅ SimpleSmsReceiver désenregistré")
            }
        } catch (e: Exception) {
            Log.e(TAG, "❌ Erreur désenregistrement SimpleSmsReceiver: ${e.message}", e)
            ErrorLogger.logError(this, "MainActivity - Erreur désenregistrement SimpleSmsReceiver", e)
        }
    }
}
