import 'package:flutter/widgets.dart';
import 'app_state.dart';
import 'data/catalog.dart';

/// Picks Myanmar or English text for the current language.
extension Tr on BuildContext {
  bool get mm => AppScope.of(this).lang == 'mm';
  String t(String myanmar, String english) => mm ? myanmar : english;
  String city(String c) => mm ? (cityMm[c] ?? c) : c;
}

String money(int n, {bool mm = false}) {
  final s = n.abs().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');
  return '${n < 0 ? '-' : ''}$s ${mm ? 'ကျပ်' : 'MMK'}';
}

String digits(int n) => n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');

const _mEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const _mMm = ['ဇန်နဝါရီ', 'ဖေဖော်ဝါရီ', 'မတ်', 'ဧပြီ', 'မေ', 'ဇွန်', 'ဇူလိုင်', 'ဩဂုတ်', 'စက်တင်ဘာ', 'အောက်တိုဘာ', 'နိုဝင်ဘာ', 'ဒီဇင်ဘာ'];

String monthName(String ym, bool mm) {
  final p = ym.split('-');
  final i = int.parse(p[1]) - 1;
  return mm ? '${p[0]} ${_mMm[i]}' : '${_mEn[i]} ${p[0]}';
}

/// Converts Myanmar digits and +95 forms to 09xxxxxxxx.
String normPhone(String x) {
  var v = x.replaceAllMapped(RegExp('[၀-၉]'), (m) => String.fromCharCode(m[0]!.codeUnitAt(0) - 0x1040 + 48));
  v = v.replaceAll(RegExp(r'[\s\-().]'), '');
  if (v.startsWith('+95')) {
    v = '0${v.substring(3)}';
  } else if (v.startsWith('95') && v.length > 10) {
    v = '0${v.substring(2)}';
  }
  if (v.startsWith('0909') && v.length >= 12) v = v.substring(2);
  return v;
}

/// Myanmar 09... numbers, or any international number written with + (e.g. +65 for Singapore testers).
bool validPhone(String x) => RegExp(r'^09\d{7,9}$').hasMatch(normPhone(x)) || RegExp(r'^\+\d{8,15}$').hasMatch(normPhone(x));

String prettyPhone(String x) {
  final v = normPhone(x);
  final m = RegExp(r'^(09)(\d{3})(\d{3})(\d+)$').firstMatch(v);
  return m == null ? v : '${m[1]} ${m[2]} ${m[3]} ${m[4]}';
}

String asciiDigits(String x) => x.replaceAllMapped(RegExp('[၀-၉]'), (m) => String.fromCharCode(m[0]!.codeUnitAt(0) - 0x1040 + 48));
