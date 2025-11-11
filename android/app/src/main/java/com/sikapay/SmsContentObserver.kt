package com.sikapay

import android.database.ContentObserver
import android.database.Cursor
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.Telephony
import android.util.Log
import android.content.Context
import androidx.preference.PreferenceManager
import java.text.SimpleDateFormat
import java.util.*

/**
 * ContentObserver pour surveiller les SMS dans la base de données système
 * Cette solution fonctionne même si le BroadcastReceiver est désactivé par le fabricant
 * 
 * IMPORTANT : Utilisé comme solution de secours pour les fabricants chinois (Tecno, Xiaomi, etc.)
 */
class SmsContentObserver(
    private val context: Context,
    handler: Handler?
) : ContentObserver(handler) {

    companion object {
        private const val TAG = "SmsContentObserver"
        private const val SMS_URI = "content://sms"
        private const val LAST_SMS_ID_KEY = "sikapay_last_sms_id"
        private const val LAST_SMS_TIMESTAMP_KEY = "sikapay_last_sms_timestamp"
    }

    private val prefs = PreferenceManager.getDefaultSharedPreferences(context)
    private var lastProcessedId: Long = -1
    private var lastProcessedTimestamp: Long = 0

    init {
        try {
            // Charger le dernier SMS traité
            lastProcessedId = prefs.getLong(LAST_SMS_ID_KEY, -1)
            lastProcessedTimestamp = prefs.getLong(LAST_SMS_TIMESTAMP_KEY, 0)
            
            // Si c'est la première fois, initialiser avec le dernier SMS actuel pour éviter de traiter les anciens
            if (lastProcessedId < 0 || lastProcessedTimestamp <= 0) {
                initializeLastSmsId()
            }
            
            Log.d(TAG, "📱 SmsContentObserver initialisé - Dernier SMS ID: $lastProcessedId, Timestamp: $lastProcessedTimestamp")
        } catch (e: Exception) {
            Log.e(TAG, "❌ Erreur initialisation SmsContentObserver: ${e.message}", e)
            ErrorLogger.logError(context, "SmsContentObserver - Erreur initialisation", e)
            // Initialiser avec des valeurs par défaut pour éviter les crashes
            lastProcessedTimestamp = System.currentTimeMillis()
        }
    }
    
    /**
     * Initialiser le dernier SMS ID avec le dernier SMS dans la base de données
     * pour éviter de traiter les anciens SMS au premier démarrage
     */
    private fun initializeLastSmsId() {
        try {
            val cursor: Cursor? = context.contentResolver.query(
                Uri.parse(SMS_URI),
                arrayOf(Telephony.Sms._ID, Telephony.Sms.DATE),
                "${Telephony.Sms.TYPE} = ?",
                arrayOf(Telephony.Sms.MESSAGE_TYPE_INBOX.toString()),
                "${Telephony.Sms._ID} DESC LIMIT 1"
            )
            
            cursor?.use {
                if (it.moveToFirst()) {
                    val lastId = it.getLong(it.getColumnIndexOrThrow(Telephony.Sms._ID))
                    val lastDate = it.getLong(it.getColumnIndexOrThrow(Telephony.Sms.DATE))
                    
                    // Initialiser seulement si on trouve un SMS
                    if (lastId > 0) {
                        lastProcessedId = lastId
                        lastProcessedTimestamp = lastDate
                        
                        prefs.edit()
                            .putLong(LAST_SMS_ID_KEY, lastProcessedId)
                            .putLong(LAST_SMS_TIMESTAMP_KEY, lastProcessedTimestamp)
                            .apply()
                        
                        Log.d(TAG, "✅ Dernier SMS ID initialisé: $lastProcessedId (Date: $lastDate)")
                    } else {
                        // Pas de SMS, utiliser l'heure actuelle moins 1 minute
                        lastProcessedTimestamp = System.currentTimeMillis() - 60000
                        Log.d(TAG, "⚠️ Aucun SMS trouvé - Initialisation avec timestamp actuel")
                    }
                } else {
                    // Pas de SMS dans la base, utiliser l'heure actuelle moins 1 minute
                    lastProcessedTimestamp = System.currentTimeMillis() - 60000
                    Log.d(TAG, "⚠️ Aucun SMS dans la base - Initialisation avec timestamp actuel")
                }
            } ?: run {
                // Cursor null, utiliser l'heure actuelle moins 1 minute
                lastProcessedTimestamp = System.currentTimeMillis() - 60000
                Log.d(TAG, "⚠️ Cursor null - Initialisation avec timestamp actuel")
            }
        } catch (e: SecurityException) {
            Log.e(TAG, "❌ Permission refusée pour lire les SMS: ${e.message}")
            ErrorLogger.logError(context, "SmsContentObserver - Permission refusée pour lire les SMS", e)
            // Si permission refusée, utiliser l'heure actuelle
            lastProcessedTimestamp = System.currentTimeMillis()
        } catch (e: Exception) {
            Log.e(TAG, "❌ Erreur initialisation dernier SMS ID: ${e.message}", e)
            ErrorLogger.logError(context, "SmsContentObserver - Erreur initialisation dernier SMS ID", e)
            // Si erreur, utiliser l'heure actuelle pour ne traiter que les nouveaux SMS
            lastProcessedTimestamp = System.currentTimeMillis()
        }
    }

    override fun onChange(selfChange: Boolean) {
        onChange(selfChange, null)
    }

    override fun onChange(selfChange: Boolean, uri: Uri?) {
        super.onChange(selfChange, uri)
        Log.d(TAG, "📱 ContentObserver onChange déclenché - selfChange: $selfChange, uri: $uri")
        
        // Traiter dans un thread séparé pour éviter les problèmes avec le MainLooper
        // Utiliser un thread séparé au lieu du MainLooper pour éviter les crashes quand l'app est fermée
        Thread {
            try {
                Log.d(TAG, "🔍 Vérification des nouveaux SMS via ContentObserver...")
                checkForNewSms()
            } catch (e: Exception) {
                Log.e(TAG, "❌ Erreur lors de la vérification des SMS: ${e.message}", e)
                ErrorLogger.logError(context, "SmsContentObserver - Erreur lors de la vérification des SMS", e)
            }
        }.start()
    }

    /**
     * Vérifier les nouveaux SMS dans la base de données
     */
    private fun checkForNewSms() {
        try {
            // Construire la requête SQL
            val selection: String
            val selectionArgs: Array<String>
            
            // Toujours vérifier seulement les SMS plus récents que le dernier traité
            if (lastProcessedId > 0 && lastProcessedTimestamp > 0) {
                selection = "${Telephony.Sms.TYPE} = ? AND (${Telephony.Sms._ID} > ? OR (${Telephony.Sms._ID} = ? AND ${Telephony.Sms.DATE} > ?))"
                selectionArgs = arrayOf(
                    Telephony.Sms.MESSAGE_TYPE_INBOX.toString(),
                    lastProcessedId.toString(),
                    lastProcessedId.toString(),
                    lastProcessedTimestamp.toString()
                )
            } else {
                // Si pas de dernier SMS, ne traiter que les SMS reçus après maintenant
                val currentTime = System.currentTimeMillis()
                selection = "${Telephony.Sms.TYPE} = ? AND ${Telephony.Sms.DATE} >= ?"
                selectionArgs = arrayOf(
                    Telephony.Sms.MESSAGE_TYPE_INBOX.toString(),
                    currentTime.toString()
                )
                Log.d(TAG, "⚠️ Pas de dernier SMS trouvé - Ne traiter que les SMS après $currentTime")
            }
            
            val cursor: Cursor? = context.contentResolver.query(
                Uri.parse(SMS_URI),
                arrayOf(
                    Telephony.Sms._ID,
                    Telephony.Sms.ADDRESS,
                    Telephony.Sms.BODY,
                    Telephony.Sms.DATE,
                    Telephony.Sms.TYPE
                ),
                selection,
                selectionArgs,
                "${Telephony.Sms._ID} DESC LIMIT 10"
            )

            cursor?.use {
                val newSmsList = mutableListOf<Pair<Pair<String, String>, Pair<Long, Long>>>()
                
                if (it.moveToFirst()) {
                    do {
                        try {
                            val id = it.getLong(it.getColumnIndexOrThrow(Telephony.Sms._ID))
                            val address = it.getString(it.getColumnIndexOrThrow(Telephony.Sms.ADDRESS)) ?: "inconnu"
                            val body = it.getString(it.getColumnIndexOrThrow(Telephony.Sms.BODY)) ?: ""
                            val date = it.getLong(it.getColumnIndexOrThrow(Telephony.Sms.DATE))
                            val type = it.getInt(it.getColumnIndexOrThrow(Telephony.Sms.TYPE))

                            // Vérifier que c'est un SMS entrant
                            if (type == Telephony.Sms.MESSAGE_TYPE_INBOX) {
                                // Vérifier que c'est un nouveau SMS (non traité)
                                // Ne traiter que les SMS plus récents que le dernier traité
                                val isNewSms = if (lastProcessedId < 0 || lastProcessedTimestamp <= 0) {
                                    // Si pas de dernier SMS, ne traiter que les SMS très récents (dernières 5 minutes)
                                    val fiveMinutesAgo = System.currentTimeMillis() - (5 * 60 * 1000)
                                    date >= fiveMinutesAgo
                                } else {
                                    // Vérifier si le SMS est plus récent que le dernier traité
                                    id > lastProcessedId || (id == lastProcessedId && date > lastProcessedTimestamp)
                                }
                                
                                if (isNewSms) {
                                    newSmsList.add(Pair(Pair(address, body), Pair(id, date)))
                                    Log.d(TAG, "📱 Nouveau SMS détecté via ContentObserver: $address (ID: $id, Date: $date)")
                                } else {
                                    Log.d(TAG, "⏭️ SMS ignoré (déjà traité ou trop ancien): ID=$id, LastID=$lastProcessedId")
                                }
                            }
                        } catch (e: Exception) {
                            Log.e(TAG, "❌ Erreur lecture SMS depuis cursor: ${e.message}")
                            ErrorLogger.logError(context, "SmsContentObserver - Erreur lecture SMS depuis cursor", e)
                        }
                    } while (it.moveToNext())
                }
                
                // Traiter les nouveaux SMS (du plus ancien au plus récent pour éviter les problèmes d'ordre)
                newSmsList.sortedBy { it.second.first }.forEach { (smsData, idData) ->
                    val (address, body) = smsData
                    val (id, date) = idData
                    
                    try {
                        processSms(address, body, id, date)
                        
                        // Mettre à jour le dernier SMS traité (garder le plus récent)
                        if (id > lastProcessedId || (id == lastProcessedId && date > lastProcessedTimestamp)) {
                            lastProcessedId = id
                            lastProcessedTimestamp = date
                            
                            // Sauvegarder dans les préférences
                            prefs.edit()
                                .putLong(LAST_SMS_ID_KEY, lastProcessedId)
                                .putLong(LAST_SMS_TIMESTAMP_KEY, lastProcessedTimestamp)
                                .apply()
                            
                            Log.d(TAG, "✅ SMS traité - Dernier ID: $lastProcessedId, Timestamp: $lastProcessedTimestamp")
                        }
                    } catch (e: Exception) {
                        Log.e(TAG, "❌ Erreur traitement SMS: ${e.message}", e)
                        ErrorLogger.logError(context, "SmsContentObserver - Erreur traitement SMS", e)
                    }
                }
            }
        } catch (e: SecurityException) {
            Log.e(TAG, "❌ Permission refusée pour lire les SMS: ${e.message}")
            ErrorLogger.logError(context, "SmsContentObserver - Permission refusée pour lire les SMS (checkForNewSms)", e)
        } catch (e: Exception) {
            Log.e(TAG, "❌ Erreur lors de la lecture des SMS: ${e.message}", e)
            ErrorLogger.logError(context, "SmsContentObserver - Erreur lors de la lecture des SMS", e)
        }
    }

    /**
     * Traiter le SMS capturé
     */
    private fun processSms(sender: String, body: String, id: Long, timestamp: Long) {
        Log.d(TAG, "✅ SMS capturé via ContentObserver de $sender : $body")
        
        // Envoyer directement au backend dans un thread séparé pour éviter les blocages
        Thread {
            try {
                SmsBackendService.sendSmsToBackend(context, sender, body)
                Log.d(TAG, "📤 SMS envoyé au backend depuis ContentObserver")
            } catch (e: Exception) {
                Log.e(TAG, "❌ Erreur envoi au backend depuis ContentObserver: ${e.message}", e)
                ErrorLogger.logError(context, "SmsContentObserver - Erreur envoi au backend", e)
            }
        }.start()
        
        // Démarrer le service foreground
        try {
            SmsForegroundService.startService(context)
            Log.d(TAG, "🚀 Service foreground démarré depuis ContentObserver")
        } catch (e: Exception) {
            Log.e(TAG, "❌ Erreur démarrage service depuis ContentObserver: ${e.message}", e)
            ErrorLogger.logError(context, "SmsContentObserver - Erreur démarrage service", e)
        }
    }

    /**
     * Vérifier les SMS au démarrage (pour capturer les SMS manqués)
     * ⚠️ IMPORTANT : Ne vérifier que les SMS très récents pour éviter de traiter tous les anciens
     */
    fun checkExistingSms() {
        Log.d(TAG, "🔍 Vérification des SMS existants (seulement les très récents)...")
        // Utiliser un thread séparé pour éviter les problèmes
        Thread {
            try {
                // Sauvegarder l'état actuel
                val savedLastId = lastProcessedId
                val savedLastTimestamp = lastProcessedTimestamp
                
                // Ne vérifier que les SMS des 10 dernières minutes
                // pour éviter de traiter tous les anciens SMS au démarrage
                val tenMinutesAgo = System.currentTimeMillis() - (10 * 60 * 1000)
                
                if (lastProcessedTimestamp < tenMinutesAgo || lastProcessedTimestamp <= 0) {
                    // Temporairement modifier le timestamp pour ne vérifier que les SMS récents
                    lastProcessedTimestamp = tenMinutesAgo
                    Log.d(TAG, "📅 Vérification des SMS depuis ${tenMinutesAgo} (10 dernières minutes)")
                }
                
                checkForNewSms()
                
                // Restaurer l'état original si aucun SMS n'a été trouvé
                // Sinon, garder les nouvelles valeurs mises à jour
                if (lastProcessedId == savedLastId && lastProcessedTimestamp == tenMinutesAgo) {
                    lastProcessedTimestamp = savedLastTimestamp
                }
            } catch (e: Exception) {
                Log.e(TAG, "❌ Erreur lors de la vérification des SMS existants: ${e.message}", e)
                ErrorLogger.logError(context, "SmsContentObserver - Erreur lors de la vérification des SMS existants", e)
            }
        }.start()
    }
}

