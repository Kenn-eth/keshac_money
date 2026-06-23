import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta/app/app.dart';
import 'package:moneta/core/config/env.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Initialises external services and runs the app inside a [ProviderScope].
///
/// Sentry wraps `runApp` so errors during startup and the first frame are
/// captured. OneSignal and Sentry are skipped when their keys are absent so a
/// fresh checkout boots with only Supabase configured.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabasePublishableKey,
  );

  final oneSignalAppId = Env.oneSignalAppId;
  if (oneSignalAppId.isNotEmpty) {
    await OneSignal.initialize(oneSignalAppId);
  }

  await SentryFlutter.init(
    (options) {
      options.dsn = Env.sentryDsn; // Empty DSN disables reporting.
      options.tracesSampleRate = 0.2;
    },
    appRunner: () => runApp(const ProviderScope(child: MonetaApp())),
  );
}
