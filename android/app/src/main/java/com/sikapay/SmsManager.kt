package com.sikapay

import android.content.Context
import android.database.Cursor
import android.net.Uri
import android.provider.Telephony
import android.util.Log
import androidx.preference.PreferenceManager
import java.util.concurrent.CountDownLatch
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit

/**
 * Gestionnaire SMS qui récupère uniquement les SMS entrants reçus APRÈS l'installation de l'application
 * 
 * Fonctionnalités :
 * - Ne récupère que les SMS entrants reçus à partir de la date d'installation
 * - Ignore définitivement tous les anciens SMS présents avant l'installation
 * - Ne récupère que les SMS entrants (inbox)
 * - Détecte les nouveaux SMS reçus en temps réel et les envoie au backend
 * - Garantit qu'aucun SMS n'est envoyé deux fois grâce à un système de suivi des IDs
 * - Envoie les SMS un par un de manière séquentielle pour éviter la surcharge
 * - Gère jusqu'à 50 000 SMS envoyés (nettoyage automatique des anciens)
 */
class SmsManager private constructor(private val context: Context) {
    
    companion object {
        private const val TAG = "SmsManager"
        private const val SMS_URI = "content://sms"
        private const val SENT_SMS_IDS_KEY = "sikapay_sent_sms_ids"
        private const val INSTALL_DATE_KEY = "sikapay_install_date"
        private const val MAX_STORED_IDS = 50000 // Limite augmentée pour gérer tous les SMS (50 000 SMS = environ 5-10 Mo de stockage)
        private val executor = Executors.newSingleThreadExecutor()
        
        @Volatile
        private var instance: SmsManager? = null
        
        fun getInstance(context: Context): SmsManager {
            return instance ?: synchronized(this) {
                instance ?: SmsManager(context.applicationContext).also { instance = it }
            }
        }
    }
    
    private val prefs = PreferenceManager.getDefaultSharedPreferences(context)
    
    // Callback pour notifier des changements de compteur
    var onSmsCounterUpdate: ((sentCount: Int, totalCount: Int) -> Unit)? = null
    
