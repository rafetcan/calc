import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/calculation_history.dart';

class HistoryService extends ChangeNotifier {
  final SharedPreferences _prefs;
  static const _historyKey = 'calculator_history';
  List<CalculationHistory> _history = [];

  HistoryService(this._prefs) {
    _loadHistory();
  }

  List<CalculationHistory> getHistory() => List.unmodifiable(_history);

  Future<void> addToHistory(CalculationHistory item) async {
    // Geçmişten geri çağrılıp aynen yeniden hesaplanan işlem ikinci satır
    // olmasın; yalnızca en üstteki kaydın zamanı yenilenir.
    if (_history.isNotEmpty &&
        _history.first.expression == item.expression &&
        _history.first.result == item.result) {
      _history.removeAt(0);
    }
    _history.insert(0, item);
    if (_history.length > 100) {
      _history = _history.take(100).toList();
    }
    await _saveHistory();
    notifyListeners();
  }

  Future<void> removeFromHistory(CalculationHistory item) async {
    _history.remove(item);
    await _saveHistory();
    notifyListeners();
  }

  Future<void> clearHistory() async {
    _history.clear();
    await _saveHistory();
    notifyListeners();
  }

  void _loadHistory() {
    final historyJson = _prefs.getStringList(_historyKey) ?? [];
    _history = [];
    for (final item in historyJson) {
      try {
        _history.add(CalculationHistory.fromJson(jsonDecode(item)));
      } catch (_) {
        // Bozuk kayıt atlanır; uygulamanın açılmasını engellemesin.
      }
    }
    notifyListeners();
  }

  Future<void> _saveHistory() async {
    final historyJson =
        _history.map((item) => jsonEncode(item.toJson())).toList();
    await _prefs.setStringList(_historyKey, historyJson);
  }
}
