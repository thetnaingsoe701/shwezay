import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_state.dart';
import '../data/catalog.dart';
import '../data/cloud.dart';
import '../data/models.dart';
import '../l10n.dart';
import '../theme.dart';

// ---------- feedback ----------
void toast(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// Shows a failure message; returns true when there was none.
bool okOr(BuildContext context, Msg? m) {
  if (m != null) toast(context, context.t(m.mm, m.en));
  return m == null;
}

Future<void> copyText(BuildContext context, String text) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (context.mounted) {
    toast(context, text.length > 40 ? context.t('ကူးပြီး', 'Copied') : '${context.t('ကူးပြီး', 'Copied')}: $text');
  }
}

Future<bool> confirm(BuildContext context, {required String title, String body = '', required String ok, bool danger = false}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: body.isEmpty ? null : Text(body),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(context.t('မလုပ်တော့ပါ', 'Cancel'))),
        FilledButton(
          style: danger
              ? FilledButton.styleFrom(backgroundColor: Brand.red, minimumSize: const Size(64, 44))
              : FilledButton.styleFrom(minimumSize: const Size(64, 44)),
          onPressed: () => Navigator.pop(c, true),
          child: Text(ok),
        ),
      ],
    ),
  );
  return r ?? false;
}

// ---------- images ----------
/// Picks a photo, scaled down, as base64. Null if cancelled.
Future<String?> pickPhoto(BuildContext context) async {
  try {
    final f = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 900, maxHeight: 900, imageQuality: 65);
    if (f == null) return null;
    return base64Encode(await f.readAsBytes());
  } catch (_) {
    if (context.mounted) toast(context, context.t('ပုံဖွင့်၍ မရပါ', 'Could not open that photo'));
    return null;
  }
}

final _cache = <int, Uint8List>{};
Uint8List bytesOf(String b64) => _cache.putIfAbsent(b64.hashCode, () => base64Decode(b64));

class Img64 extends StatelessWidget {
  final String data;
  final BoxFit fit;
  final double? width, height;
  const Img64(this.data, {super.key, this.fit = BoxFit.cover, this.width, this.height});
  @override
  Widget build(BuildContext context) => Image.memory(
    bytesOf(data),
    fit: fit,
    width: width,
    height: height,
    gaplessPlayback: true,
    errorBuilder: (_, _, _) => const ColoredBox(
      color: Brand.line,
      child: Center(child: Icon(Icons.broken_image_outlined)),
    ),
  );
}

/// The product's first photo, or a coloured category tile.
class ProductImage extends StatelessWidget {
  final Product p;
  final int photo;
  final double radius;
  const ProductImage(this.p, {super.key, this.photo = 0, this.radius = 12});
  @override
  Widget build(BuildContext context) {
    final c = categoryOf(p.category);
    final child = p.photos.length > photo
        ? Img64(p.photos[photo])
        : Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [c.colour.withValues(alpha: .16), c.colour.withValues(alpha: .30)],
              ),
            ),
            child: LayoutBuilder(
              builder: (_, k) => Center(
                child: Icon(c.icon, color: c.colour, size: k.maxWidth * .38),
              ),
            ),
          );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox.expand(child: child),
    );
  }
}

class SellerAvatar extends StatelessWidget {
  final Seller s;
  final double size;
  const SellerAvatar(this.s, {super.key, this.size = 44});
  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: size / 2,
    backgroundColor: Color(s.colour),
    child: Text(
      s.name.isEmpty ? '?' : s.name[0],
      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: size * .42),
    ),
  );
}

const verifiedIcon = Icon(Icons.verified_rounded, size: 16, color: Brand.green);

/// A deterministic sample QR used in the demo until the seller uploads the real one.
class SampleQr extends StatelessWidget {
  final String seed;
  final double size;
  const SampleQr(this.seed, {super.key, this.size = 180});
  @override
  Widget build(BuildContext context) => Container(
    color: Colors.white,
    padding: const EdgeInsets.all(8),
    child: CustomPaint(size: Size.square(size), painter: _QrPainter(seed)),
  );
}

