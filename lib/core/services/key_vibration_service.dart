import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tuşa basınca kısa titreşim. Varsayılan kapalıdır, menüden açılır.
class KeyVibrationService extends ChangeNotifier {
  static const _key = 'key_vibration';
  final SharedPreferences _prefs;

  KeyVibrationService(this._prefs);

  bool get enabled => _prefs.getBool(_key) ?? false;

  Future<void> toggle() async {
    await _prefs.setBool(_key, !enabled);
    onKey(); // açınca nasıl hissettirdiği hemen anlaşılsın
    notifyListeners();
  }

  void onKey() {
    if (enabled) HapticFeedback.lightImpact();
  }
}
