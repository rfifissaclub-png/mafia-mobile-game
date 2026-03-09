// Fichier généré par: dart run flutterfire configure
// Sans Firebase configuré, utilisez les placeholders ci-dessous pour que l'app compile.
// Pour activer Firebase: installer la CLI (dart pub global activate flutterfire_cli)
// puis exécuter dans flutter_app: dart run flutterfire configure

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    return const FirebaseOptions(
      apiKey: String.fromEnvironment(
        'FIREBASE_API_KEY',
        defaultValue: 'AIzaSyPLACEHOLDER_REMPLACER_PAR_FLUTTERFIRE_CONFIGURE',
      ),
      appId: String.fromEnvironment(
        'FIREBASE_APP_ID',
        defaultValue: '1:000000000000:android:placeholder',
      ),
      messagingSenderId: String.fromEnvironment(
        'FIREBASE_MESSAGING_SENDER_ID',
        defaultValue: '000000000000',
      ),
      projectId: String.fromEnvironment(
        'FIREBASE_PROJECT_ID',
        defaultValue: 'mafia-secret-society',
      ),
      storageBucket: String.fromEnvironment(
        'FIREBASE_STORAGE_BUCKET',
        defaultValue: 'mafia-secret-society.appspot.com',
      ),
    );
  }
}
