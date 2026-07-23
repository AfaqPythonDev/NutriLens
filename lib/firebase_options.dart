// File generated for NutriLens Firebase configuration.
// ignore_for_file: lines_longer_than_80_chars, avoid_classes_with_only_static_members
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with NutriLens Firebase app.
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
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyD1RIo1c0aDsWULLi9J7495hpXbS0N9zh0',
    appId: '1:540029186072:web:87a103dafc37b3e113d36d',
    messagingSenderId: '540029186072',
    projectId: 'nutrilens-c590d',
    authDomain: 'nutrilens-c590d.firebaseapp.com',
    storageBucket: 'nutrilens-c590d.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD1RIo1c0aDsWULLi9J7495hpXbS0N9zh0',
    appId: '1:540029186072:android:87a103dafc37b3e113d36d',
    messagingSenderId: '540029186072',
    projectId: 'nutrilens-c590d',
    storageBucket: 'nutrilens-c590d.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyD1RIo1c0aDsWULLi9J7495hpXbS0N9zh0',
    appId: '1:540029186072:ios:87a103dafc37b3e113d36d',
    messagingSenderId: '540029186072',
    projectId: 'nutrilens-c590d',
    storageBucket: 'nutrilens-c590d.firebasestorage.app',
    iosBundleId: 'com.nutrilens.app',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyD1RIo1c0aDsWULLi9J7495hpXbS0N9zh0',
    appId: '1:540029186072:ios:87a103dafc37b3e113d36d',
    messagingSenderId: '540029186072',
    projectId: 'nutrilens-c590d',
    storageBucket: 'nutrilens-c590d.firebasestorage.app',
    iosBundleId: 'com.nutrilens.app',
  );
}
