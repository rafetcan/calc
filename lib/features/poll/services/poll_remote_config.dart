import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'poll_service.dart';

/// Yalnızca debug: `--dart-define=POLL_TEST=true` örnek soruyu açar ve yanıtı
/// canlı Firestore'a yazmaz.
const pollTestMode = kDebugMode && bool.fromEnvironment('POLL_TEST');

const _testPoll = '{"id":"test","options":['
    '{"id":"vat","en":"VAT and discount shortcut","tr":"KDV ve indirim kısayolu"},'
    '{"id":"copy","en":"Copy the result","tr":"Sonucu kopyalama"},'
    '{"id":"trig","en":"sin, cos, tan, log","tr":"sin, cos, tan, log"},'
    '{"id":"memory","en":"Memory keys (M+)","tr":"Bellek tuşları (M+)"}]}';

/// Soruyu okur. Ayarları tanıtım (`fetchPromoFromRemoteConfig`) indirdiği için
/// ondan sonra çağrılır; ikinci bir ağ isteği yapılmaz.
Future<Poll?> fetchPollFromRemoteConfig() async {
  if (pollTestMode) return Poll.fromJson(_testPoll);
  return Poll.fromJson(FirebaseRemoteConfig.instance.getString('calc_poll'));
}