class _QrPainter extends CustomPainter {
  final String seed;
  _QrPainter(this.seed);
  @override
  void paint(Canvas canvas, Size size) {
    const n = 25;
    final c = size.width / n;
    final black = Paint()..color = Colors.black;
    final white = Paint()..color = Colors.white;
    var h = 7;
    for (final ch in seed.codeUnits) {
      h = (h * 31 + ch) % 2147483646;
    }
    var s = h + 1;
    bool finder(int x, int y) => (x < 8 && y < 8) || (x >= n - 8 && y < 8) || (x < 8 && y >= n - 8);
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (finder(x, y)) continue;
        s = s * 16807 % 2147483647;
        if (s % 3 == 0) canvas.drawRect(Rect.fromLTWH(x * c, y * c, c + .3, c + .3), black);
      }
    }
    for (final o in [Offset.zero, Offset((n - 7) * c, 0), Offset(0, (n - 7) * c)]) {
      canvas.drawRect(o & Size(7 * c, 7 * c), black);
      canvas.drawRect((o + Offset(c, c)) & Size(5 * c, 5 * c), white);
      canvas.drawRect((o + Offset(2 * c, 2 * c)) & Size(3 * c, 3 * c), black);
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.seed != seed;
}

/// Sample payment screenshot for the demo.
class SampleProof extends StatelessWidget {
  final int total;
  final String to;
  final String txn;
  const SampleProof({super.key, required this.total, required this.to, required this.txn});
  @override
  Widget build(BuildContext context) => Container(
    width: 150,
    decoration: BoxDecoration(
      color: const Color(0xFFF4F6FA),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: Brand.line),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          color: const Color(0xFF1D4FA3),
          width: double.infinity,
          padding: const EdgeInsets.all(8),
          child: const Text(
            'Payment receipt',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 11),
          ),
        ),
        const SizedBox(height: 10),
        const CircleAvatar(
          radius: 14,
          backgroundColor: Color(0xFF0E7A43),
          child: Icon(Icons.check, color: Colors.white, size: 18),
        ),
        const SizedBox(height: 6),
        Text('-${digits(total)} Ks', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text('To: $to\nTxn: ••••$txn', style: const TextStyle(fontSize: 10, color: Brand.muted)),
        ),
      ],
    ),
  );
}

// ---------- layout ----------
class Section extends StatelessWidget {
  final String? title;
  final Widget? trailing;
  final List<Widget> children;
  final EdgeInsets padding;
  const Section({super.key, this.title, this.trailing, required this.children, this.padding = const EdgeInsets.all(16)});
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(title!, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  ),
                  ?trailing,
                ],
              ),
            ),
          ...children,
        ],
      ),
    ),
  );
}

enum Tone { info, ok, warn, danger }

