// Konfigurasi Firebase untuk BukuQu (hanya Android).
//
// Isi file ini setara dengan file yang dibuat `flutterfire configure`
// (Modul 10 Langkah B.2). Nilainya diambil dari Firebase Console:
// Project settings -> Your apps -> aplikasi Android
// dev.appmob.dede.bukuqu_3010 -> file google-services.json.
//
//   apiKey            = client[0].api_key[0].current_key
//   appId             = client[0].client_info.mobilesdk_app_id
//   messagingSenderId = project_info.project_number
//   projectId         = project_info.project_id
//   storageBucket     = project_info.storage_bucket
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  /// Memilih konfigurasi sesuai platform yang sedang berjalan.
  /// BukuQu hanya didaftarkan untuk Android.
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
