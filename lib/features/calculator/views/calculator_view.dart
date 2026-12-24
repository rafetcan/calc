import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/expression_evaluator.dart';
import '../services/number_display.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../core/services/theme_service.dart';
import '../../../core/theme/color_themes.dart';
import '../../themes/views/color_theme_dialogs.dart';
import '../services/history_service.dart';
import '../models/calculation_history.dart';
import 'history_view.dart';
import '../../feedback/services/feedback_service.dart';
import '../../feedback/views/feedback_dialog.dart';
import '../../support/views/support_dialog.dart';
import '../../support/services/ad_service.dart';
import '../../support/services/support_state_service.dart';
import '../../promo/services/promo_service.dart';
import '../../promo/views/promo_thanks_dialog.dart';
import '../../poll/services/poll_service.dart';
import '../../poll/views/poll_card.dart';
import '../../../core/services/key_vibration_service.dart';
import '../../../core/di/locator.dart';

class CalculatorView extends StatefulWidget {
  const CalculatorView({super.key, this.route});

  /// Uygulama kısayolundan gelen adres (`calc://history` gibi). İşlenince
  /// `null` yapılır; uygulama açıkken gelen kısayol da buradan bildirilir.
  final ValueNotifier<String?>? route;

  @override
  State<CalculatorView> createState() => _CalculatorViewState();
}

class _CalculatorViewState extends State<CalculatorView> {
  static const double _displayMaxFontSize = 48;
  static const double _displayMinFontSize = 28;
  static const double _secondaryMaxFontSize = 24;
  static const double _secondaryMinFontSize = 16;
  static const double _secondaryLineHeight = 36;

  /// Sadece gösterge metnini günceller; tüm `Scaffold`/`AppBar`/tuş ızgarasını
  /// her basışta yeniden kurmaz — giriş gecikmesini ve kare düşmesini azaltır.
  final ValueNotifier<_Display> _displayNotifier =
      ValueNotifier<_Display>(const _Display(main: '0'));

  /// İç ifade: `+ - * /`, ondalık ayracı `.`. Ekrana [_numbers] ile çevrilir.
  String _expression = '';

  /// `=` sonrası: ekranda sonuç var, [_expression] sonucu tutar.
  bool _resultShown = false;
  bool _isSupportDialogOpen = false;
  bool _isAdLoading = false;

  /// AB gibi yerlerde reklam onayı verilmişse menüde onayı değiştirme
  /// seçeneği gösterilir (UMP kuralı).
  bool _adPrivacyRequired = false;

  static final Uri _privacyPolicyUri =
      Uri.https('akidesoft.com', '/calc/privacy-policy.html');

  /// Ondalık/binlik ayracı cihazın bölgesine göre.
  final NumberDisplay _numbers = NumberDisplay.device();

  bool _isNumberOrDot(String value) => RegExp(r'^[0-9.]$').hasMatch(value);

