import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import '../../firebase_options.dart';

class FirebaseService {
  /// Firebase'i bir kez başlatır. Crashlytics ayarı açılışı bekletmez.
  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      // App Check: Firestore'a (geri bildirim, anket) yalnızca Play'den
      // kurulmuş gerçek uygulama yazabilsin. Zorunlu kılma Firebase
      // konsolunda yapılır; paylaşılan proje olduğu için diğer uygulamalar
      // da hazır olmadan açılmamalı. Açılışı bekletmez.
      FirebaseAppCheck.instance
          .activate(
            providerAndroid: kDebugMode
                ? const AndroidDebugProvider()
                : const AndroidPlayIntegrityProvider(),
          )
          .catchError((Object e) => debugPrint('App Check: $e'));
      FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
      FirebaseCrashlytics.instance
          .setCrashlyticsCollectionEnabled(true)
          .catchError((Object e) => debugPrint('Crashlytics: $e'));
    } catch (e, stack) {
      debugPrint('Firebase initialization failed: $e');
      debugPrintStack(stackTrace: stack);
    }
  }

  static Future<void> logError(
    dynamic exception,
    StackTrace? stack, {
    bool fatal = false,
  }) async {
    try {
      await FirebaseCrashlytics.instance.recordError(
        exception,
        stack,
        fatal: fatal,
      );
    } catch (e) {
      debugPrint('Crashlytics error logging failed: $e');
    }
  }
}
