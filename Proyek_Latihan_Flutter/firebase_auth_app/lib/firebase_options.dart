// File konfigurasi Firebase Options
// File ini biasanya dihasilkan secara otomatis dengan menjalankan: flutterfire configure
// Atau kamu bisa mengisi konstanta di bawah sesuai project di Firebase Console.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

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
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // GANTI DENGAN KUNCI PROYEK FIREBASE KAMU:
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyC3n3Ly-xtCaXLRPPt-LHVvz1aYrOot0SE',
    appId: '1:600769409246:web:100bcb47b22ea2c1c5d24f',
    messagingSenderId: '600769409246',
    projectId: 'tokokita-firebase-59',
    authDomain: 'tokokita-firebase-59.firebaseapp.com',
    storageBucket: 'tokokita-firebase-59.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDemoDummyApiKeyForAndroid1234567',
    appId: '1:600769409246:android:abcdef1234567890abc',
    messagingSenderId: '600769409246',
    projectId: 'tokokita-firebase-59',
    storageBucket: 'tokokita-firebase-59.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDemoDummyApiKeyForIos1234567890',
    appId: '1:600769409246:ios:abcdef1234567890abcdef',
    messagingSenderId: '600769409246',
    projectId: 'tokokita-firebase-59',
    storageBucket: 'tokokita-firebase-59.firebasestorage.app',
    iosBundleId: 'com.example.firebaseAuthApp',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDemoDummyApiKeyForMac1234567890',
    appId: '1:600769409246:ios:abcdef1234567890abcdef',
    messagingSenderId: '600769409246',
    projectId: 'tokokita-firebase-59',
    storageBucket: 'tokokita-firebase-59.firebasestorage.app',
    iosBundleId: 'com.example.firebaseAuthApp',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDemoDummyApiKeyForWindows123456',
    appId: '1:600769409246:web:100bcb47b22ea2c1c5d24f',
    messagingSenderId: '600769409246',
    projectId: 'tokokita-firebase-59',
    authDomain: 'tokokita-firebase-59.firebaseapp.com',
    storageBucket: 'tokokita-firebase-59.firebasestorage.app',
  );
}
