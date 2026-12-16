import 'package:flutter/material.dart';

/// Hesap makinesinin renk teması. Yeşil ücretsizdir; diğerleri ödüllü reklam
/// izlenerek kalıcı olarak açılır.
class ColorThemeOption {
  const ColorThemeOption({
    required this.id,
    required this.primary,
    this.lightContainer,
    this.darkContainer,
    this.onLightContainer,
  });

  /// Kayıtlarda kullanılır, değiştirilmemeli. Ad çevirisi: `themes.<id>`.
  final String id;
  final Color primary;

  /// İşlem tuşlarının zemini. Boşsa varsayılan gri kullanılır.
  final Color? lightContainer;
  final Color? darkContainer;
  final Color? onLightContainer;

  String get nameKey => 'themes.$id';
}

class ColorThemes {
  ColorThemes._();

  static const green = ColorThemeOption(id: 'green', primary: Colors.green);

  static const ocean = ColorThemeOption(
    id: 'ocean',
    primary: Color(0xFF1565C0),
    lightContainer: Color(0xFFD6E6F9),
    darkContainer: Color(0xFF1C3A5E),
    onLightContainer: Color(0xFF0D3C75),
  );

  static const sunset = ColorThemeOption(
    id: 'sunset',
    primary: Color(0xFFD84315),
    lightContainer: Color(0xFFFBE0D6),
    darkContainer: Color(0xFF5A2C1C),
    onLightContainer: Color(0xFF7F2709),
  );

  static const violet = ColorThemeOption(
    id: 'violet',
    primary: Color(0xFF6A1B9A),
    lightContainer: Color(0xFFEBDCF4),
    darkContainer: Color(0xFF45275A),
    onLightContainer: Color(0xFF4A126C),
  );

  static const rose = ColorThemeOption(
    id: 'rose',
    primary: Color(0xFFC2185B),
    lightContainer: Color(0xFFF9DCE8),
    darkContainer: Color(0xFF5C2238),
    onLightContainer: Color(0xFF7E0F3B),
  );

  static const free = green;

  /// Listedeki sıra, kalbin sıradaki teklifini de belirler.
  static const all = [green, ocean, sunset, violet, rose];

  static ColorThemeOption? byId(String? id) {
    for (final option in all) {
      if (option.id == id) return option;
    }
    return null;
  }
}
