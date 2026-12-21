import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Utilitas pemantauan Crashlytics dan Analytics untuk rilis beta.
///
/// Catatan konfigurasi manual:
/// Jalankan `flutterfire configure` terlebih dahulu pada proyek Firebase aktif
/// agar `firebase_options.dart` dan berkas konfigurasi platform terbaru tersedia.
class AppMonitoring {
  AppMonitoring._();

  /// Mengaktifkan penangkap galat global Flutter dan platform ke Crashlytics.
  static Future<void> initializeErrorHandlers() async {
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
      !kDebugMode,
    );

    FlutterError.onError = (errorDetails) {
      FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  /// Mencatat event analitik saat penguji beta mengirim masukan.
  static Future<void> logBetaFeedbackSent({String category = 'umum'}) async {
    await FirebaseAnalytics.instance.logEvent(
      name: 'beta_feedback_sent',
      parameters: {'category': category},
    );
  }

  /// Mengirim laporan galat nonfatal sebagai simulasi pemantauan Crashlytics.
  static Future<void> recordTestNonFatal() async {
    await FirebaseCrashlytics.instance.recordError(
      Exception('Uji nonfatal error dari fitur beta'),
      StackTrace.current,
      reason: 'Simulasi nonfatal error Minggu 14',
      fatal: false,
    );
  }

  /// Memicu crash uji paksa untuk memverifikasi pelaporan fatal di Crashlytics.
  static void forceTestCrash() {
    FirebaseCrashlytics.instance.crash();
  }
}