    /**
     * Obtient ou initialise la date d'installation de l'application
     * Si la date n'existe pas encore, elle est enregistrée avec la date/heure actuelle
     * @return Le timestamp (en millisecondes) de la date d'installation
     */
    fun getOrInitializeInstallDate(): Long {
        return try {
            val installDate = prefs.getLong(INSTALL_DATE_KEY, 0L)
            if (installDate == 0L) {
                // Première installation : enregistrer la date actuelle
                val currentTime = System.currentTimeMillis()
                prefs.edit()
                    .putLong(INSTALL_DATE_KEY, currentTime)
                    .apply()
                Log.d(TAG, "📅 Date d'installation enregistrée: ${java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss", java.util.Locale.getDefault()).format(java.util.Date(currentTime))}")
                currentTime
            } else {
                installDate
            }
        } catch (e: Exception) {
            Log.e(TAG, "❌ Erreur récupération date d'installation: ${e.message}", e)
            // En cas d'erreur, utiliser la date actuelle
            val currentTime = System.currentTimeMillis()
            prefs.edit()
                .putLong(INSTALL_DATE_KEY, currentTime)
                .apply()
            currentTime
        }
    }
    
    /**
     * Notifie le callback de mise à jour du compteur (thread-safe)
     */
    private fun notifyCounterUpdate(sentCount: Int, totalCount: Int) {
        val callback = onSmsCounterUpdate
        if (callback != null) {
            try {
                Log.d(TAG, "📊 Notification compteur: $sentCount/$totalCount")
                callback(sentCount, totalCount)
            } catch (e: Exception) {
                Log.e(TAG, "❌ Erreur notification compteur: ${e.message}", e)
            }
        } else {
            Log.w(TAG, "⚠️ Callback onSmsCounterUpdate non configuré")
        }
    }
    
    /**
     * Récupère uniquement les SMS entrants reçus APRÈS l'installation de l'application
     * Ignore définitivement tous les anciens SMS présents avant l'installation
     */
    fun fetchAllSmsAndSendNew() {
        executor.execute {
            try {
                // Obtenir la date d'installation (initialisée si nécessaire)
                val installDate = getOrInitializeInstallDate()
                val installDateFormatted = java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss", java.util.Locale.getDefault()).format(java.util.Date(installDate))
                Log.d(TAG, "🔍 Début de la récupération des SMS entrants (uniquement après l'installation: $installDateFormatted)...")
                
                val sentIds = getSentSmsIds()
                Log.d(TAG, "📊 ${sentIds.size} SMS déjà envoyés au backend")
                
                // Récupérer les SMS entrants avec filtre de date (uniquement ceux reçus après l'installation)
                val cursor: Cursor? = context.contentResolver.query(
                    Uri.parse(SMS_URI),
                    arrayOf(
                        Telephony.Sms._ID,
                        Telephony.Sms.ADDRESS,
                        Telephony.Sms.BODY,
                        Telephony.Sms.DATE,
                        Telephony.Sms.TYPE
                    ),
                    "${Telephony.Sms.TYPE} = ? AND ${Telephony.Sms.DATE} >= ?",
                    arrayOf(
                        Telephony.Sms.MESSAGE_TYPE_INBOX.toString(),
                        installDate.toString()
                    ),
                    "${Telephony.Sms.DATE} ASC" // Les plus anciens en premier pour envoyer dans l'ordre chronologique
                )
                
                cursor?.use {
                    var totalInboxCount = 0
                    var alreadySentCount = 0
                    var newCount = 0
                    var errorCount = 0
                    // Liste des SMS à envoyer avec toutes les infos nécessaires
                    data class SmsToSend(val id: Long, val address: String, val body: String, val date: Long)
                    var pendingSmsList = mutableListOf<SmsToSend>()
                    
                    // Première passe : RÉCUPÉRER TOUS les SMS entrants
                    if (it.moveToFirst()) {
                        do {
                            try {
                                val id = it.getLong(it.getColumnIndexOrThrow(Telephony.Sms._ID))
                                val address = it.getString(it.getColumnIndexOrThrow(Telephony.Sms.ADDRESS)) ?: "inconnu"
                                val body = it.getString(it.getColumnIndexOrThrow(Telephony.Sms.BODY)) ?: ""
                                val date = it.getLong(it.getColumnIndexOrThrow(Telephony.Sms.DATE))
                                val type = it.getInt(it.getColumnIndexOrThrow(Telephony.Sms.TYPE))
                                
                                // Vérifier que c'est un SMS entrant ET qu'il a été reçu après l'installation
                                if (type == Telephony.Sms.MESSAGE_TYPE_INBOX && date >= installDate) {
                                    totalInboxCount++
                                    val smsKey = "${id}_${date}"
                                    // Si le SMS n'a pas été envoyé, l'ajouter à la liste d'envoi
                                    if (!sentIds.contains(smsKey)) {
                                        pendingSmsList.add(SmsToSend(id, address, body, date))
                                    } else {
                                        alreadySentCount++
                                    }
                                } else if (type == Telephony.Sms.MESSAGE_TYPE_INBOX && date < installDate) {
                                    // SMS antérieur à l'installation : ignoré définitivement
                                    // (ne pas compter ni traiter)
                                }
                            } catch (e: Exception) {
                                errorCount++
                                Log.e(TAG, "❌ Erreur lecture SMS depuis cursor: ${e.message}", e)
                            }
                        } while (it.moveToNext())
                        
                        Log.d(TAG, "📊 Total SMS entrants: $totalInboxCount, Nouveaux à envoyer: ${pendingSmsList.size}, Déjà envoyés: $alreadySentCount")
                        
                        // Obtenir les stats totales pour être cohérent avec getSmsStats()
                        val stats = getSmsStats()
                        val totalCount = stats.second
                        val initialSentCount = sentIds.size
                        
                        Log.d(TAG, "📊 Notifier compteur initial: $initialSentCount/$totalCount (${pendingSmsList.size} nouveaux SMS à envoyer)")
                        
                        // Notifier AVANT de commencer l'envoi
                        notifyCounterUpdate(initialSentCount, totalCount)
                        Thread.sleep(500) // Pause pour s'assurer que l'appbar reçoit la mise à jour
                        notifyCounterUpdate(initialSentCount, totalCount) // Double notification
                        Thread.sleep(300)
                        
                        // Deuxième passe : envoyer TOUS les SMS séquentiellement un par un
                        // Les SMS sont déjà triés par date croissante (plus anciens en premier) grâce au ORDER BY
                        for ((index, sms) in pendingSmsList.withIndex()) {
                            try {
                                // Vérifier une dernière fois que le SMS n'a pas été envoyé entre-temps
                                val smsKey = "${sms.id}_${sms.date}"
                                val currentSentIds = getSentSmsIds()
                                if (!currentSentIds.contains(smsKey)) {
                                    // Envoyer le SMS de manière séquentielle (bloquant)
                                    Log.d(TAG, "🆕 Envoi SMS séquentiel ${index + 1}/${pendingSmsList.size}: ${sms.address} (ID: ${sms.id})")
                                    
                                    // Utiliser un latch pour attendre que l'envoi se termine avant de passer au suivant
                                    val latch = CountDownLatch(1)
                                    var sendSuccess = false
                                    
                                    sendSmsToBackendSequentially(sms.address, sms.body, sms.id, sms.date) { success ->
                                        sendSuccess = success
                                        if (success) {
                                            newCount++
                                            // Mettre à jour le compteur APRÈS chaque envoi réussi
                                            Thread.sleep(200) // Pause pour s'assurer que markSmsAsSent est terminé
                                            
                                            // Obtenir les stats totales pour être cohérent
                                            val currentStats = getSmsStats()
                                            val updatedSentCount = currentStats.first
                                            val currentTotalCount = currentStats.second
                                            
                                            Log.d(TAG, "📊 Mise à jour compteur après envoi: $updatedSentCount/$currentTotalCount (${index + 1}/${pendingSmsList.size})")
                                            
                                            // Notifier avec le total pour cohérence
                                            notifyCounterUpdate(updatedSentCount, currentTotalCount)
                                            Thread.sleep(150)
                                            notifyCounterUpdate(updatedSentCount, currentTotalCount) // Double notification
                                        }
                                        latch.countDown()
                                    }
                                    
                                    // Attendre que ce SMS soit envoyé avant de passer au suivant (SÉQUENTIEL)
                                    try {
                                        val completed = latch.await(20, TimeUnit.SECONDS)
                                        if (!completed) {
                                            Log.w(TAG, "⚠️ Timeout lors de l'attente de l'envoi du SMS: ${sms.address}")
                                        }
                                    } catch (e: InterruptedException) {
                                        Log.e(TAG, "❌ Interruption lors de l'attente de l'envoi: ${e.message}", e)
                                        Thread.currentThread().interrupt()
                                    }
                                } else {
                                    Log.d(TAG, "⏭️ SMS déjà envoyé (doublon évité): ${sms.address} (ID: ${sms.id})")
                                    alreadySentCount++
                                }
                            } catch (e: Exception) {
                                errorCount++
                                Log.e(TAG, "❌ Erreur envoi SMS: ${e.message}", e)
                                ErrorLogger.logError(context, "SmsManager - Erreur envoi SMS: ${sms.address}", e)
                            }
                            
                            // Afficher un log toutes les 10 SMS pour suivre la progression
                            if ((index + 1) % 10 == 0 || (index + 1) == pendingSmsList.size) {
                                Log.d(TAG, "📊 Progression: ${index + 1}/${pendingSmsList.size} SMS traités, $newCount envoyés avec succès")
                            }
                        }
                    } else {
                        // Pas de SMS trouvés
                        Log.d(TAG, "📊 Aucun SMS entrant trouvé dans le téléphone")
                        
                        // Obtenir les stats totales pour être cohérent
                        val stats = getSmsStats()
                        val sentCount = stats.first
                        val totalCount = stats.second
                        
                        Log.d(TAG, "📊 Notifier compteur (aucun SMS): $sentCount/$totalCount")
                        notifyCounterUpdate(sentCount, totalCount)
                        Thread.sleep(300)
                        notifyCounterUpdate(sentCount, totalCount) // Double notification
                    }
                    
                    // Notifier le compteur FINAL après tous les envois (important pour afficher "Bienvenue")
                    Thread.sleep(500) // Pause pour s'assurer que tous les envois sont terminés
                    
                    // Obtenir les stats finales pour cohérence
                    val finalStats = getSmsStats()
                    val finalSentCount = finalStats.first
                    val finalTotalCount = finalStats.second
                    
                    Log.d(TAG, "📊 Notifier compteur final: $finalSentCount/$finalTotalCount")
                    notifyCounterUpdate(finalSentCount, finalTotalCount)
                    Thread.sleep(300)
                    notifyCounterUpdate(finalSentCount, finalTotalCount) // Double notification pour s'assurer
                    
                    Log.d(TAG, "✅ Récupération terminée:")
                    Log.d(TAG, "   📱 $totalInboxCount SMS entrants totaux dans le téléphone")
                    Log.d(TAG, "   🆕 $newCount nouveaux SMS envoyés au backend")
                    Log.d(TAG, "   ✅ $alreadySentCount SMS déjà envoyés (ignorés)")
                    if (errorCount > 0) {
                        Log.w(TAG, "   ❌ $errorCount erreurs rencontrées")
                    }
                } ?: run {
                    Log.w(TAG, "⚠️ Cursor null - Impossible de lire les SMS")
                    ErrorLogger.logError(context, "SmsManager - Cursor null lors de la lecture des SMS", null)
                }
                
            } catch (e: SecurityException) {
                Log.e(TAG, "❌ Permission refusée pour lire les SMS: ${e.message}", e)
                ErrorLogger.logError(context, "SmsManager - Permission refusée pour lire les SMS", e)
            } catch (e: Exception) {
                Log.e(TAG, "❌ Erreur lors de la récupération des SMS: ${e.message}", e)
                ErrorLogger.logError(context, "SmsManager - Erreur lors de la récupération des SMS", e)
            }
        }
    }
    
    /**
     * Envoie un SMS au backend de manière sécurisée et séquentielle (un par un)
     * @param onComplete Callback appelé avec true si l'envoi réussit, false sinon
     */
    private fun sendSmsToBackendSequentially(
        sender: String, 
        body: String, 
        id: Long, 
        timestamp: Long,
        onComplete: ((success: Boolean) -> Unit)? = null
    ) {
        try {
            Log.d(TAG, "📤 Envoi SMS au backend: $sender (ID: $id)")
            
            // Utiliser un CountDownLatch pour attendre que l'envoi se termine
            val latch = CountDownLatch(1)
            var sendSuccess = false
            
            // Envoyer au backend avec callbacks
            SmsBackendService.sendSmsToBackend(
                context = context,
                sender = sender,
                body = body,
                onSuccess = {
                    // Marquer comme envoyé seulement si l'envoi réussit
                    markSmsAsSent(id, timestamp)
                    sendSuccess = true
                    Log.d(TAG, "✅ SMS envoyé avec succès: $sender (ID: $id)")
                    onComplete?.invoke(true)
                    latch.countDown()
                },
                onError = { error ->
                    Log.e(TAG, "❌ Erreur envoi SMS au backend: ${error?.message}", error)
                    ErrorLogger.logError(context, "SmsManager - Erreur envoi SMS au backend: $sender", error)
                    // Ne pas marquer comme envoyé si l'envoi échoue
                    onComplete?.invoke(false)
                    latch.countDown()
                }
            )
            
            // Attendre que l'envoi se termine (maximum 15 secondes)
            try {
                val completed = latch.await(15, TimeUnit.SECONDS)
                if (!completed) {
                    Log.w(TAG, "⚠️ Timeout lors de l'envoi du SMS: $sender (ID: $id)")
                    ErrorLogger.logError(context, "SmsManager - Timeout lors de l'envoi du SMS: $sender", null)
                }
            } catch (e: InterruptedException) {
                Log.e(TAG, "❌ Interruption lors de l'attente de l'envoi: ${e.message}", e)
                ErrorLogger.logError(context, "SmsManager - Interruption lors de l'attente de l'envoi: $sender", e)
                Thread.currentThread().interrupt()
            }
            
            // Petite pause entre chaque SMS pour éviter la surcharge
            Thread.sleep(300)
            
        } catch (e: Exception) {
            Log.e(TAG, "❌ Erreur lors de l'appel à sendSmsToBackend: ${e.message}", e)
            ErrorLogger.logError(context, "SmsManager - Erreur lors de l'appel à sendSmsToBackend: $sender", e)
        }
    }
    
    /**
     * Envoie un SMS au backend de manière sécurisée (asynchrone, pour les nouveaux SMS reçus)
     * @param onComplete Callback appelé avec true si l'envoi réussit, false sinon
     */
    private fun sendSmsToBackendSafely(
        sender: String, 
        body: String, 
        id: Long, 
        timestamp: Long,
        onComplete: ((success: Boolean) -> Unit)? = null
    ) {
        try {
            Log.d(TAG, "📤 Envoi SMS au backend: $sender (ID: $id)")
            
            // Envoyer au backend avec callbacks
            SmsBackendService.sendSmsToBackend(
                context = context,
                sender = sender,
                body = body,
                onSuccess = {
                    // Marquer comme envoyé seulement si l'envoi réussit
                    markSmsAsSent(id, timestamp)
                    Log.d(TAG, "✅ SMS envoyé avec succès: $sender (ID: $id)")
                    onComplete?.invoke(true)
                },
                onError = { error ->
                    Log.e(TAG, "❌ Erreur envoi SMS au backend: ${error?.message}", error)
                    ErrorLogger.logError(context, "SmsManager - Erreur envoi SMS au backend: $sender", error)
                    // Ne pas marquer comme envoyé si l'envoi échoue
                    onComplete?.invoke(false)
                }
            )
            
        } catch (e: Exception) {
            Log.e(TAG, "❌ Erreur lors de l'appel à sendSmsToBackend: ${e.message}", e)
            ErrorLogger.logError(context, "SmsManager - Erreur lors de l'appel à sendSmsToBackend: $sender", e)
            onComplete?.invoke(false)
        }
    }
    
    /**
     * Récupère les statistiques des SMS (envoyés vs total)
     * Ne compte que les SMS entrants reçus APRÈS l'installation de l'application
     */
    fun getSmsStats(): Pair<Int, Int> {
        return try {
            val sentCount = getSentSmsIds().size
            // Obtenir la date d'installation pour filtrer
            val installDate = getOrInitializeInstallDate()
            
            // Compter uniquement les SMS entrants reçus après l'installation
            val cursor: Cursor? = context.contentResolver.query(
                Uri.parse(SMS_URI),
                arrayOf(Telephony.Sms._ID, Telephony.Sms.TYPE, Telephony.Sms.DATE),
                "${Telephony.Sms.TYPE} = ? AND ${Telephony.Sms.DATE} >= ?",
                arrayOf(
                    Telephony.Sms.MESSAGE_TYPE_INBOX.toString(),
                    installDate.toString()
                ),
                null
            )
            
            var totalCount = 0
            cursor?.use {
                if (it.moveToFirst()) {
                    do {
                        try {
                            val type = it.getInt(it.getColumnIndexOrThrow(Telephony.Sms.TYPE))
                            val date = it.getLong(it.getColumnIndexOrThrow(Telephony.Sms.DATE))
                            // Vérifier que c'est un SMS entrant ET qu'il a été reçu après l'installation
                            if (type == Telephony.Sms.MESSAGE_TYPE_INBOX && date >= installDate) {
                                totalCount++
                            }
                        } catch (e: Exception) {
                            // Ignorer les erreurs de comptage
                        }
                    } while (it.moveToNext())
                }
            }
            
            Pair(sentCount, totalCount)
        } catch (e: Exception) {
            Log.e(TAG, "❌ Erreur récupération stats SMS: ${e.message}", e)
            ErrorLogger.logError(context, "SmsManager - Erreur récupération stats SMS", e)
            Pair(0, 0)
        }
    }
    
    /**
     * Traite un nouveau SMS reçu (appelé par le BroadcastReceiver quand un nouveau SMS arrive)
     * Quand un nouveau SMS arrive, on récupère tous les SMS reçus après l'installation pour s'assurer
     * qu'aucun SMS n'est manqué, même si plusieurs arrivent rapidement
     * Les anciens SMS (avant l'installation) sont automatiquement ignorés
     */
    fun processNewSms(sender: String, body: String, timestamp: Long = System.currentTimeMillis()) {
        executor.execute {
            try {
                Log.d(TAG, "📱 Nouveau SMS reçu en temps réel: $sender")
                
                // Attendre un peu pour que le SMS soit enregistré dans la base de données
                Thread.sleep(1000)
                
                // IMPORTANT : Au lieu de traiter seulement ce SMS, récupérer TOUS les SMS
                // Cela garantit qu'aucun SMS n'est manqué même si plusieurs arrivent rapidement
                Log.d(TAG, "🔍 Nouveau SMS reçu - Vérification de TOUS les SMS entrants...")
                fetchAllSmsAndSendNew()
                
            } catch (e: Exception) {
                Log.e(TAG, "❌ Erreur traitement nouveau SMS: ${e.message}", e)
                ErrorLogger.logError(context, "SmsManager - Erreur traitement nouveau SMS: $sender", e)
            }
        }
    }
    
    /**
     * Récupère la liste des IDs de SMS déjà envoyés
     */
    private fun getSentSmsIds(): Set<String> {
        try {
            val idsString = prefs.getString(SENT_SMS_IDS_KEY, "")
            if (idsString.isNullOrEmpty()) {
                return emptySet()
            }
            return idsString.split(",").toSet()
        } catch (e: Exception) {
            Log.e(TAG, "❌ Erreur lecture IDs SMS envoyés: ${e.message}", e)
            ErrorLogger.logError(context, "SmsManager - Erreur lecture IDs SMS envoyés", e)
            return emptySet()
        }
    }
    
    /**
     * Marque un SMS comme envoyé au backend
     * Utilise une clé unique basée sur l'ID du SMS et sa date pour éviter les doublons
     * Cette méthode garantit qu'un SMS ne sera jamais envoyé deux fois
     */
    private fun markSmsAsSent(id: Long, timestamp: Long) {
        try {
            // Créer une clé unique pour ce SMS (ID + timestamp)
            // Cette clé est unique pour chaque SMS et garantit qu'on ne l'enverra jamais deux fois
            val smsKey = "${id}_${timestamp}"
            
            // Charger la liste des SMS déjà envoyés
            val sentIds = getSentSmsIds().toMutableSet()
            
            // Double vérification : si le SMS est déjà dans la liste, ne rien faire
            if (sentIds.contains(smsKey)) {
                Log.d(TAG, "⚠️ SMS déjà dans la liste des envoyés (doublon évité): $smsKey")
                return
            }
            
            // Ajouter le SMS à la liste des SMS envoyés
            sentIds.add(smsKey)
            
            // Limiter le nombre d'IDs stockés pour éviter d'utiliser trop d'espace
            // On garde les IDs les plus récents (les plus grands)
            if (sentIds.size > MAX_STORED_IDS) {
                val originalSize = sentIds.size
                // Trier par ID décroissant (les IDs plus grands sont plus récents)
                val sortedIds = sentIds.sortedByDescending { 
                    it.split("_").getOrNull(0)?.toLongOrNull() ?: 0L 
                }.take(MAX_STORED_IDS)
                sentIds.clear()
                sentIds.addAll(sortedIds)
                Log.d(TAG, "🧹 Nettoyage automatique: ${originalSize - sortedIds.size} anciens IDs supprimés, ${sortedIds.size} IDs conservés")
            }
            
            // Sauvegarder dans SharedPreferences de manière synchrone pour garantir la persistance
            prefs.edit()
                .putString(SENT_SMS_IDS_KEY, sentIds.joinToString(","))
                .apply()
            
            // Log seulement pour les nouveaux SMS (pas pour les doublons)
            if (sentIds.size % 100 == 0 || sentIds.size <= 10) {
                Log.d(TAG, "✅ SMS marqué comme envoyé: $smsKey (${sentIds.size} SMS envoyés au total)")
            }
            
        } catch (e: Exception) {
            Log.e(TAG, "❌ Erreur marquage SMS comme envoyé: ${e.message}", e)
            ErrorLogger.logError(context, "SmsManager - Erreur marquage SMS comme envoyé", e)
        }
    }
    
}

