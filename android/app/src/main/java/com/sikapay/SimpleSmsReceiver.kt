package com.sikapay

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.telephony.SmsMessage
import android.util.Log

/**
 * BroadcastReceiver simple pour détecter les nouveaux SMS quand l'application est ouverte
 * Utilisé uniquement quand l'app est active (enregistré dynamiquement dans MainActivity)
 */
class SimpleSmsReceiver : BroadcastReceiver() {

    companion object {
        private const val TAG = "SimpleSmsReceiver"
    }

    override fun onReceive(context: Context, intent: Intent) {
        try {
            Log.d(TAG, "📱 SMS reçu - Action: ${intent.action}")
            
            // Vérifier si c'est un SMS reçu
            if (intent.action != "android.provider.Telephony.SMS_RECEIVED") {
                Log.d(TAG, "⚠️ Action non SMS_RECEIVED, ignoré")
                return
            }
            
            val bundle: Bundle? = intent.extras
            if (bundle == null) {
                Log.w(TAG, "❌ Bundle null - Aucun SMS reçu")
                ErrorLogger.logError(context, "SimpleSmsReceiver - Bundle null", null)
                return
            }
            
            val pdus = bundle["pdus"] as? Array<*>
            if (pdus == null || pdus.isEmpty()) {
                Log.w(TAG, "❌ Aucun PDU trouvé dans le bundle")
                ErrorLogger.logError(context, "SimpleSmsReceiver - Aucun PDU trouvé", null)
                return
            }
            
            Log.d(TAG, "✅ ${pdus.size} PDU(s) trouvé(s)")
            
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
                    ErrorLogger.logError(context, "SimpleSmsReceiver - Erreur parsing PDU", e)
                }
            }
            
            val body = sb.toString()
            val from = sender ?: "inconnu"
            val timestamp = System.currentTimeMillis()
            
            Log.d(TAG, "✅ SMS capturé de $from : ${body.take(50)}...")
            
            // Traiter le SMS via SmsManager
            try {
                val smsManager = SmsManager.getInstance(context)
                smsManager.processNewSms(from, body, timestamp)
                Log.d(TAG, "✅ SMS transmis à SmsManager pour traitement")
            } catch (e: Exception) {
                Log.e(TAG, "❌ Erreur transmission à SmsManager: ${e.message}", e)
                ErrorLogger.logError(context, "SimpleSmsReceiver - Erreur transmission à SmsManager", e)
            }
            
        } catch (e: Exception) {
            Log.e(TAG, "❌ ERREUR CRITIQUE dans onReceive: ${e.message}", e)
            ErrorLogger.logError(context, "SimpleSmsReceiver - ERREUR CRITIQUE dans onReceive", e)
        }
    }
}

