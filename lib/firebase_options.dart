// Placeholder Firebase options generated before running `flutterfire configure`.
// Replace this file by running:
//   flutterfire configure --platforms=web,ios,android
//
// While `isConfigured` is false, the app cleanly starts in Demo Mode so every
// screen can be previewed in the browser immediately.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  /// Set automatically to `true` when replaced with real credentials from
  /// `flutterfire configure`.
  static const bool isConfigured = false;

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'REPLACE_WITH_FLUTTERFIRE_WEB_API_KEY',
    appId: '1:000000000000:web:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'tsp-platform-demo',
    authDomain: 'tsp-platform-demo.firebaseapp.com',
    storageBucket: 'tsp-platform-demo.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'REPLACE_WITH_FLUTTERFIRE_ANDROID_API_KEY',
    appId: '1:000000000000:android:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'tsp-platform-demo',
    storageBucket: 'tsp-platform-demo.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REPLACE_WITH_FLUTTERFIRE_IOS_API_KEY',
    appId: '1:000000000000:ios:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'tsp-platform-demo',
    storageBucket: 'tsp-platform-demo.firebasestorage.app',
    iosBundleId: 'org.tsp.platform',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'REPLACE_WITH_FLUTTERFIRE_MACOS_API_KEY',
    appId: '1:000000000000:ios:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'tsp-platform-demo',
    storageBucket: 'tsp-platform-demo.firebasestorage.app',
    iosBundleId: 'org.tsp.platform',
  );
}
