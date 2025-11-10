package com.sikapay

import android.app.*
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat
import android.util.Log

/**
 * Service foreground pour maintenir l'application active et écouter les SMS
 * en arrière-plan. Ce service est critique pour la capture des SMS.
 * 
 * IMPORTANT : Enregistre dynamiquement le SmsReceiver pour qu'il fonctionne
 * même quand l'application est fermée (nécessaire pour Android 8.0+ et fabricants chinois).
 */
class SmsForegroundService : Service() {

    companion object {
        private const val TAG = "SmsForegroundService"
        private const val NOTIFICATION_ID = 1234
        private const val CHANNEL_ID = "sikapay_sms_service"
        
        fun startService(context: Context) {
            try {
                val intent = Intent(context, SmsForegroundService::class.java)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    context.startForegroundService(intent)
                    Log.d(TAG, "✅ Service foreground démarré (Android O+)")
                } else {
                    context.startService(intent)
                    Log.d(TAG, "✅ Service démarré (Android < O)")
                }
            } catch (e: Exception) {
                Log.e(TAG, "❌ Erreur démarrage service: ${e.message}", e)
            }
        }
    }

    private var smsReceiver: SmsReceiver? = null

    override fun onCreate() {
        super.onCreate()
        Log.d(TAG, "🚀 SmsForegroundService créé")
        createNotificationChannel()
        startForeground()
        registerSmsReceiver()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        Log.d(TAG, "📡 Service démarré avec START_STICKY")
        
        // S'assurer que le receiver est enregistré (au cas où le service est redémarré)
        if (smsReceiver == null) {
            registerSmsReceiver()
        }
        
        // START_STICKY : Le service sera redémarré s'il est tué par le système
        return START_STICKY
    }

    override fun onDestroy() {
        super.onDestroy()
        unregisterSmsReceiver()
        Log.w(TAG, "⚠️ Service détruit - devrait être redémarré automatiquement")
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Sikapay SMS Service",
                NotificationManager.IMPORTANCE_LOW // IMPORTANCE_LOW : notification silencieuse mais visible
            ).apply {
                description = "Service pour la réception des SMS Sikapay"
                setShowBadge(false) // Ne pas afficher de badge
                enableVibration(false) // Pas de vibration
                enableLights(false) // Pas de lumière
            }
            
            val notificationManager = getSystemService(NotificationManager::class.java)
            notificationManager.createNotificationChannel(channel)
            Log.d(TAG, "✅ Canal de notification créé")
        }
    }

    private fun startForeground() {
        val notificationIntent = Intent(this, MainActivity::class.java)
        notificationIntent.flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK
        val pendingIntent = PendingIntent.getActivity(
            this,
            0, 
            notificationIntent, 
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        // Utiliser l'icône de l'application ou une icône par défaut
        val iconRes = try {
            resources.getIdentifier("ic_launcher", "mipmap", packageName)
        } catch (e: Exception) {
            android.R.drawable.ic_dialog_info // Icône de fallback
        }
        
        val notification = NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("Sikapay")
            .setContentText("Surveillance des SMS en cours...")
            .setSmallIcon(if (iconRes != 0) iconRes else android.R.drawable.ic_dialog_info)
            .setContentIntent(pendingIntent)
            .setOngoing(true) // Notification persistante (ne peut pas être supprimée)
            .setPriority(NotificationCompat.PRIORITY_LOW) // Priorité basse pour ne pas déranger
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setForegroundServiceBehavior(NotificationCompat.FOREGROUND_SERVICE_IMMEDIATE) // Android 14+
            .build()

        // Android 12+ : Déclarer le type de foreground service
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            // Android 14+
            startForeground(NOTIFICATION_ID, notification, 
                android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC)
        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            // Android 12-13
            startForeground(NOTIFICATION_ID, notification, 
                android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC)
        } else {
            // Android < 12
            startForeground(NOTIFICATION_ID, notification)
        }
        
        Log.d(TAG, "✅ Notification foreground affichée")
    }

    /**
     * 🔥 CRITIQUE : Enregistrer dynamiquement le SmsReceiver
     * Cela garantit qu'il fonctionne même quand l'app est fermée
     * (nécessaire pour Android 8.0+ et fabricants chinois comme Tecno)
     */
    private fun registerSmsReceiver() {
        try {
            if (smsReceiver == null) {
                smsReceiver = SmsReceiver()
                val filter = IntentFilter("android.provider.Telephony.SMS_RECEIVED")
                filter.priority = 2147483647 // Priorité maximale
                
                // Enregistrer avec la permission BROADCAST_SMS
                // Android 8.0+ nécessite une signature différente
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    // Android 13+
                    registerReceiver(smsReceiver, filter, "android.permission.BROADCAST_SMS", null, Context.RECEIVER_EXPORTED)
                } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    // Android 8.0-12
                    registerReceiver(smsReceiver, filter, "android.permission.BROADCAST_SMS", null)
                } else {
                    // Android < 8.0
                    registerReceiver(smsReceiver, filter, "android.permission.BROADCAST_SMS", null)
                }
                Log.d(TAG, "✅ SmsReceiver enregistré dynamiquement avec priorité maximale")
            } else {
                Log.d(TAG, "⚠️ SmsReceiver déjà enregistré")
            }
        } catch (e: Exception) {
            Log.e(TAG, "❌ Erreur enregistrement SmsReceiver: ${e.message}", e)
        }
    }

    /**
     * Désenregistrer le SmsReceiver pour éviter les fuites mémoire
     */
    private fun unregisterSmsReceiver() {
        try {
            smsReceiver?.let {
                unregisterReceiver(it)
                smsReceiver = null
                Log.d(TAG, "✅ SmsReceiver désenregistré")
            }
        } catch (e: Exception) {
            Log.e(TAG, "❌ Erreur désenregistrement SmsReceiver: ${e.message}", e)
        }
    }
}