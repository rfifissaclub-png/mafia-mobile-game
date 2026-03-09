# Configuration Firebase — MAFIA: SECRET SOCIETY

## 1. Projet Firebase

1. Aller sur [Firebase Console](https://console.firebase.google.com/).
2. Créer un projet (ex. `mafia-secret-society`) ou utiliser un existant.
3. Activer **Authentication** → Méthodes de connexion → **Google** et **E-mail/Mot de passe**.

## 2. Application Android

1. Dans le projet Firebase, ajouter une application **Android**.
2. **Nom du package** : celui de l’app (ex. `com.example.mafia_secret_society` — voir `android/app/build.gradle` → `applicationId`).
3. Télécharger `google-services.json` et le placer dans :
   ```
   flutter_app/android/app/google-services.json
   ```
4. Référencer le plugin dans `android/build.gradle` (project) et `android/app/build.gradle` (app) si ce n’est pas déjà fait (voir [doc Flutter Firebase](https://firebase.google.com/docs/flutter/setup)).

## 3. Options Flutter (recommandé)

Depuis la racine de **flutter_app** :

```bash
dart pub global activate flutterfire_cli
dart run flutterfire configure
```

Cela génère `lib/firebase_options.dart` avec les vraies clés pour Android/iOS/Web.

## 4. Backend (vérification des tokens)

Sur le serveur Node.js, pour vérifier les tokens Firebase :

1. Dans Firebase Console → Paramètres du projet → Comptes de service → Générer une nouvelle clé privée.
2. Mettre la variable d’environnement `GOOGLE_APPLICATION_CREDENTIALS` pointant vers le fichier JSON, ou utiliser `FIREBASE_PROJECT_ID` et initialiser `firebase-admin` avec la clé dans le code.
3. Redémarrer le backend : `POST /auth/verify` utilisera alors Firebase Admin pour valider le token.

Sans config backend, l’auth reste en mode dev (token accepté tel quel).
