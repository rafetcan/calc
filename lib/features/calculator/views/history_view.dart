import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../models/calculation_history.dart';
import '../services/number_display.dart';
import '../services/history_service.dart';

class HistoryView extends StatelessWidget {
  final HistoryService historyService;

  const HistoryView({
    super.key,
    required this.historyService,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('app.history'.tr()),
        actions: [
          Consumer<HistoryService>(
            builder: (context, historyService, _) =>
                historyService.getHistory().isEmpty
                    ? const SizedBox.shrink()
                    : IconButton(
                        icon: const Icon(Icons.delete_sweep_outlined),
                        tooltip: 'history.clear'.tr(),
                        onPressed: () => _confirmClear(context),
                      ),
          ),
        ],
      ),
      body: Consumer<HistoryService>(
        builder: (context, historyService, _) {
          final history = historyService.getHistory();
          if (history.isEmpty) {
            return Center(
              child: Text('history.empty'.tr()),
            );
          }

          return ListView.builder(
            itemCount: history.length,
            itemBuilder: (context, index) {
              final item = history[index];
              return _HistoryItem(item: item);
            },
          );
        },
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final historyService = context.read<HistoryService>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('history.clear'.tr()),
        content: Text('history.clear_confirm'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('common.cancel'.tr()),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('history.clear'.tr()),
          ),
        ],
      ),
    );
    if (confirmed == true) await historyService.clearHistory();
  }
}

class _HistoryItem extends StatelessWidget {
  final CalculationHistory item;

  const _HistoryItem({required this.item});

  @override
  Widget build(BuildContext context) {
    final numbers = NumberDisplay.device();
    return ListTile(
      title: Text(_ltr(context, numbers.expression(item.expression))),
      subtitle: Text(
        '${_ltr(context, numbers.number(item.result))}'
        ' • ${_formatDate(context, item.timestamp)}',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline),
        tooltip: 'common.delete'.tr(),
        onPressed: () {
          context.read<HistoryService>().removeFromHistory(item);
        },
      ),
      onTap: () {
        Navigator.pop(context, item);
      },
      // Uzun basınca sonuç kopyalanır.
      onLongPress: () {
        Clipboard.setData(ClipboardData(text: numbers.plain(item.result)));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('common.copied'.tr())),
        );
      },
    );
  }

  /// Arapça ve Urducada işlem ters sıralanmasın: 9-3, 3-9 gibi okunmamalı.
  String _ltr(BuildContext context, String text) =>
      Directionality.of(context) == ui.TextDirection.rtl
          ? '\u2066$text\u2069'
          : text;

  /// Dile göre tarih; rakamlar ekranın geri kalanı gibi 0-9.
  String _formatDate(BuildContext context, DateTime date) {
    final language = Localizations.localeOf(context).languageCode;
    final day = DateFormat.yMd(language)..useNativeDigits = false;
    final time = DateFormat.Hm(language)..useNativeDigits = false;
    return '${day.format(date)} ${time.format(date)}';
  }
}
