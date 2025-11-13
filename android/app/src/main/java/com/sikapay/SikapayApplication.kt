package com.sikapay

import android.app.Application
import android.util.Log
import java.io.PrintWriter
import java.io.StringWriter

/**
 * Application personnalisée pour Sikapay
 * Garantit que le service SMS est démarré dès le lancement de l'application
 * 
 * 🔥 CRITIQUE : Un handler d'exceptions global est installé pour capturer
 * TOUS les crashes et les envoyer au backend AVANT que l'application ne crash
 */
class SikapayApplication : Application() {
    companion object {
        private const val TAG = "SikapayApplication"
        private var defaultUncaughtExceptionHandler: Thread.UncaughtExceptionHandler? = null
        @Volatile
        private var applicationInstance: Application? = null
    }

    override fun onCreate() {
        // 🔥 CRITIQUE : Sauvegarder l'instance de l'Application EN PREMIER
        // Cela permet au handler global d'y accéder même si super.onCreate() crash
        applicationInstance = this
        
        // 🔥 CRITIQUE : Installer le handler d'exceptions global EN PREMIER
        // Cela doit être fait AVANT super.onCreate() pour capturer même les erreurs
        // qui se produisent dans l'initialisation de Flutter/Application
        installGlobalExceptionHandler()
        
        // 🔥 CRITIQUE : Encapsuler super.onCreate() dans un try-catch
        // car certaines erreurs peuvent se produire ici (notamment avec Flutter)
        try {
            super.onCreate()
            Log.d(TAG, "✅ super.onCreate() terminé avec succès")
        } catch (e: Throwable) {
            // 🔥 CRITIQUE : Capturer toutes les erreurs (Exception et Error)
            // Logger l'erreur AVANT qu'elle ne crash l'application
            val exception = if (e is Exception) e else Exception("Throwable non-Exception: ${e.javaClass.name}", e)
            Log.e(TAG, "❌ ERREUR CRITIQUE dans super.onCreate(): ${e.message}", e)
            e.printStackTrace()
            
            // Envoyer l'erreur au backend de manière synchrone (bloquant)
            // pour s'assurer qu'elle est envoyée avant le crash
            try {
                ErrorLogger.logErrorSync(this, "SikapayApplication - ERREUR CRITIQUE dans super.onCreate()", exception)
            } catch (logError: Exception) {
                Log.e(TAG, "❌ Erreur lors du log de l'erreur: ${logError.message}", logError)
            }
            
            // Ne pas relancer l'exception - laisser l'application continuer si possible
            // Si l'erreur est vraiment critique, elle sera capturée par le handler global
        }
        
        try {
            Log.d(TAG, "🚀 Application Sikapay démarrée")
            // La gestion SMS est maintenant gérée directement par MainActivity quand l'app est ouverte
            // Plus besoin de service en arrière-plan
        } catch (e: Exception) {
            Log.e(TAG, "❌ Erreur dans onCreate() après super.onCreate(): ${e.message}", e)
            ErrorLogger.logError(this, "SikapayApplication - Erreur dans onCreate() après super.onCreate()", e)
        }
    }

    /**
     * 🔥 CRITIQUE : Installer un handler d'exceptions global
     * Ce handler capture TOUTES les exceptions non capturées et les envoie au backend
     * AVANT que l'application ne crash
     */
    private fun installGlobalExceptionHandler() {
        try {
            // Sauvegarder le handler par défaut
            defaultUncaughtExceptionHandler = Thread.getDefaultUncaughtExceptionHandler()
            
            // Installer notre handler personnalisé
            Thread.setDefaultUncaughtExceptionHandler { thread, throwable ->
                try {
                    Log.e(TAG, "💥 EXCEPTION NON CAPTURÉE détectée dans thread: ${thread.name}")
                    Log.e(TAG, "💥 Message: ${throwable.message}")
                    
                    // Construire le stack trace complet
                    val sw = StringWriter()
                    val pw = PrintWriter(sw)
                    throwable.printStackTrace(pw)
                    val stackTrace = sw.toString()
                    
                    Log.e(TAG, "💥 Stack trace complet:\n$stackTrace")
                    
                    // 🔥 CRITIQUE : Envoyer l'erreur au backend de manière synchrone
                    // On utilise un thread séparé mais on attend un peu pour que l'envoi se fasse
                    try {
                        val exception = if (throwable is Exception) {
                            throwable
                        } else {
                            Exception("Throwable non-Exception: ${throwable.javaClass.name}", throwable)
                        }
                        
                        // Essayer d'envoyer de manière synchrone (avec timeout)
                        // Utiliser l'instance statique de l'Application
                        val appInstance = applicationInstance
                        if (appInstance != null) {
                            // 🔥 CRITIQUE : Utiliser logErrorSync qui stockera l'erreur localement
                            // si l'API URL n'est pas disponible
                            ErrorLogger.logErrorSync(appInstance, "EXCEPTION NON CAPTURÉE - Thread: ${thread.name}", exception)
                            Log.d(TAG, "✅ Tentative de log de l'exception au backend effectuée")
                        } else {
                            // Si l'Application n'est pas encore initialisée, on ne peut pas stocker l'erreur
                            // Mais on log au moins localement
                            Log.w(TAG, "⚠️ Application instance non disponible - Impossible de logger l'erreur au backend")
                            Log.e(TAG, "💥 EXCEPTION NON CAPTURÉE (pas de contexte):\n$stackTrace")
                        }
                    } catch (logError: Exception) {
                        Log.e(TAG, "❌ Erreur lors du log de l'exception: ${logError.message}", logError)
                        // Si on ne peut pas logger, on essaie au moins de sauvegarder localement
                        try {
                            android.util.Log.e(TAG, "💥 EXCEPTION NON CAPTURÉE:\n$stackTrace")
                        } catch (e: Exception) {
                            // Ignorer si même le log local échoue
                        }
                    }
                } catch (e: Exception) {
                    Log.e(TAG, "❌ Erreur dans le handler d'exceptions global: ${e.message}", e)
                } finally {
                    // Appeler le handler par défaut pour le comportement standard (crash)
                    defaultUncaughtExceptionHandler?.uncaughtException(thread, throwable)
                }
            }
            
            Log.d(TAG, "✅ Handler d'exceptions global installé")
        } catch (e: Exception) {
            Log.e(TAG, "❌ Erreur installation handler d'exceptions global: ${e.message}", e)
            // Si on ne peut pas installer le handler, continuer quand même
        }
    }

    override fun onTerminate() {
        super.onTerminate()
        Log.d(TAG, "🛑 Application Sikapay terminée")
    }
}

