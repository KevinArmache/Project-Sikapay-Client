# 🔧 Correction de la capture des SMS en arrière-plan - Sikapay

## 📋 Résumé des problèmes identifiés

Votre application ne capturait pas les SMS en arrière-plan pour les raisons suivantes :

1. **Bug dans le parsing PDU** : La variable `format` était déclarée dans la boucle au lieu d'être en dehors
2. **Service foreground non démarré automatiquement** : Le service n'était pas démarré quand l'app était tuée ou au démarrage du téléphone
3. **Pas de BootReceiver** : Le service ne redémarrait pas après un redémarrage du téléphone
4. **Pas d'Application personnalisée** : Aucun mécanisme pour maintenir le service actif
5. **Type de foreground service manquant** : Android 12+ nécessite un type déclaré pour les services foreground
6. **Priorité du receiver trop basse** : La priorité du SmsReceiver n'était pas maximale

## ✅ Solutions implémentées

### 1. Correction du bug PDU dans `SmsReceiver.kt`

- ✅ Déplacement de la variable `format` en dehors de la boucle
- ✅ Ajout de la gestion correcte des versions Android

### 2. Modification de `SmsReceiver.kt`

- ✅ Démarrage automatique du service foreground quand un SMS arrive
- ✅ Suppression de la logique de relance automatique (restrictions Android)

### 3. Création de `BootReceiver.kt`

- ✅ Nouveau receiver pour démarrer le service au démarrage du téléphone
- ✅ Support des différents types de démarrage (boot, quickboot, etc.)

### 4. Création de `SikapayApplication.kt`

- ✅ Classe Application personnalisée qui démarre le service au lancement de l'app
- ✅ Garantit que le service est toujours actif

### 5. Amélioration de `SmsForegroundService.kt`

- ✅ Notification persistante (ongoing) qui ne peut pas être supprimée
- ✅ Support Android 12+ avec type de foreground service déclaré
- ✅ Gestion améliorée des erreurs et logs
- ✅ Service configuré avec `START_STICKY` pour redémarrage automatique

### 6. Mise à jour de `AndroidManifest.xml`

- ✅ Ajout de `BootReceiver` avec les permissions nécessaires
- ✅ Configuration de `SikapayApplication` comme Application personnalisée
- ✅ Priorité maximale (2147483647) pour le SmsReceiver
- ✅ Type de foreground service déclaré (`dataSync`)
- ✅ Permissions Android 12+ ajoutées (`FOREGROUND_SERVICE_DATA_SYNC`, `POST_NOTIFICATIONS`)
- ✅ Configuration `stopWithTask="false"` pour que le service continue même si l'app est fermée

## 🚀 Instructions d'utilisation

### 1. Compiler et installer l'application

```bash
flutter clean
flutter pub get
flutter build apk --release
# ou
flutter install
```

### 2. **IMPORTANT : Configuration requise sur le téléphone**

Pour que la capture des SMS fonctionne en arrière-plan, vous DEVEZ :

#### a) Désactiver l'optimisation de batterie pour Sikapay

1. Aller dans **Paramètres** → **Applications** → **Sikapay**
2. Cliquer sur **Batterie**
3. Sélectionner **Non optimisée** ou **Non restreint**
4. Activer **Autoriser l'activité en arrière-plan**

#### b) Autoriser les permissions SMS

1. Aller dans **Paramètres** → **Applications** → **Sikapay** → **Permissions**
2. Autoriser **SMS et MMS**
3. Autoriser **Notifications** (Android 13+)

#### c) Désactiver le mode Économie d'énergie pour Sikapay

1. Aller dans **Paramètres** → **Batterie** → **Mode économie d'énergie**
2. Ajouter Sikapay aux exceptions

#### d) Vérifier que l'application n'est pas en "Mode veille"

1. Aller dans **Paramètres** → **Applications** → **Sikapay**
2. Désactiver le **Mode veille** si activé

### 3. Tester la capture des SMS

1. **Fermer complètement l'application** (pas seulement en arrière-plan)
2. **Envoyer un SMS de test** depuis un autre téléphone
3. **Vérifier les logs** avec `adb logcat | grep -i sms`
4. **Vérifier que le SMS est capturé** dans l'application

### 4. Vérifier que le service est actif

Vous devriez voir une notification persistante "Surveillance des SMS en cours..." dans la barre de notifications. Cette notification ne doit pas être supprimée car elle maintient le service actif.

## 🔍 Dépannage

### Le service ne démarre pas

- Vérifier les logs : `adb logcat | grep -i "SmsForegroundService\|SikapayApplication\|BootReceiver"`
- Vérifier que les permissions sont accordées
- Vérifier que l'optimisation de batterie est désactivée

### Les SMS ne sont pas capturés

- Vérifier que le SmsReceiver est enregistré : `adb shell dumpsys package com.example.myapp | grep -i receiver`
- Vérifier les logs : `adb logcat | grep -i "SmsReceiver"`
- Vérifier que le service foreground est actif
- Vérifier que les permissions SMS sont accordées

### Le service s'arrête après quelques minutes

- Vérifier l'optimisation de batterie (voir instructions ci-dessus)
- Vérifier que le mode Économie d'énergie est désactivé
- Vérifier que l'application n'est pas en "Mode veille"

## 📱 Compatibilité Android

- ✅ **Android 5.0+ (API 21+)** : Support complet
- ✅ **Android 8.0+ (API 26+)** : Service foreground requis (implémenté)
- ✅ **Android 12+ (API 31+)** : Type de foreground service déclaré (implémenté)
- ✅ **Android 13+ (API 33+)** : Permission POST_NOTIFICATIONS (implémentée)

## 🎯 Points importants

1. **Le service foreground est CRITIQUE** : Il maintient l'application active même quand elle est tuée
2. **L'optimisation de batterie DOIT être désactivée** : Sinon Android tuera le service
3. **La notification persistante est NÉCESSAIRE** : Ne la supprimez pas
4. **Le BootReceiver démarre le service au démarrage** : Le service sera actif même après un redémarrage

## 📝 Notes techniques

- Le service utilise `START_STICKY` pour être redémarré automatiquement s'il est tué
- La priorité du SmsReceiver est maximale (2147483647) pour capturer les SMS en premier
- Le service foreground utilise le type `dataSync` pour Android 12+
- La notification est en `IMPORTANCE_LOW` pour ne pas déranger l'utilisateur
- Le service ne s'arrête pas même si l'application est fermée (`stopWithTask="false"`)

## 🐛 Limitations connues

1. **Android peut toujours tuer le service** si l'optimisation de batterie est activée
2. **Certains fabricants** (Xiaomi, Huawei, etc.) ont des restrictions supplémentaires
3. **Le mode Économie d'énergie** peut tuer le service même si l'optimisation est désactivée
4. **Les SMS peuvent ne pas être capturés** si le téléphone est en mode Avion ou si le service réseau est désactivé

## 🔄 Prochaines améliorations possibles

1. Ajouter un WorkManager pour une meilleure fiabilité
2. Implémenter un système de retry pour les SMS non capturés
3. Ajouter une interface utilisateur pour vérifier l'état du service
4. Implémenter un système de logs pour le débogage
5. Ajouter des tests automatisés pour vérifier la capture des SMS

---

**Date de création** : $(date)
**Version** : 1.0.0
**Auteur** : Assistant IA
