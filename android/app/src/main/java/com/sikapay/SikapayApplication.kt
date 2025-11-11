package com.sikapay

import android.app.Application
import android.util.Log

/**
 * Application personnalisée pour Sikapay
 * Garantit que le service SMS est démarré dès le lancement de l'application
 */
class SikapayApplication : Application() {
    companion object {
        private const val TAG = "SikapayApplication"
    }

    override fun onCreate() {
        super.onCreate()
        Log.d(TAG, "🚀 Application Sikapay démarrée")
        
        // Démarrer le service foreground pour maintenir l'écoute des SMS
        try {
            SmsForegroundService.startService(this)
            Log.d(TAG, "✅ Service SMS démarré depuis Application.onCreate()")
        } catch (e: Exception) {
            Log.e(TAG, "❌ Erreur démarrage service depuis Application: ${e.message}", e)
            ErrorLogger.logError(this, "SikapayApplication - Erreur démarrage service", e)
        }
    }

    override fun onTerminate() {
        super.onTerminate()
        Log.d(TAG, "🛑 Application Sikapay terminée")
    }
}

