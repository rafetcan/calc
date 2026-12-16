import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../core/services/theme_service.dart';
import '../../../core/theme/color_themes.dart';

class _Swatch extends StatelessWidget {
  const _Swatch(this.color, {this.size = 28});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

/// Ödüllü reklamdan önceki onay: ne izleneceğini ve karşılığında ne
/// kazanılacağını söyler. AdMob, reklam ancak kullanıcı burada kabul ederse
/// açılabilir. "İzle" seçilirse `true` döner.
class ColorThemeOfferDialog extends StatelessWidget {
  const ColorThemeOfferDialog({super.key, required this.option});

  final ColorThemeOption option;

  @override
  Widget build(BuildContext context) {
    final name = option.nameKey.tr();
    return AlertDialog(
      icon: _Swatch(option.primary, size: 48),
      title: Text('themes.offer_title'.tr(namedArgs: {'name': name})),
      content: Text('themes.offer_body'.tr(namedArgs: {'name': name})),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text('themes.not_now'.tr()),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text('themes.watch'.tr()),
        ),
      ],
    );
  }
}

/// Renk teması listesi. Dokunulan temayı döndürür; kilitli olanlar kilit
/// simgesiyle görünür.
class ColorThemePickerDialog extends StatelessWidget {
  const ColorThemePickerDialog({super.key, required this.themeService});

  final ThemeService themeService;

  @override
  Widget build(BuildContext context) {
    final selected = themeService.colorTheme;
    return AlertDialog(
      title: Text('themes.title'.tr()),
      contentPadding: const EdgeInsets.symmetric(vertical: 12),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final option in ColorThemes.all)
              ListTile(
                leading: _Swatch(option.primary),
                title: Text(option.nameKey.tr()),
                // Ekran okuyucu seçili ve kilitli temayı da söylesin.
                selected: option == selected,
                trailing: option == selected
                    ? const Icon(Icons.check)
                    : themeService.isUnlocked(option)
                        ? null
                        : Icon(
                            Icons.lock_outline,
                            semanticLabel: 'common.locked'.tr(),
                          ),
                onTap: () => Navigator.pop(context, option),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('promo.close'.tr()),
        ),
      ],
    );
  }
}
