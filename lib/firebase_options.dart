// ──────────────────────────────────────────────────────────────────────────────
// IMPORTANT: Replace all placeholder values with your own Firebase project config.
// Run: flutterfire configure  (installs flutterfire_cli first)
// Or copy values from Firebase Console → Project Settings → Your apps
// ──────────────────────────────────────────────────────────────────────────────

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for this platform.',
        );
    }
  }

  // ── Replace with your Firebase project values ──────────────────────────────

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDg1ZT1wP_QbMCHBdlFWDurnZR3-0MsIIA',
    appId: '1:745927464778:android:89b37a140fe32d583253b3',
    messagingSenderId: '745927464778',
    projectId: 'emotionapp-3b51e',
    storageBucket: 'emotionapp-3b51e.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDg1ZT1wP_QbMCHBdlFWDurnZR3-0MsIIA',
    appId: '1:745927464778:ios:xxxxxxx', // Valeur GOOGLE_APP_ID dans le .plist
    messagingSenderId: '745927464778',
    projectId: 'emotionapp-3b51e',
    storageBucket: 'emotionapp-3b51e.firebasestorage.app',
    iosClientId: '745927464778-xxxxxxx.apps.googleusercontent.com', // Valeur CLIENT_ID dans le .plist
    iosBundleId: 'com.example.projet', // <── TA VALEUR ICI
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'YOUR_WEB_API_KEY',
    appId: 'YOUR_WEB_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
    authDomain: 'YOUR_PROJECT_ID.firebaseapp.com',
  );
}