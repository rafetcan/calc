import 'dart:math' as math;

/// Hesap ifadesini değerlendirir. İfade iç biçimdedir: `+ - * /`, `( )`,
/// sonek `%` ve ondalık ayracı olarak `.`.
///
/// Bilimsel: önek `√`, sabit `π`, sonek `²` ve `⁻¹` (1/x), üs `^` (sağdan
/// birleşir: `2^3^2` = 512). Üs eksiden önce gelir: `-3²` = -9.
///
/// Yüzde kuralı:
/// - `a + b%` ve `a - b%`: b, a'nın yüzdesidir (`200+5%` = 210).
/// - Diğer her yerde `b%` = b / 100 (`200*10%` = 20, `50%` = 0.5).
class ExpressionEvaluator {
  ExpressionEvaluator._(this._src);

  final String _src;
  int _pos = 0;

  /// Geçersiz ifadede ya da sonuç sayı değilse (sıfıra bölme gibi)
  /// [FormatException] atar.
  static double evaluate(String expression) {
    final parser = ExpressionEvaluator._(expression.replaceAll(' ', ''));
    if (parser._src.isEmpty) return 0;
    final value = parser._parseExpression();
    if (parser._pos != parser._src.length) {
      throw const FormatException('Beklenmeyen karakter');
    }
    return _finite(round(_finite(value)));
  }

  /// Yarım yazılmış ifadeyi hesaplanabilir hale getirir: sondaki operatörleri
  /// ve açık kalan `(` işaretlerini atar, kapanmamış parantezleri kapatır.
  /// `5+` -> `5`, `2*(3+4` -> `2*(3+4)`. Geriye bir şey kalmazsa boş döner.
  static String complete(String expression) {
    var expr = expression.replaceAll(' ', '');
    while (expr.isNotEmpty && '+-*/^√(.'.contains(expr[expr.length - 1])) {
      expr = expr.substring(0, expr.length - 1);
    }
    var open = 0;
    for (var i = 0; i < expr.length; i++) {
      if (expr[i] == '(') open++;
      if (expr[i] == ')') open--;
    }
    if (open > 0) expr += ')' * open;
    return expr;
  }

  /// Kayan nokta artıklarını temizler (14.669999999 -> 14.67).
  static double round(double value) {
    if (value.isNaN || value.isInfinite) return value;
    return double.parse(value.toStringAsFixed(10));
  }

  /// Sonucu iç biçimde metne çevirir (binlik ayracı yok, ondalık `.`).
  static String resultToString(double result) {
    if (result.abs() < 1e15 && result == result.truncateToDouble()) {
      return result.toInt().toString();
    }
    // 10^15 üstünde double'ın son basamakları kesin değil; tam sayı gibi
    // yazılırsa uydurma basamaklar görünür. Bilimsel gösterim kullanılır.
    if (result.abs() >= 1e15) {
      final parts = result.toStringAsExponential(10).split('e');
      final mantissa = parts[0]
          .replaceAll(RegExp(r'0+$'), '')
          .replaceAll(RegExp(r'\.$'), '');
      return '${mantissa}e${parts[1]}';
    }
    final str = result.toString();
    if (str.contains('e') || str.contains('E')) return str;
    if (str.length > 15) {
      return result
          .toStringAsFixed(10)
          .replaceAll(RegExp(r'0+$'), '')
          .replaceAll(RegExp(r'\.$'), '');
    }
    return str;
  }

  /// Toplama/çıkarma. Birbirini götüren sayılardan kalan kayan nokta artığı
  /// (0.1+0.2-0.3 = 5e-17) sıfır sayılır.
  static double _sum(double left, double right) {
    final sum = _finite(left + right);
    return sum.abs() < (left.abs() + right.abs()) * 2.3e-16 ? 0 : sum;
  }

  String? get _peek => _pos < _src.length ? _src[_pos] : null;

  static bool _isDigit(String? c) =>
      c != null && c.codeUnitAt(0) >= 48 && c.codeUnitAt(0) <= 57;

