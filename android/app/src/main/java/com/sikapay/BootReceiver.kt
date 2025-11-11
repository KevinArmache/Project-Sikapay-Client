package com.sikapay

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

/**
 * Receiver pour démarrer le service SMS au démarrage du téléphone
 * Nécessaire pour maintenir la surveillance des SMS même après un redémarrage
 */
class BootReceiver : BroadcastReceiver() {
    companion object {
        private const val TAG = "BootReceiver"
    }

    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED,
            "android.intent.action.QUICKBOOT_POWERON",
            "com.htc.intent.action.QUICKBOOT_POWERON",
            Intent.ACTION_MY_PACKAGE_REPLACED -> {
                Log.d(TAG, "🚀 Événement détecté (${intent.action}) - Démarrage du service SMS")
                
                try {
                    // Démarrer le service foreground pour maintenir l'écoute des SMS
                    SmsForegroundService.startService(context)
                    Log.d(TAG, "✅ Service SMS démarré avec succès")
                } catch (e: Exception) {
                    Log.e(TAG, "❌ Erreur lors du démarrage du service: ${e.message}", e)
                    ErrorLogger.logError(context, "BootReceiver - Erreur lors du démarrage du service", e)
                }
            }
            Intent.ACTION_PACKAGE_REPLACED -> {
                // Vérifier que c'est bien notre package
                val packageName = intent.data?.schemeSpecificPart
                if (packageName == context.packageName) {
                    Log.d(TAG, "🚀 Package remplacé - Démarrage du service SMS")
                    try {
                        SmsForegroundService.startService(context)
                        Log.d(TAG, "✅ Service SMS démarré avec succès après remplacement")
                    } catch (e: Exception) {
                        Log.e(TAG, "❌ Erreur lors du démarrage du service: ${e.message}", e)
                    }
                }
            }
        }
    }
}