class Banner2 extends StatelessWidget {
  final String text;
  final Tone tone;
  final IconData? icon;
  final String? title;
  const Banner2(this.text, {super.key, this.tone = Tone.info, this.icon, this.title});
  @override
  Widget build(BuildContext context) {
    final (bg, fg, ic) = switch (tone) {
      Tone.info => (const Color(0xFFEAF1FB), Brand.blue, Icons.info_outline_rounded),
      Tone.ok => (Brand.greenLight, Brand.green, Icons.verified_user_outlined),
      Tone.warn => (Brand.goldLight, const Color(0xFF8A6100), Icons.lightbulb_outline_rounded),
      Tone.danger => (Brand.redLight, Brand.red, Icons.error_outline_rounded),
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? ic, color: fg, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Text(
                    title!,
                    style: TextStyle(fontWeight: FontWeight.w700, color: fg),
                  ),
                Text(text, style: const TextStyle(height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class StepTitle extends StatelessWidget {
  final int n;
  final String text;
  const StepTitle(this.n, this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 18, 0, 10),
    child: Row(
      children: [
        CircleAvatar(
          radius: 13,
          backgroundColor: Brand.green,
          child: Text(
            '$n',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        ),
      ],
    ),
  );
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;
  final Widget? action;
  const EmptyState(this.icon, this.text, {super.key, this.action});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
    child: Column(
      children: [
        Icon(icon, size: 56, color: Brand.muted.withValues(alpha: .5)),
        const SizedBox(height: 12),
        Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Brand.muted, fontSize: 15),
        ),
        if (action != null) ...[const SizedBox(height: 16), action!],
      ],
    ),
  );
}

class Field extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final TextInputType? keyboard;
  final String? hint;
  final int maxLines;
  final bool obscure;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  const Field(this.label, this.controller, {super.key, this.keyboard, this.hint, this.maxLines = 1, this.obscure = false, this.maxLength, this.onChanged});
  @override
  State<Field> createState() => _FieldState();
}

class _FieldState extends State<Field> {
  bool show = false; // password fields: eye button shows the typed text
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: widget.controller,
      keyboardType: widget.keyboard,
      obscureText: widget.obscure && !show,
      maxLines: widget.maxLines,
      maxLength: widget.maxLength,
      onChanged: widget.onChanged,
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        counterText: '',
        suffixIcon: widget.obscure
            ? IconButton(
                tooltip: show ? context.t('ဖျောက်မည်', 'Hide password') : context.t('ပြမည်', 'Show password'),
                onPressed: () => setState(() => show = !show),
                icon: Icon(show ? Icons.visibility_off_outlined : Icons.visibility_outlined),
              )
            : null,
      ),
    ),
  );
}

class Tick extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;
  const Tick(this.value, this.onChanged, this.label, {super.key});
  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(8),
    onTap: () => onChanged(!value),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(value: value, onChanged: (v) => onChanged(v ?? false)),
          Expanded(
            child: Padding(padding: const EdgeInsets.only(top: 12), child: Text(label)),
          ),
        ],
      ),
    ),
  );
}

class KV extends StatelessWidget {
  final String k;
  final String v;
  final bool bold;
  final bool big;
  const KV(this.k, this.v, {super.key, this.bold = false, this.big = false});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            k,
            style: TextStyle(color: big ? Brand.ink : Brand.muted, fontSize: big ? 17 : 14, fontWeight: big ? FontWeight.w700 : null),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            v,
            textAlign: TextAlign.right,
            style: TextStyle(fontWeight: bold || big ? FontWeight.w800 : FontWeight.w600, fontSize: big ? 18 : 14),
          ),
        ),
      ],
    ),
  );
}

class Tag extends StatelessWidget {
  final String text;
  final Color colour;
  const Tag(this.text, {super.key, this.colour = Brand.green});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: colour.withValues(alpha: .12), borderRadius: BorderRadius.circular(20)),
    child: Text(
      text,
      style: TextStyle(color: colour, fontWeight: FontWeight.w700, fontSize: 12),
    ),
  );
}

/// Language switch shown in every app bar.
/// How a seller can send an order.
const couriers = ['rider', 'royal', 'ninja', 'post', 'gate', 'other'];

String courierName(BuildContext c, String id) => switch (id) {
  'rider' => c.t('ကိုယ်ပိုင် ပို့သူ', 'Own rider'),
  'royal' => 'Royal Express',
  'ninja' => 'Ninja Van',
  'post' => c.t('မြန်မာ့ စာတိုက်', 'Myanmar Post'),
  'gate' => c.t('ကားဂိတ်', 'Bus / car gate'),
  _ => c.t('အခြား', 'Other'),
};

