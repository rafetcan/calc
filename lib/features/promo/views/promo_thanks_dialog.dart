import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../services/promo_service.dart';

/// Reklam ödülü verildikten sonra gösterilen kart: [title] kazanılan ödülü
/// söyler, altında etkin kampanyadaki uygulama tanıtılır.
class PromoThanksDialog extends StatelessWidget {
  final PromoService promoService;
  final String title;

  const PromoThanksDialog({
    super.key,
    required this.promoService,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final name = promoService.campaign?.name ?? '';
    return AlertDialog(
      title: Text(title),
      content: Text('promo.new_app'.tr(namedArgs: {'name': name})),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('promo.close'.tr()),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(context);
            promoService.open('after_ad');
          },
          child: Text('promo.open'.tr()),
        ),
      ],
    );
  }
}
