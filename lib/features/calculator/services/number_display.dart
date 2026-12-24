import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// İç biçimdeki (ondalık `.`, ayraçsız) sayı ve ifadeleri ekranda gösterilecek
/// hale getirir. Ondalık ve binlik ayracı cihazın bölgesine göre seçilir:
/// tr_TR / es_ES `1.234,5`, en_US / es_MX `1,234.5`.
class NumberDisplay {
  const NumberDisplay({
    required this.decimal,
    required this.group,
    this.indianGrouping = false,
  });

  /// Ayraçlar birbirinden farklı olmak zorundadır.
  final String decimal;
  final String group;

  /// Hindistan ve Bangladeş'teki gibi: 12,34,567 (ilk üç, sonra ikişer hane).
  final bool indianGrouping;

  static const fallback = NumberDisplay(decimal: '.', group: ',');

  /// [localeTag] `tr_TR`, `es-MX`, `en` gibi bir yerel ayar etiketidir.
  factory NumberDisplay.forLocale(String localeTag) {
    try {
      final symbols =
          NumberFormat.decimalPattern(localeTag.replaceAll('-', '_')).symbols;
      // Yalnızca nokta/virgül ondalık ayracı desteklenir (ör. Arapça ayraç
      // tuş takımıyla uyuşmaz).
      final decimal = symbols.DECIMAL_SEP == ',' ? ',' : '.';
      var group = symbols.GROUP_SEP;
      // Tuş takımı 0-9 kullanır; bilinmeyen ayraç (ör. Arapça ٬) karışmasın.
      if (!const {'.', ',', ' ', '\u00A0', '\u202F', "'", '’'}
              .contains(group) ||
          group == decimal) {
        group = decimal == ',' ? '.' : ',';
      }
      return NumberDisplay(
        decimal: decimal,
        group: group,
        indianGrouping: symbols.DECIMAL_PATTERN.contains('#,##,##'),
      );
    } catch (_) {
      return fallback;
    }
  }

  /// Cihazın bölgesine göre (dil + ülke; uygulama dilinden bağımsız).
  factory NumberDisplay.device() => NumberDisplay.forLocale(
      WidgetsBinding.instance.platformDispatcher.locale.toLanguageTag());

  static bool _isDigit(String c) =>
      c.codeUnitAt(0) >= 48 && c.codeUnitAt(0) <= 57;

  /// Tuş ve işlem işaretlerinin ekrandaki karşılığı.
  String symbol(String char) {
    if (char == '*') return '×';
    if (char == '/') return '÷';
    if (char == '.') return decimal;
    return char;
  }

  /// Sayıyı yazıldığı gibi biçimlendirir: tamsayı kısmına binlik ayracı
  /// eklenir, ondalık ayracı değiştirilir. `double`'a çevrilmez; böylece
  /// "5.", "5.0" ve çok haneli sayılar kaybolmaz.
  String number(String number) {
    final isNegative = number.startsWith('-');
    final body = isNegative ? number.substring(1) : number;
    // Çok büyük/küçük sonuç: 1.5e+30 -> 1,5e+30
    if (RegExp(r'^[0-9.]+e[+-]?[0-9]+$').hasMatch(body)) {
      return number.replaceAll('.', decimal);
    }
    if (!RegExp(r'^[0-9]*\.?[0-9]*$').hasMatch(body)) return number;

    final dot = body.indexOf('.');
    final intPart = dot == -1 ? body : body.substring(0, dot);
    final fracPart = dot == -1 ? '' : decimal + body.substring(dot + 1);
    return '${isNegative ? '-' : ''}${_grouped(intPart)}$fracPart';
  }

  /// Kopyalamak için: binlik ayracı yok, ondalık ayracı bölgeye göre
  /// (tr_TR `1234,5`); başka uygulamaya yapıştırınca sayı olarak okunur.
  String plain(String number) => number.replaceAll('.', decimal);

  /// İfadeyi biçimlendirir: sayılar [number] ile, işaretler [symbol] ile.
  String expression(String expr) {
    if (expr.isEmpty) return '0';
    final out = StringBuffer();
    var current = '';
    for (var i = 0; i < expr.length; i++) {
      final char = expr[i];
      if (_isDigit(char) || char == '.') {
        current += char;
      } else {
        if (current.isNotEmpty) {
          out.write(number(current));
          current = '';
        }
        out.write(symbol(char));
      }
    }
    if (current.isNotEmpty) out.write(number(current));
    return out.toString();
  }

  String _grouped(String digits) {
    final out = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final left = digits.length - i;
      final boundary = indianGrouping && left > 3
          ? (left - 3).isEven
          : left % 3 == 0;
      if (i > 0 && boundary) out.write(group);
      out.write(digits[i]);
    }
    return out.toString();
  }
}
