package com.sikapay

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.util.Log
import androidx.core.app.NotificationCompat

/**
 * Gestionnaire de notification simple pour afficher une notification
 * "Surveillance des SMS en cours..." quand l'application est ouverte
 */
class SmsNotificationManager private constructor(private val context: Context) {
    
    companion object {
        private const val TAG = "SmsNotificationManager"
        private const val NOTIFICATION_ID = 1234
        private const val CHANNEL_ID = "sikapay_sms_notification"
        private const val CHANNEL_NAME = "Sikapay SMS Service"
        
        @Volatile
        private var instance: SmsNotificationManager? = null
        
        fun getInstance(context: Context): SmsNotificationManager {
            return instance ?: synchronized(this) {
                instance ?: SmsNotificationManager(context.applicationContext).also { instance = it }
            }
        }
    }
    
    private var isNotificationShowing = false
    
    init {
        createNotificationChannel()
    }
    
    /**
     * Crée le canal de notification (Android O+)
     */
    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            try {
                val channel = NotificationChannel(
                    CHANNEL_ID,
                    CHANNEL_NAME,
                    NotificationManager.IMPORTANCE_LOW // Importance faible pour ne pas déranger
                ).apply {
                    description = "Notification pour la surveillance des SMS Sikapay"
                    setShowBadge(false)
                    enableVibration(false)
                    enableLights(false)
                    setSound(null, null)
                    lockscreenVisibility = Notification.VISIBILITY_SECRET
                }
                
                val notificationManager = context.getSystemService(NotificationManager::class.java)
                notificationManager.createNotificationChannel(channel)
                Log.d(TAG, "✅ Canal de notification créé")
            } catch (e: Exception) {
                Log.e(TAG, "❌ Erreur création canal de notification: ${e.message}", e)
                ErrorLogger.logError(context, "SmsNotificationManager - Erreur création canal de notification", e)
            }
        }
    }
    
    /**
     * Affiche la notification "Surveillance des SMS en cours..."
     */
    fun showNotification() {
        try {
            if (isNotificationShowing) {
                Log.d(TAG, "⚠️ Notification déjà affichée")
                return
            }
            
            val notificationIntent = Intent(context, MainActivity::class.java)
            notificationIntent.flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK
            
            val pendingIntentFlags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            } else {
                PendingIntent.FLAG_UPDATE_CURRENT
            }
            
            val pendingIntent = PendingIntent.getActivity(
                context,
                0,
                notificationIntent,
                pendingIntentFlags
            )
            
            val iconRes = try {
                context.resources.getIdentifier("ic_launcher", "mipmap", context.packageName)
            } catch (e: Exception) {
                ErrorLogger.logError(context, "SmsNotificationManager - Erreur récupération icône", e)
                android.R.drawable.ic_dialog_info
            }
            
            val notification = NotificationCompat.Builder(context, CHANNEL_ID)
                .setContentTitle("Sikapay")
                .setContentText("Surveillance des SMS en cours...")
                .setSmallIcon(if (iconRes != 0) iconRes else android.R.drawable.ic_dialog_info)
                .setContentIntent(pendingIntent)
                .setOngoing(false) // Notification non persistante (peut être supprimée)
                .setAutoCancel(false)
                .setPriority(NotificationCompat.PRIORITY_LOW)
                .setCategory(NotificationCompat.CATEGORY_SERVICE)
                .setVisibility(NotificationCompat.VISIBILITY_SECRET)
                .build()
            
            val notificationManager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            notificationManager.notify(NOTIFICATION_ID, notification)
            
            isNotificationShowing = true
            Log.d(TAG, "✅ Notification affichée")
            
        } catch (e: Exception) {
            Log.e(TAG, "❌ Erreur affichage notification: ${e.message}", e)
            ErrorLogger.logError(context, "SmsNotificationManager - Erreur affichage notification", e)
        }
    }
    
    /**
     * Cache la notification
     */
    fun hideNotification() {
        try {
            if (!isNotificationShowing) {
                return
            }
            
            val notificationManager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            notificationManager.cancel(NOTIFICATION_ID)
            
            isNotificationShowing = false
            Log.d(TAG, "✅ Notification cachée")
            
        } catch (e: Exception) {
            Log.e(TAG, "❌ Erreur masquage notification: ${e.message}", e)
            ErrorLogger.logError(context, "SmsNotificationManager - Erreur masquage notification", e)
        }
    }
}

