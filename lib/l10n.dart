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
/// Loose check (log in, old data): 09 + 7 to 9 digits, or an international +number.
bool looksLikePhone(String x) => RegExp(r'^09\d{7,9}$').hasMatch(normPhone(x)) || RegExp(r'^\+\d{8,15}$').hasMatch(normPhone(x));

/// Strict check for new numbers. Myanmar mobiles must match an operator range and length
/// (counting the leading 09; sources: Wikipedia "Telephone numbers in Myanmar" and operator ranges):
/// MPT 092x (9 digits; 0925/0926 11), 094x (10-11), 095x (9), 0973 (10), 098x (9 or 11), 0991 (10);
/// MEC 093x (10-11); Mytel 0965-0969 (11); ATOM 0974-0979 (11); Ooredoo 0994-0999 (11).
/// Also rejects numbers whose last 7 digits are all the same (e.g. 09 777 777 777).
bool validPhone(String x) {
  final v = normPhone(x);
  if (v.startsWith('+')) return RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(v);
  if (!RegExp(r'^09\d{7,9}$').hasMatch(v)) return false;
  if (RegExp(r'(\d)\1{6}$').hasMatch(v)) return false;
  final n = v.length, a = v[2], b = v[3];
  return switch (a) {
    '2' => n == 9 || (n == 11 && (b == '5' || b == '6')),
    '3' => n == 10 || n == 11,
    '4' => n == 10 || n == 11,
    '5' => n == 9,
    '6' => n == 11 && '56789'.contains(b),
    '7' => (b == '3' && n == 10) || ('456789'.contains(b) && n == 11),
    '8' => n == 9 || n == 11,
    '9' => (b == '1' && n == 10) || ('456789'.contains(b) && n == 11),
    _ => false,
  };
}

String prettyPhone(String x) {
  final v = normPhone(x);
  final m = RegExp(r'^(09)(\d{3})(\d{3})(\d+)$').firstMatch(v);
  return m == null ? v : '${m[1]} ${m[2]} ${m[3]} ${m[4]}';
}

String asciiDigits(String x) => x.replaceAllMapped(RegExp('[၀-၉]'), (m) => String.fromCharCode(m[0]!.codeUnitAt(0) - 0x1040 + 48));
