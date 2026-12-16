import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_localization/easy_localization.dart';
import 'core/services/theme_service.dart';
import 'core/services/firebase_service.dart';
import 'core/theme/app_theme.dart';
import 'features/calculator/viewmodels/calculator_viewmodel.dart';
import 'features/calculator/views/calculator_view.dart';
import 'features/calculator/services/history_service.dart';
import 'features/calculator/views/history_view.dart';
import 'features/feedback/services/feedback_service.dart';
import 'features/feedback/views/feedback_dialog.dart';
import 'core/di/locator.dart';
import 'features/support/services/support_state_service.dart';
import 'features/promo/services/promo_service.dart';
import 'features/promo/services/promo_remote_config.dart';
import 'features/poll/services/poll_service.dart';
import 'features/poll/services/poll_remote_config.dart';
import 'core/services/key_vibration_service.dart';

void main() async {
  // Release'de hata ayıklama kayıtları logcat'e yazılmaz.
  if (kReleaseMode) debugPrint = (String? message, {int? wrapWidth}) {};
  WidgetsFlutterBinding.ensureInitialized();
  // Açılışta yalnızca ilk ekran için gerekenler beklenir. Reklam altyapısı
  // kalbe basılınca başlatılır (AdService).
  final results = await Future.wait([
    FirebaseService.initialize(),
    EasyLocalization.ensureInitialized(),
    SharedPreferences.getInstance(),
  ]);
  setupLocator();

  final prefs = results[2] as SharedPreferences;
  final historyService = HistoryService(prefs);
  final supportStateService = SupportStateService(prefs);

  // Tanıtım ayarı arka planda okunur; açılışı bekletmez. Firebase projesinde
  // Analytics kapalı olduğundan olay kaydedilmez; ölçüm Play referrer'ı ile.
  final promoService = PromoService(
    prefs,
    fetch: fetchPromoFromRemoteConfig,
  );
  getIt.registerSingleton<PromoService>(promoService);

  // Aylık soru: yanıt geri bildirim koleksiyonuna etiketli yazılır.
  final pollService = PollService(
    prefs,
    fetch: fetchPollFromRemoteConfig,
    submit: (message) async {
      if (pollTestMode) return debugPrint('Poll (test): $message');
      await getIt
          .get<FeedbackService>()
          .submitFeedback(type: 'other', message: message);
    },
  )..recordUse();
  getIt.registerSingleton<PollService>(pollService);
  getIt.registerSingleton<KeyVibrationService>(KeyVibrationService(prefs));

  promoService.load().then((_) => pollService.load());

  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('en'),
        Locale('tr'),
        Locale('zh'),
        Locale('es'),
        Locale('hi'),
      ],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider<HistoryService>.value(
            value: historyService,
          ),
          Provider<FeedbackService>(
            create: (_) => FeedbackService(),
          ),
          ChangeNotifierProvider<ThemeService>(
            create: (_) => ThemeService(prefs),
          ),
          Provider<SupportStateService>.value(
            value: supportStateService,
          ),
          ChangeNotifierProvider<CalculatorViewModel>(
            create: (context) => CalculatorViewModel(
              context.read<HistoryService>(),
            ),
          ),
        ],
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  static const MethodChannel _channel =
      MethodChannel('com.akidesoft.calc/deeplink');

  @override
  void initState() {
    super.initState();
    _getInitialRoute();
  }

  Future<void> _getInitialRoute() async {
    try {
      final String? route = await _channel.invokeMethod('getInitialRoute');
      if (route != null && mounted) {
        // Wait for the first frame to ensure context is available
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _navigateToRoute(route);
          }
        });
      }
    } catch (e) {
      // Handle error silently
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeService>(
      builder: (context, themeService, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'app.title'.tr(),
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          theme: AppTheme.light(themeService.colorTheme),
          darkTheme: AppTheme.dark(themeService.colorTheme),
          themeMode: themeService.themeMode,
          home: const CalculatorView(),
        );
      },
    );
  }

  void _navigateToRoute(String route) {
    if (!mounted) return;
    final context = this.context;

    switch (route) {
      case 'calc://history':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => HistoryView(
              historyService: context.read<HistoryService>(),
            ),
          ),
        );
        break;
      case 'calc://feedback':
        showDialog(
          context: context,
          builder: (context) => FeedbackDialog(
            feedbackService: context.read<FeedbackService>(),
          ),
        );
        break;
      case 'calc://calculator':
      default:
        // Already on calculator view
        break;
    }
  }
}
