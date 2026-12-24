import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PollOption {
  const PollOption(this.id, this._labels);

  final String id;
  final Map<String, String> _labels;

  /// Uygulama dilindeki metin; yoksa İngilizce. [language] `tr` ya da
  /// `zh-Hant` gibidir; Geleneksel Çince yoksa Basitleştirilmiş gösterilir.
  String label(String language) =>
      _labels[language] ??
      _labels[language.split('-').first] ??
      _labels['en']!;
}

/// Uzaktan (Remote Config `calc_poll`) gelen aylık soru:
/// `{"id":"2027-01","options":[{"id":"vat","en":"VAT","tr":"KDV"}, ...]}`
class Poll {
  const Poll({required this.id, required this.options});

  final String id;
  final List<PollOption> options;

  static final _idPattern = RegExp(r'^[a-zA-Z0-9_-]{1,30}$');

  /// Boş ya da hatalı değerde `null` döner; soru hiç görünmez.
  static Poll? fromJson(String source) {
    if (source.trim().isEmpty) return null;
    try {
      final map = jsonDecode(source) as Map<String, dynamic>;
      final id = map['id'] as String;
      final options = [
        for (final raw in (map['options'] as List).cast<Map<String, dynamic>>())
          PollOption(raw['id'] as String, {
            for (final e in raw.entries)
              if (e.key != 'id' && (e.value as String).trim().isNotEmpty)
                e.key: e.value as String,
          }),
      ];
      final valid = _idPattern.hasMatch(id) &&
          options.length >= 2 &&
          options.length <= 5 &&
          options.every(
              (o) => _idPattern.hasMatch(o.id) && o._labels.containsKey('en'));
      return valid ? Poll(id: id, options: options) : null;
    } catch (e) {
      debugPrint('Poll config invalid: $e');
      return null;
    }
  }
}

typedef PollFetcher = Future<Poll?> Function();
typedef PollSubmitter = Future<void> Function(String message);

/// Aylık sorunun kime ve ne zaman gösterileceğini yönetir.
class PollService extends ChangeNotifier {
  static const minInterval = Duration(days: 30);

  /// Yeni kullanıcıya sorulmaz: ilk kullanımdan bu yana en az bu kadar süre
  /// geçmiş ve uygulama en az [minActiveDays] ayrı günde açılmış olmalı.
  static const minAge = Duration(days: 7);
  static const minActiveDays = 3;

  /// Art arda bu kadar soru yanıtsız kalırsa bir daha sorulmaz.
  static const maxUnanswered = 2;

  static const maxTextLength = 300;

  static const _firstUseKey = 'poll_first_use';
  static const _lastDayKey = 'poll_last_active_day';
  static const _activeDaysKey = 'poll_active_days';
  static const _lastShownKey = 'poll_last_shown';
  static const _lastIdKey = 'poll_last_id';
  static const _unansweredKey = 'poll_unanswered';

  final SharedPreferences _prefs;
  final PollFetcher _fetch;
  final PollSubmitter _submit;
  final DateTime Function() _now;

  Poll? _poll;
  bool _visible = false;

  PollService(
    this._prefs, {
    required PollFetcher fetch,
    required PollSubmitter submit,
    DateTime Function()? now,
  })  : _fetch = fetch,
        _submit = submit,
        _now = now ?? DateTime.now;

  /// Kart ekrandayken soru, değilse `null`.
  Poll? get visiblePoll => _visible ? _poll : null;

  Future<void> load() async {
    try {
      _poll = await _fetch();
    } catch (e) {
      debugPrint('Poll load failed: $e');
    }
  }

  /// Her açılışta çağrılır; kullanılan gün sayısını tutar.
  Future<void> recordUse() async {
    final now = _now();
    final day = '${now.year}-${now.month}-${now.day}';
    if (_prefs.getString(_lastDayKey) == day) return;
    if (!_prefs.containsKey(_firstUseKey)) {
      await _prefs.setInt(_firstUseKey, now.millisecondsSinceEpoch);
    }
    await _prefs.setString(_lastDayKey, day);
    await _prefs.setInt(
        _activeDaysKey, (_prefs.getInt(_activeDaysKey) ?? 0) + 1);
  }

  bool _olderThan(String key, Duration duration) {
    final ms = _prefs.getInt(key);
    if (ms == null) return false;
    return _now().difference(DateTime.fromMillisecondsSinceEpoch(ms)) >=
        duration;
  }

  bool get _shouldAsk =>
      _poll != null &&
      _prefs.getString(_lastIdKey) != _poll!.id &&
      _olderThan(_firstUseKey, minAge) &&
      (_prefs.getInt(_activeDaysKey) ?? 0) >= minActiveDays &&
      (_prefs.getInt(_unansweredKey) ?? 0) < maxUnanswered &&
      (!_prefs.containsKey(_lastShownKey) ||
          _olderThan(_lastShownKey, minInterval));

  /// Kullanıcı bir sonuç aldı: uygunsa kart gösterilir. Gösterildiği an
  /// "yanıtsız" sayılır, yanıt gelince sıfırlanır.
  void onResult() {
    if (_visible || !_shouldAsk) return;
    _visible = true;
    _prefs.setInt(_lastShownKey, _now().millisecondsSinceEpoch);
    _prefs.setString(_lastIdKey, _poll!.id);
    _prefs.setInt(_unansweredKey, (_prefs.getInt(_unansweredKey) ?? 0) + 1);
    notifyListeners();
  }

  void dismiss() {
    if (!_visible) return;
    _visible = false;
    notifyListeners();
  }

  /// Yanıtı gönderir. Ağ beklenmez: Firestore çevrimdışıyken sıraya alır.
  void answer({String? optionId, String? text}) {
    final poll = visiblePoll;
    if (poll == null) return;
    final value = optionId ?? 'other: ${text!.trim()}';
    _prefs.setInt(_unansweredKey, 0);
    dismiss();
    _submit('[anket ${poll.id}] $value')
        .catchError((Object e) => debugPrint('Poll submit failed: $e'));
  }
}
