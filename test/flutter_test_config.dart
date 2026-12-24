import 'dart:async';

import 'package:intl/date_symbol_data_local.dart';

/// Uygulamada tarih verisini yerelleştirme temsilcileri yükler; onlarsız
/// kurulan testlerde burada yüklenir.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  await initializeDateFormatting();
  await testMain();
}
