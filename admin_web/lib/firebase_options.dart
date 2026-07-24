import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        return web;
    }
  }

  static const String _webApiKey = String.fromEnvironment(
    'FIREBASE_WEB_API_KEY',
    defaultValue: String.fromEnvironment(
      'FIREBASE_API_KEY',
      defaultValue: 'AIzaSyD1RIo1c0aDsWULLi9J7495hpXbS0N9zh0',
    ),
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: _webApiKey,
    appId: "1:540029186072:web:87a103dafc37b3e113d36d",
    messagingSenderId: "540029186072",
    projectId: "nutrilens-c590d",
    authDomain: "nutrilens-c590d.firebaseapp.com",
    storageBucket: "nutrilens-c590d.firebasestorage.app",
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyD1RIo1c0aDsWULLi9J7495hpXbS0N9zh0",
    appId: "1:540029186072:android:87a103dafc37b3e113d36d",
    messagingSenderId: "540029186072",
    projectId: "nutrilens-c590d",
    storageBucket: "nutrilens-c590d.firebasestorage.app",
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: "AIzaSyD1RIo1c0aDsWULLi9J7495hpXbS0N9zh0",
    appId: "1:540029186072:ios:87a103dafc37b3e113d36d",
    messagingSenderId: "540029186072",
    projectId: "nutrilens-c590d",
    storageBucket: "nutrilens-c590d.firebasestorage.app",
  );
}
