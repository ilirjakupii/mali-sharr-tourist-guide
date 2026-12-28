import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (defaultTargetPlatform == TargetPlatform.android) return android;
    throw UnsupportedError('Firebase është konfiguruar aktualisht për Android.');
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBL3cwL_pRFIDmOADOU09NyetY_FLwtCzo',
    appId: '1:276777561192:android:df16ae0161468626e49fdd',
    messagingSenderId: '276777561192',
    projectId: 'mali-sharr',
    storageBucket: 'mali-sharr.firebasestorage.app',
  );
}