  double _parseExpression() {
    var left = _parseTerm().value;
    while (_peek == '+' || _peek == '-') {
      final op = _src[_pos++];
      final term = _parseTerm();
      // Tek başına "b%": soldaki toplamın yüzdesi.
      final right =
          term.percent != null ? left * term.percent! / 100 : term.value;
      left = _sum(left, op == '+' ? right : -right);
    }
    return left;
  }

  _Term _parseTerm() {
    final first = _parseFactor();
    var value = first.value;
    var single = true;
    while (true) {
      final c = _peek;
      if (c == '*' || c == '/') {
        _pos++;
        final right = _parseFactor().value;
        value = _finite(c == '*' ? value * right : value / right);
      } else if (c == '(' || c == '√' || c == 'π' || _isDigit(c) || c == '.') {
        // Örtük çarpma: 2(3), (2)3, (2)(3), 2π, 2√9
        value = _finite(value * _parseFactor().value);
      } else {
        break;
      }
      single = false;
    }
    return _Term(value, single ? first.percent : null);
  }

  _Term _parseFactor() {
    if (_peek == '-') {
      _pos++;
      final inner = _parseFactor();
      return _Term(
          -inner.value, inner.percent == null ? null : -inner.percent!);
    }
    if (_peek == '+') {
      _pos++;
      return _parseFactor();
    }
    var value = _parsePower();
    double? percent;
    var count = 0;
    while (_peek == '%') {
      _pos++;
      count++;
      if (count == 1) percent = value;
      value = value / 100;
    }
    return _Term(value, count == 1 ? percent : null);
  }

  double _parsePower() {
    final base = _parsePostfix();
    if (_peek != '^') return base;
    _pos++;
    return _finite(math.pow(base, _parseExponent()).toDouble());
  }

  double _parseExponent() {
    if (_peek == '-') {
      _pos++;
      return -_parseExponent();
    }
    return _parsePower();
  }

  double _parsePostfix() {
    var value = _parsePrimary();
    while (true) {
      if (_peek == '²') {
        _pos++;
        value = _finite(value * value);
      } else if (_src.startsWith('⁻¹', _pos)) {
        _pos += 2;
        value = _finite(1 / value);
      } else {
        return value;
      }
    }
  }

  /// Ara değerler yuvarlanmaz (`1/3*3` = 1); yalnızca sonuç yuvarlanır.
  static double _finite(double value) {
    if (value.isNaN || value.isInfinite) {
      throw const FormatException('Tanımsız sonuç');
    }
    return value;
  }

  double _parsePrimary() {
    if (_peek == 'π') {
      _pos++;
      return math.pi;
    }
    if (_peek == '√') {
      _pos++;
      return _finite(math.sqrt(_parsePrimary()));
    }
    if (_peek == '(') {
      _pos++;
      if (_peek == ')') throw const FormatException('Boş parantez');
      final value = _parseExpression();
      if (_peek != ')') throw const FormatException('Kapanmayan parantez');
      _pos++;
      return value;
    }
    final start = _pos;
    while (_isDigit(_peek) || _peek == '.') {
      _pos++;
    }
    if (_pos == start) throw const FormatException('Sayı bekleniyor');
    // Önceki sonuçtan gelen bilimsel gösterim: 1e+30, 1.5e-7
    if ((_peek == 'e' || _peek == 'E') && _pos + 1 < _src.length) {
      var p = _pos + 1;
      if (_src[p] == '+' || _src[p] == '-') p++;
      if (p < _src.length && _isDigit(_src[p])) {
        while (p < _src.length && _isDigit(_src[p])) {
          p++;
        }
        _pos = p;
      }
    }
    var text = _src.substring(start, _pos);
    if (text.endsWith('.')) text = text.substring(0, text.length - 1);
    if (text.startsWith('.')) text = '0$text';
    final value = double.tryParse(text);
    if (value == null) throw const FormatException('Geçersiz sayı');
    return value;
  }
}

class _Term {
  const _Term(this.value, this.percent);

  final double value;

  /// Terim tek bir "b%" ise b; değilse null.
  final double? percent;
}