/// Log out, after a confirm. Used on the buyer Home and seller Dashboard.
class LogoutButton extends StatelessWidget {
  final Color? color;
  const LogoutButton({super.key, this.color});
  @override
  Widget build(BuildContext context) {
    final c = color ?? Brand.ink;
    return Semantics(
      button: true,
      label: context.t('ထွက်မည်', 'Log out'),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () async {
          if (await confirm(context, title: context.t('ထွက်မည်လား', 'Log out?'), ok: context.t('ထွက်မည်', 'Log out'))) {
            if (context.mounted) AppScope.read(context).logOut();
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.logout_rounded, color: c, size: 22),
              Text(
                context.t('ထွက်မည်', 'Log out'),
                style: TextStyle(color: c, fontSize: 11, fontWeight: FontWeight.w600, height: 1.2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LangButton extends StatelessWidget {
  const LangButton({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: TextButton(
        style: TextButton.styleFrom(minimumSize: const Size(48, 40)),
        onPressed: () => s.setLang(s.lang == 'mm' ? 'en' : 'mm'),
        child: Text(s.lang == 'mm' ? 'EN' : 'မြန်မာ', style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
    );
  }
}

/// Home button: closes every open page and goes back to the first tab.
class HomeButton extends StatelessWidget {
  const HomeButton({super.key});
  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.t('ပင်မသို့', 'Home'),
    icon: const Icon(Icons.home_outlined),
    onPressed: () {
      Navigator.of(context).popUntil((r) => r.isFirst);
      HomeTab.of(context)?.call();
    },
  );
}

/// Lets a page reset the main tabs to the first one.
class HomeTab extends InheritedWidget {
  final VoidCallback goHome;
  const HomeTab({super.key, required this.goHome, required super.child});
  static VoidCallback? of(BuildContext c) => c.getInheritedWidgetOfExactType<HomeTab>()?.goHome;
  @override
  bool updateShouldNotify(HomeTab old) => false;
}

/// App bar for inner pages: back, title, home, language.
PreferredSizeWidget pageBar(BuildContext context, String title, {List<Widget> actions = const [], PreferredSizeWidget? bottom}) =>
    AppBar(title: Text(title), actions: [...actions, const HomeButton(), const LangButton()], bottom: bottom);

// ---------- domain widgets ----------
String methodName(BuildContext c, PayMethod m) => switch (m) {
  PayMethod.kpay => 'KBZPay',
  PayMethod.wave => 'WavePay',
  PayMethod.aya => 'AYA Pay',
  PayMethod.cb => 'CB Pay',
  PayMethod.cod => c.t('ပစ္စည်းရောက်ငွေချေ (COD)', 'Cash on delivery'),
  PayMethod.shop => c.t('ဆိုင်တွင် ငွေသားပေးမည်', 'Pay cash at the shop'),
};

class StatusPill extends StatelessWidget {
  final Order o;
  const StatusPill(this.o, {super.key});
  @override
  Widget build(BuildContext context) {
    final (t, c) = switch (o.status) {
      OrderStatus.checking => (context.t('ငွေစစ်ဆေးဆဲ', 'Checking payment'), const Color(0xFFB07A00)),
      OrderStatus.notFound => (context.t('ငွေမတွေ့သေး', 'Payment not found'), Brand.red),
      OrderStatus.confirmed => (context.t('ပို့ရန်ပြင်ဆင်ဆဲ', 'Preparing'), Brand.blue),
      OrderStatus.shipped => (o.pickup ? context.t('လာယူနိုင်ပြီ', 'Ready to collect') : context.t('ပို့နေပြီ', 'On the way'), const Color(0xFF6A3FC2)),
      OrderStatus.delivered => (o.pickup ? context.t('ယူပြီး', 'Collected') : context.t('ရောက်ပြီ', 'Delivered'), Brand.green),
      OrderStatus.cancelled => (context.t('ပယ်ဖျက်ပြီး', 'Cancelled'), Brand.muted),
    };
    return Tag(t, colour: c);
  }
}

String sellerName(BuildContext c, Seller s) => c.mm ? s.nameMm : s.name;
String productName(BuildContext c, Product p) => c.mm ? p.nameMm : p.nameEn;
String itemName(BuildContext c, OrderItem x) => c.mm ? x.nameMm : x.nameEn;
String ks(BuildContext c, int n) => money(n, mm: c.mm);

/// Delivery rules, one per line, for product and shop pages.
String deliveryLine(BuildContext c, Seller s) {
  String days(String d) => d.trim().isEmpty ? '' : c.t(' (${d.trim()} ရက်)', ' (${d.trim()} days)');
  final parts = <String>[
    '${[s.city, ...s.localCities].map(c.city).join(', ')} ${ks(c, s.delivery)}${days(s.daysLocal)}',
  ];
  parts.add(
    s.noOtherCities
        ? c.t('အခြားမြို့ မပို့', 'No other cities')
        : [
            for (final r in s.rates) '${c.city(r.city)} ${ks(c, r.fee)}${days(r.days)}',
            if (s.otherAll || s.rates.isEmpty) '${c.t('အခြားမြို့', 'Other cities')} ${ks(c, s.deliveryOther)}${days(s.daysOther)}',
          ].join('\n'),
  );
  if (s.freeOver > 0) {
    parts.add(
      c.t(
        '${ks(c, s.freeOver)} နှင့်အထက် ပို့ခ အခမဲ့${s.freeLocalOnly ? ' (${c.city(s.city)} တွင်သာ)' : ''}',
        'Free delivery over ${ks(c, s.freeOver)}${s.freeLocalOnly ? ' (${c.city(s.city)} only)' : ''}',
      ),
    );
  }
  if (s.cod) {
    parts.add('COD fee ${ks(c, s.codFee)}${s.codLocalOnly ? c.t(' (မြို့တူသာ)', ' (same city only)') : ''}');
  }
  return parts.join('\n');
}

/// "Delivery · Yangon", "Bus gate · Mandalay" or "Self-collection" for an order.
String shipLabel(BuildContext c, Order o) => o.pickup
    ? c.t('ကိုယ်တိုင်လာယူ', 'Self-collection')
    : '${o.gate ? c.t('ကားဂိတ်ပို့', 'Bus gate') : c.t('ပို့ခ', 'Delivery')}${o.city.isEmpty ? '' : ' · ${c.city(o.city)}'}';

/// Delivery days / free / bus fare note for an order, or ''.
String shipNoteText(BuildContext c, Order o) {
  if (o.pickup) return '';
  final parts = <String>[
    if (o.shipNote.contains('Free')) c.t('ပို့ခ အခမဲ့', 'Free delivery'),
    if (RegExp(r'([\d\-–]+) days').firstMatch(o.shipNote) case final m?) c.t('${m[1]} ရက်', '${m[1]} days'),
    if (o.gate) c.t('ကားခ ဂိတ်တွင်ပေး', 'bus fare paid at the gate'),
  ];
  return parts.join(' · ');
}

List<Widget> payTags(BuildContext c, Seller s) => [
  for (final k in s.walletsOn) Tag(walletNames[k]!, colour: k == 'kpay' ? Brand.blue : Color(walletColours[k]!)),
  if (s.cod) const Tag('COD', colour: Color(0xFF8A6100)),
  if (s.pickup) Tag(c.t('ကိုယ်တိုင်လာယူ', 'Self-collection'), colour: Brand.green),
];

/// Zaeelink help number with Call and Viber buttons (admin sets it in Admin > Rules).
class SupportContact extends StatelessWidget {
  const SupportContact({super.key});
  @override
  Widget build(BuildContext context) {
    final p = AppScope.of(context).supportPhone;
    if (p.isEmpty) {
      return Text(context.t('အကူအညီ ဖုန်းနံပါတ် မကြာမီ ထည့်ပါမည်', 'The help number will be added soon'), style: const TextStyle(color: Brand.muted));
    }
    final intl = Cloud.e164(normPhone(p));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Viber / ${context.t('ဖုန်း', 'Phone')}: $p', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () => launchUrl(Uri.parse('tel:$intl')).catchError((_) => false),
              icon: const Icon(Icons.call_outlined, size: 18),
              label: Text(context.t('ဖုန်းခေါ်မည်', 'Call')),
            ),
            OutlinedButton.icon(
              onPressed: () =>
                  launchUrl(Uri.parse('viber://chat?number=${Uri.encodeComponent(intl)}'), mode: LaunchMode.externalApplication).catchError((_) => false),
              icon: const Icon(Icons.chat_outlined, size: 18),
              label: const Text('Viber'),
            ),
          ],
        ),
      ],
    );
  }
}