  @override
  void initState() {
    super.initState();
    _refreshAdPrivacy();
    widget.route?.addListener(_onRoute);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onRoute());
  }

  /// Yalnızca bilinen kısayollar açılır; başka her adres yok sayılır.
  void _onRoute() {
    final route = widget.route?.value;
    if (route == null || !mounted) return;
    widget.route!.value = null;
    final open = switch (route) {
      'calc://history' => _openHistory,
      'calc://feedback' => _openFeedback,
      _ => null,
    };
    if (open == null) return;
    // Açık pencerelerin üstüne binmesin.
    Navigator.of(context).popUntil((r) => r.isFirst);
    open();
  }

  Future<void> _openHistory() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HistoryView(
          historyService: context.read<HistoryService>(),
        ),
      ),
    );
    if (!mounted) return;
    if (result != null && result is CalculationHistory) {
      _expression = result.expression;
      _resultShown = false;
      _showTyping();
    }
  }

  Future<void> _openFeedback() => showDialog<void>(
        context: context,
        builder: (context) => FeedbackDialog(
          feedbackService: context.read<FeedbackService>(),
        ),
      );

  Future<void> _refreshAdPrivacy() async {
    if (!getIt.isRegistered<AdService>()) return;
    final required = await getIt.get<AdService>().privacyOptionsRequired();
    if (mounted && required != _adPrivacyRequired) {
      setState(() => _adPrivacyRequired = required);
    }
  }

  @override
  void dispose() {
    widget.route?.removeListener(_onRoute);
    _displayNotifier.dispose();
    super.dispose();
  }

  Future<void> _openSupportDialog() async {
    setState(() => _isSupportDialogOpen = true);
    await showDialog(
      context: context,
      builder: (context) => SupportDialog(
        onSupportSuccess: () => setState(() {}),
      ),
    );
    if (mounted) setState(() => _isSupportDialogOpen = false);
  }

  /// Kalp: sıradaki kilitli temayı teklif eder; hepsi açıksa tema listesini
  /// açar. AdMob kuralı: reklam yalnızca kullanıcı ödülü görüp kabul edince
  /// gösterilir.
  Future<void> _onHeartPressed() async {
    if (_isAdLoading) return;
    final next = context.read<ThemeService>().nextLockedColorTheme;
    if (next == null) {
      await _openColorThemes();
    } else {
      await _offerColorTheme(next);
    }
  }

  Future<void> _openColorThemes() async {
    final themeService = context.read<ThemeService>();
    final option = await showDialog<ColorThemeOption>(
      context: context,
      builder: (_) => ColorThemePickerDialog(themeService: themeService),
    );
    if (option == null || !mounted) return;
    if (themeService.isUnlocked(option)) {
      await themeService.selectColorTheme(option);
    } else {
      await _offerColorTheme(option);
    }
  }

  Future<void> _offerColorTheme(ColorThemeOption option) async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (_) => ColorThemeOfferDialog(option: option),
    );
    if (accepted == true && mounted) await _watchAdForTheme(option);
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  /// Reklam kabul edilince yüklenir; bu sırada kalp yerine yükleniyor
  /// göstergesi çıkar. Ödül, reklam kapanmasını beklemeden verilir.
  Future<void> _watchAdForTheme(ColorThemeOption option) async {
    if (_isAdLoading) return;
    final themeService = context.read<ThemeService>();
    final adService = getIt.get<AdService>();

    if (!adService.isReady) {
      setState(() => _isAdLoading = true);
      // Süre sınırı AdService'te: onay formunu okuyan kullanıcı acele
      // ettirilmez, yalnızca reklamın yüklenmesi sınırlanır.
      final loaded = await adService.loadRewardedAd();
      _refreshAdPrivacy();
      if (!mounted) return;
      setState(() => _isAdLoading = false);
      if (!loaded) {
        _showMessage('support.ad_error'.tr());
        return;
      }
    }

    var rewarded = false;
    await adService.showRewardedAd(
      onRewarded: () {
        rewarded = true;
        themeService.unlockColorTheme(option);
      },
      onError: (_) => _showMessage('support.ad_error'.tr()),
      onDismissed: () {
        if (rewarded) {
          _showThemeUnlocked(option);
        } else {
          _showMessage('themes.not_completed'.tr());
        }
      },
    );
  }

  PromoService? get _promo =>
      getIt.isRegistered<PromoService>() ? getIt.get<PromoService>() : null;

  PollService? get _poll =>
      getIt.isRegistered<PollService>() ? getIt.get<PollService>() : null;

  KeyVibrationService? get _vibration =>
      getIt.isRegistered<KeyVibrationService>()
          ? getIt.get<KeyVibrationService>()
          : null;

  /// Reklam kapandıktan sonra ödülü bildirir: etkin tanıtım varsa kart, yoksa
  /// kısa mesaj.
  void _showThemeUnlocked(ColorThemeOption option) {
    if (!mounted) return;
    final title =
        'themes.unlocked'.tr(namedArgs: {'name': option.nameKey.tr()});
    final promo = _promo;
    if (promo != null && promo.shouldShowAfterAd) {
      promo.markAfterAdShown();
      showDialog<void>(
        context: context,
        builder: (context) =>
            PromoThanksDialog(promoService: promo, title: title),
      );
      return;
    }
    _showMessage(title);
  }

  void _onButtonPressed(String value) {
    if (value == 'C') {
      _expression = '';
      _resultShown = false;
      _showTyping();
      return;
    }

    if (_resultShown) {
      if (value == '=') return;
      _resultShown = false;
      if (value == '⌫') {
        _expression = '';
        _showTyping();
        return;
      }
      // Rakam, nokta, √ ve π yeni hesap başlatır; operatör sonuçtan devam eder.
      if (_isNumberOrDot(value) || value == '√' || value == 'π') {
        _expression = '';
      } else if (_expression.startsWith('-') && _isPowerKey(value)) {
        // Sonuç -3 iken x²: (-3)² = 9 olmalı, -3² = -9 değil.
        _expression = '($_expression)';
      }
    }

    if (value == '=') {
      _onEquals();
      return;
    }

    if (value == '⌫') {
      if (_expression.isNotEmpty) {
        // "⁻¹" tek tuşla yazılır, tek tuşla silinir.
        final length = _expression.endsWith('⁻¹') ? 2 : 1;
        _expression = _expression.substring(0, _expression.length - length);
      }
      _showTyping();
      return;
    }

    final last = _expression.isEmpty ? '' : _expression[_expression.length - 1];

    if (value == '%' || value == '²' || value == '⁻¹') {
      if (!_endsWithValue(_expression)) return;
    } else if (value == '.') {
      final segment = _currentNumberSegment(_expression);
      if (segment.contains('.')) return; // aynı sayıda ikinci nokta olmaz
      if (segment.isEmpty) {
        _expression += '0.';
        _showTyping();
        return;
      }
    } else if (_isDigit(value)) {
      if (_currentNumberSegment(_expression) == '0') {
        // Baştaki sıfır yığılmasın: "0" + "7" -> "7"
        _expression = _expression.substring(0, _expression.length - 1);
      }
    } else if (value == '+' || value == '*' || value == '/' || value == '^') {
      // Art arda operatör: sonuncusu geçerli olur ("5+×" -> "5×").
      var base = _expression;
      while (base.isNotEmpty && _isOperator(base[base.length - 1])) {
        base = base.substring(0, base.length - 1);
      }
      if (base.isEmpty || base.endsWith('(')) {
        // Başta ya da "(" sonrasında bu operatörler anlamsız.
        _expression = base;
        _showTyping();
        return;
      }
      _expression = base;
    } else if (value == '-') {
      if (last == '√') return; // negatif sayının karekökü yok
      // "5+-" yerine "5-"; "5×-" negatif sayı için kalır.
      if (last == '+' || last == '-') {
        _expression = _expression.substring(0, _expression.length - 1);
      }
    } else if (value == ')') {
      final open = '('.allMatches(_expression).length -
          ')'.allMatches(_expression).length;
      if (open <= 0 || last == '(' || _isOperator(last)) return;
    }

    _expression += value;
    _showTyping();
  }

  void _onEquals() {
    final completed = ExpressionEvaluator.complete(_expression);
    if (completed.isEmpty) return;
    final shown = _numbers.expression(completed);
    try {
      final result = ExpressionEvaluator.evaluate(completed);
      final resultStr = ExpressionEvaluator.resultToString(result);
      _expression = resultStr;
      _resultShown = true;
      _displayNotifier.value = _Display(
        main: _numbers.number(resultStr),
        secondary: shown,
        isResult: true,
      );

      if (completed != resultStr) {
        final historyItem = CalculationHistory(
          expression: completed,
          result: resultStr,
          timestamp: DateTime.now(),
        );
        // SharedPreferences I/O ve notifyListeners bir sonraki karede çalışsın;
        // ekran güncellemesi önce çizilsin.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          context.read<HistoryService>().addToHistory(historyItem);
          _poll?.onResult();
        });
      }
    } catch (_) {
      _expression = '';
      _resultShown = true;
      _displayNotifier.value = _Display(
        main: 'calculator.error'.tr(),
        secondary: shown,
        isResult: true,
      );
    }
  }

  /// Yazılan ifadeyi ve hesaplanabiliyorsa canlı sonucu gösterir.
  void _showTyping() {
    _displayNotifier.value = _Display(
      main: _numbers.expression(_expression),
      secondary: _preview(),
      isResult: false,
    );
  }

  /// İfade bir işlem içeriyorsa o anki sonucu döndürür; yoksa boş.
  String _preview() {
    final value = _previewValue();
    return value.isEmpty ? '' : _numbers.number(value);
  }

  /// [_preview]'ün iç biçimdeki (ayraçsız) hali.
  String _previewValue() {
    final completed = ExpressionEvaluator.complete(_expression);
    final body = completed.startsWith('-') ? completed.substring(1) : completed;
    if (!RegExp(r'[+\-*/%(^√π²⁻]').hasMatch(body)) return '';
    try {
      return ExpressionEvaluator.resultToString(
          ExpressionEvaluator.evaluate(completed));
    } catch (_) {
      return '';
    }
  }

  /// Ekrana uzun basınca sonuç (yazarken canlı sonuç ya da yazılan sayı)
  /// başka uygulamaya yapıştırılabilsin diye binlik ayracı olmadan kopyalanır.
  void _copyResult() {
    var value = _resultShown ? _expression : _previewValue();
    if (value.isEmpty && RegExp(r'^-?[0-9.]+$').hasMatch(_expression)) {
      value = _expression;
    }
    if (value.isEmpty) return;
    Clipboard.setData(ClipboardData(text: _numbers.plain(value)));
    _showMessage('common.copied'.tr());
  }

  /// `%`, `²` ve `⁻¹` yalnızca tamamlanmış bir değerin sonuna eklenebilir.
  bool _endsWithValue(String expr) {
    if (expr.isEmpty) return false;
    final last = expr[expr.length - 1];
    return _isDigit(last) || ')%π²¹'.contains(last);
  }

  bool _isPowerKey(String value) =>
      value == '^' || value == '²' || value == '⁻¹';

  /// Girişte biten sayı parçası (son rakam/nokta dizisi).
  String _currentNumberSegment(String expr) {
    final match = RegExp(r'[0-9.]*$').firstMatch(expr);
    return match?.group(0) ?? '';
  }

  bool _isDigit(String char) {
    return char.codeUnitAt(0) >= 48 && char.codeUnitAt(0) <= 57;
  }

  /// Ardından bir değer bekleyen işaretler.
  bool _isOperator(String char) => char.isNotEmpty && '+-*/^√'.contains(char);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('app.title'.tr()),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'app.history'.tr(),
            onPressed: _openHistory,
          ),
          Builder(
            builder: (context) {
              final hasSupported =
                  context.read<SupportStateService>().hasSupported;
              return IconButton(
                icon: _isAdLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        Icons.favorite,
                        color: (_isSupportDialogOpen || hasSupported)
                            ? Colors.red
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                tooltip: 'themes.title'.tr(),
                onPressed: _onHeartPressed,
              );
            },
          ),
          PopupMenuButton<String>(
            icon: ListenableBuilder(
              listenable: _promo ?? _displayNotifier,
              builder: (context, _) => Badge(
                isLabelVisible: _promo?.showMenuDot ?? false,
                smallSize: 8,
                child: const Icon(Icons.menu),
              ),
            ),
            tooltip: 'app.settings'.tr(),
            onOpened: () => _promo?.markMenuSeen(),
            onSelected: (value) {
              if (value == 'promo') {
                _promo?.open('menu');
              } else if (value == 'theme') {
                context.read<ThemeService>().toggleTheme();
              } else if (value == 'vibration') {
                _vibration?.toggle();
              } else if (value == 'color_themes') {
                _openColorThemes();
              } else if (value == 'support') {
                _openSupportDialog();
              } else if (value == 'privacy') {
                launchUrl(_privacyPolicyUri,
                    mode: LaunchMode.externalApplication);
              } else if (value == 'ad_privacy') {
                getIt.get<AdService>().showPrivacyOptions();
              } else if (value == 'feedback') {
                _openFeedback();
              }
            },
            itemBuilder: (context) => [
              if (_promo?.campaign != null)
                PopupMenuItem<String>(
                  value: 'promo',
                  child: Row(
                    children: [
                      Icon(
                        Icons.new_releases_outlined,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Text(
                          _promo!.campaign!.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              PopupMenuItem<String>(
                value: 'theme',
                child: Consumer<ThemeService>(
                  builder: (context, themeService, _) => Row(
                    children: [
                      Icon(
                        themeService.isDarkMode
                            ? Icons.light_mode
                            : Icons.dark_mode,
                      ),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Text(
                          themeService.isDarkMode
                              ? 'theme.light'.tr()
                              : 'theme.dark'.tr(),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              PopupMenuItem<String>(
                value: 'color_themes',
                child: Row(
                  children: [
                    const Icon(Icons.palette_outlined),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        'themes.title'.tr(),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              if (_vibration != null)
                PopupMenuItem<String>(
                  value: 'vibration',
                  // Ekran okuyucu açık/kapalı durumunu söylesin.
                  child: Semantics(
                    toggled: _vibration!.enabled,
                    child: Row(
                      children: [
                        const Icon(Icons.vibration),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'settings.vibration'.tr(),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Icon(_vibration!.enabled
                            ? Icons.check_box
                            : Icons.check_box_outline_blank),
                      ],
                    ),
                  ),
                ),
              PopupMenuItem<String>(
                value: 'feedback',
                child: Row(
                  children: [
                    Icon(
                      Icons.feedback_outlined,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        'feedback.title'.tr(),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'support',
                child: Row(
                  children: [
                    const Icon(Icons.favorite_border),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        'support.akidesoft_apps'.tr(),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'privacy',
                child: Row(
                  children: [
                    const Icon(Icons.privacy_tip_outlined),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        'common.privacy'.tr(),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              if (_adPrivacyRequired)
                PopupMenuItem<String>(
                  value: 'ad_privacy',
                  child: Row(
                    children: [
                      const Icon(Icons.manage_accounts_outlined),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Text(
                          'common.ad_privacy'.tr(),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Stack(
          children: [
            // Rakamlar ve tuş takımı sağdan sola dillerde de soldan sağadır.
            Directionality(
              textDirection: ui.TextDirection.ltr,
              child: _buildCalculator(),
            ),
            // Üstte durur; tuşların yerini kaydırmaz.
            if (_poll != null)
              Align(
                alignment: Alignment.topCenter,
                child: PollCard(pollService: _poll!),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalculator() {
    // Yatayda ekran alçak; tuşlara daha çok yer kalsın.
    final landscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    return Column(
      children: [
        // Ekran
        Expanded(
          flex: landscape ? 28 : 37,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: 24,
              vertical: landscape ? 8 : 24,
            ),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onLongPress: _copyResult,
              child: ValueListenableBuilder<_Display>(
                valueListenable: _displayNotifier,
                builder: (context, display, _) {
                  final colors = Theme.of(context).colorScheme;
                  // Esnek: alçak ekranda (yatay, büyük yazı) yüksekliğe sığana dek küçülür.
                  final main = Flexible(
                    child: _FitText(
                      display.main,
                      textKey: const Key('display'),
                      maxFontSize: _displayMaxFontSize,
                      minFontSize: _displayMinFontSize,
                      fontWeight: FontWeight.bold,
                      color: colors.onSurface,
                    ),
                  );
                  // Yazarken altta canlı sonuç, "=" sonrası üstte işlem.
                  // Boşken de yer tutar; ana satır zıplamasın.
                  final secondary = SizedBox(
                    height: _secondaryLineHeight,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: _FitText(
                        display.secondary,
                        textKey: const Key('display_secondary'),
                        maxFontSize: _secondaryMaxFontSize,
                        minFontSize: _secondaryMinFontSize,
                        fontWeight: FontWeight.w500,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  );
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: display.isResult
                        ? [secondary, main]
                        : [main, secondary],
                  );
                },
              ),
            ),
          ),
        ),
        // Butonlar
        Expanded(
          flex: landscape ? 72 : 63,
          child: Container(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                Expanded(
                  flex: 7,
                  child: Row(
                    children: [
                      _buildButton('√', compact: true),
                      _buildButton('²', label: 'x²', compact: true),
                      _buildButton('^', label: 'xʸ', compact: true),
                      _buildButton('⁻¹', label: '1/x', compact: true),
                      _buildButton('π', compact: true),
                    ],
                  ),
                ),
                Expanded(
                  flex: 10,
                  child: Row(
                    children: [
                      _buildButton('C', isOperator: true),
                      _buildButton('(', isOperator: true),
                      _buildButton(')', isOperator: true),
                      _buildButton('%', isOperator: true),
                      _buildButton('/', isOperator: true),
                    ],
                  ),
                ),
                Expanded(
                  flex: 10,
                  child: Row(
                    children: [
                      _buildButton('7'),
                      _buildButton('8'),
                      _buildButton('9'),
                      _buildButton('*', isOperator: true),
                    ],
                  ),
                ),
                Expanded(
                  flex: 10,
                  child: Row(
                    children: [
                      _buildButton('4'),
                      _buildButton('5'),
                      _buildButton('6'),
                      _buildButton('-', isOperator: true),
                    ],
                  ),
                ),
                Expanded(
                  flex: 10,
                  child: Row(
                    children: [
                      _buildButton('1'),
                      _buildButton('2'),
                      _buildButton('3'),
                      _buildButton('+', isOperator: true),
                    ],
                  ),
                ),
                Expanded(
                  flex: 10,
                  child: Row(
                    children: [
                      _buildButton('⌫', isOperator: true),
                      _buildButton('0'),
                      _buildButton('.'),
                      _buildButton('=', isOperator: true, isEquals: true),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  bool _isNumberButton(String text) {
    return RegExp(r'^[0-9.]$').hasMatch(text);
  }

  Widget _buildButton(
    String text, {
    bool isOperator = false,
    bool isEquals = false,
    String? label,
    bool compact = false,
  }) {
    final isNumber = _isNumberButton(text);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    // Yatayda tuşlar alçak: boşluk azalır, yazı daha büyük kalır.
    final tight = MediaQuery.orientationOf(context) == Orientation.landscape;

    return Expanded(
      child: Padding(
        padding: EdgeInsets.all(tight ? 2 : 4),
        child: Material(
          color: isEquals
              ? colorScheme.primary
              : isOperator
                  ? colorScheme.secondaryContainer
                  : isNumber
                      ? (isDark
                          ? colorScheme.surfaceContainerHigh
                          : colorScheme.surface)
                      : colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
          elevation: isNumber ? 2 : 0,
          shadowColor: isNumber
              ? (isDark ? Colors.black54 : Colors.black.withOpacity(0.08))
              : Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              _vibration?.onKey();
              _onButtonPressed(text);
            },
            splashColor:
                isNumber ? colorScheme.primary.withOpacity(0.12) : null,
            highlightColor:
                isNumber ? colorScheme.primary.withOpacity(0.06) : null,
            child: SizedBox.expand(
              child: Container(
                alignment: Alignment.center,
                decoration: isNumber
                    ? BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isDark
                              ? colorScheme.outline.withOpacity(0.2)
                              : colorScheme.outline.withOpacity(0.08),
                          width: 1,
                        ),
                      )
                    : null,
                // Yatay ekran ya da büyük yazıda tuşa sığana dek küçülür.
                padding: EdgeInsets.all(tight ? 0 : 4),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label ?? _numbers.symbol(text),
                    style: TextStyle(
                      fontSize: compact
                          ? (text == '√' ? 26 : 20)
                          : (isNumber ? 26 : 28),
                      fontWeight: isNumber ? FontWeight.w600 : FontWeight.w500,
                      letterSpacing: isNumber ? 0.5 : 0,
                      color: isEquals
                          ? colorScheme.onPrimary
                          : isOperator
                              ? colorScheme.onSecondaryContainer
                              : colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ekranın o anki içeriği.
class _Display {
  const _Display({
    required this.main,
    this.secondary = '',
    this.isResult = false,
  });

  /// Büyük satır: yazarken ifade, `=` sonrası sonuç.
  final String main;

  /// Küçük satır: yazarken canlı sonuç, `=` sonrası ifade.
  final String secondary;

  final bool isResult;
}

/// Tek satırlık metin: sığana kadar küçülür ([minFontSize]'a dek), o boyutta da
/// sığmıyorsa yatay kaydırılır.
class _FitText extends StatelessWidget {
  const _FitText(
    this.text, {
    required this.textKey,
    required this.maxFontSize,
    required this.minFontSize,
    required this.fontWeight,
    required this.color,
  });

  final String text;
  final Key textKey;
  final double maxFontSize;
  final double minFontSize;
  final FontWeight fontWeight;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final style = TextStyle(
          fontSize: maxFontSize,
          fontWeight: fontWeight,
          color: color,
        );
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: ui.TextDirection.ltr,
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout();
        final textWidth = painter.width;
        final textHeight = painter.height;
        painter.dispose();
        var fontSize = maxFontSize;
        if (textWidth > constraints.maxWidth) {
          // %1 pay: yuvarlama yüzünden taşmasın.
          fontSize = (maxFontSize * constraints.maxWidth / textWidth * 0.99)
              .clamp(minFontSize, maxFontSize);
        }
        // Büyük sistem yazısında satır yüksekliğine de sığsın (alttan
        // kırpılmasın); bunun için en küçük boyutun altına da inebilir.
        if (constraints.hasBoundedHeight &&
            textHeight > constraints.maxHeight) {
          final byHeight =
              maxFontSize * constraints.maxHeight / textHeight * 0.99;
          if (byHeight < fontSize) fontSize = byHeight;
        }
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          reverse: true,
          child: Text(
            text,
            key: textKey,
            maxLines: 1,
            style: style.copyWith(fontSize: fontSize),
            textAlign: TextAlign.end,
          ),
        );
      },
    );
  }
}
