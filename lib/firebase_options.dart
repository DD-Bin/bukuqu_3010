import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return android;
    }
    throw UnsupportedError(
      'BukuQu hanya dikonfigurasi untuk Android. '
      'Jalankan di HP atau emulator Android.',
    );
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAPYbKmZNn30gxeO2OiG9oNLvJTl0GsMxE',
    appId: '1:429824262839:android:6c8c009df4364214084332',
    messagingSenderId: '429824262839',
    projectId: 'bukuqu-2411533010',
    storageBucket: 'bukuqu-2411533010.firebasestorage.app',
  );
}
