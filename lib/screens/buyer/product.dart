import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app_state.dart';
import '../../data/catalog.dart';
import '../../data/models.dart';
import '../../l10n.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../common/legal.dart';
import 'checkout.dart';
import 'home.dart';

class ProductPage extends StatefulWidget {
  final String id;
  const ProductPage(this.id, {super.key});
  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  int photo = 0;
  int qty = 1;
  String size = '';
  String colour = '';

  bool _add(Product p) {
    final m = AppScope.read(context).addToCart(p, qty, size, colour);
    return okOr(context, m);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final p = s.product(widget.id);
    if (p == null) return Scaffold(appBar: pageBar(context, ''), body: const EmptyState(Icons.search_off, '—'));
    final sel = s.seller(p.sellerId)!;
    final c = categoryOf(p.category);
    final rows = <(String, String)>[
      (context.t('အမှတ်တံဆိပ်', 'Brand'), p.brand),
      if (!c.specs.any((f) => f.key == 'material')) (context.t('ပစ္စည်းသား', 'Material'), p.material),
      for (final f in c.specs) (context.mm ? f.mm : f.en, f.key == 'material' ? (p.specs['material'] ?? p.material) : (p.specs[f.key] ?? '')),
      if (p.readyDays > 0) (context.t('အော်ဒါဖြင့် ပြုလုပ်', 'Made to order'), context.t('${p.readyDays} ရက်အတွင်း အဆင်သင့်', 'Ready in ${p.readyDays} days')),
      (context.t('အခြေအနေ', 'Condition'), p.used ? context.t('အဟောင်း', 'Used') : context.t('အသစ်', 'New')),
      (context.mm ? c.opt1Mm : c.opt1En, p.sizes.map((x) => p.priceVaries ? '$x ${ks(context, p.priceFor(x))}' : x).join(', ')),
      (c.hasOpt2 ? (context.mm ? c.opt2Mm : c.opt2En) : context.t('အရောင်', 'Colour'), p.colours.join(', ')),
      (context.t('အသေးစိတ်', 'Details'), p.details),
      (
        context.t('အမျိုးအစား', 'Category'),
        switch (subOf(p.sub)) {
          final x? => context.mm ? '${deptOfSub(x.id).mm} › ${x.mm}' : '${deptOfSub(x.id).en} › ${x.en}',
          _ => context.mm ? c.mm : c.en,
        },
      ),
      (context.t('ပို့ခ', 'Delivery'), deliveryLine(context, sel)),
      if (sel.pickup) (context.t('ကိုယ်တိုင်လာယူ', 'Self-collection'), [sel.pickupAddress, sel.pickupHours].where((x) => x.isNotEmpty).join(' · ')),
    ].where((r) => r.$2.isNotEmpty).toList();
    final photos = p.photos.length;
    return Scaffold(
      appBar: pageBar(context, context.t('ပစ္စည်း', 'Product')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          AspectRatio(
            aspectRatio: 1.15,
            child: photos > 1
                ? PageView.builder(
                    itemCount: photos,
                    onPageChanged: (i) => setState(() => photo = i),
                    itemBuilder: (_, i) => ProductImage(p, photo: i, radius: 0),
                  )
                : ProductImage(p, radius: 0),
          ),
          if (photos > 1)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < photos; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == photo ? 18 : 7,
                      height: 7,
                      decoration: BoxDecoration(color: i == photo ? Brand.green : Brand.line, borderRadius: BorderRadius.circular(4)),
                    ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(productName(context, p), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, height: 1.3)),
                const SizedBox(height: 6),
                Text(
                  size.isNotEmpty || !p.priceVaries
                      ? ks(context, p.priceFor(size))
                      : context.t('${ks(context, p.minPrice)} မှစ', 'From ${ks(context, p.minPrice)}'),
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Brand.green),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Tag(
                      p.stock > 0 ? context.t('လက်ကျန် ${p.stock} ခု', '${p.stock} in stock') : context.t('ကုန်သွားပြီ', 'Sold out'),
                      colour: p.stock > 0 ? Brand.green : Brand.red,
                    ),
                    if (p.used) Tag(context.t('အဟောင်း', 'Used'), colour: const Color(0xFF8A6100)),
                    if (p.readyDays > 0) Tag(context.t('အော်ဒါဖြင့် ပြုလုပ် · ${p.readyDays} ရက်', 'Made to order · ${p.readyDays} days'), colour: Brand.blue),
                  ],
                ),
                if (p.description.isNotEmpty) ...[const SizedBox(height: 12), Text(p.description, style: const TextStyle(height: 1.5))],
                if (p.colours.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    '${c.hasOpt2 ? (context.mm ? c.opt2Mm : c.opt2En) : context.t('အရောင်', 'Colour')}${colour.isEmpty ? '' : ': $colour'}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final x in p.colours)
                        ChoiceChip(
                          avatar: c.opt2En == 'Colour' ? CircleAvatar(backgroundColor: swatchOf(x), radius: 8) : null,
                          label: Text(x),
                          selected: colour == x,
                          showCheckmark: false,
                          onSelected: (_) => setState(() => colour = colour == x ? '' : x),
                        ),
                    ],
                  ),
                ],
                if (p.sizes.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(context.mm ? c.opt1Mm : c.opt1En, style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final x in p.sizes)
                        ChoiceChip(
                          label: Text(p.priceVaries ? '$x · ${ks(context, p.priceFor(x))}' : x),
                          selected: size == x,
                          showCheckmark: false,
                          onSelected: (_) => setState(() => size = size == x ? '' : x),
                        ),
                    ],
                  ),
                ],
                if (p.stock > 0) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text(context.t('အရေအတွက်', 'Quantity'), style: const TextStyle(fontWeight: FontWeight.w700)),
                      const Spacer(),
                      QtyStepper(qty: qty, onChanged: (v) => setState(() => qty = v.clamp(1, p.stock))),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                Section(title: context.t('ပစ္စည်း အချက်အလက်', 'Product details'), children: [for (final (k, v) in rows) KV(k, v)]),
                _SellerTile(sel),
                Wrap(spacing: 8, runSpacing: 8, children: payTags(context, sel)),
                const SizedBox(height: 12),
                ContactCard(sel),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(foregroundColor: Brand.red),
                    onPressed: () => showReport(context, aboutProduct: true, target: p.id),
                    icon: const Icon(Icons.flag_outlined, size: 18),
                    label: Text(context.t('ဒီပစ္စည်းကို တိုင်ကြားရန်', 'Report this product')),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: p.stock < 1
          ? null
          : SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Brand.line)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          if (_add(p)) toast(context, context.t('ခြင်းထဲ ထည့်ပြီး', 'Added to cart'));
                        },
                        child: Text(context.t('ခြင်းထဲထည့်', 'Add to cart')),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: () {
                          if (_add(p)) Navigator.push(context, MaterialPageRoute(builder: (_) => CheckoutPage(p.sellerId)));
                        },
                        child: Text(context.t('ယခုဝယ်မည်', 'Buy now')),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class QtyStepper extends StatelessWidget {
  final int qty;
  final ValueChanged<int> onChanged;
  const QtyStepper({super.key, required this.qty, required this.onChanged});
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      border: Border.all(color: Brand.line),
      borderRadius: BorderRadius.circular(12),
      color: Colors.white,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(onPressed: () => onChanged(qty - 1), icon: const Icon(Icons.remove), tooltip: context.t('လျှော့', 'Less')),
        SizedBox(
          width: 28,
          child: Text(
            '$qty',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
        ),
        IconButton(onPressed: () => onChanged(qty + 1), icon: const Icon(Icons.add), tooltip: context.t('တိုး', 'More')),
      ],
    ),
  );
}

class _SellerTile extends StatelessWidget {
  final Seller s;
  const _SellerTile(this.s);
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      leading: SellerAvatar(s),
      title: Row(
        children: [
          Flexible(
            child: Text(sellerName(context, s), style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 4),
          verifiedIcon,
        ],
      ),
      subtitle: Text('★ ${s.rating} (${s.reviews}) · ${context.city(s.city)}'),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ShopPage(s.id))),
    ),
  );
}

/// The seller's Viber and Facebook, if they chose to show them.
class ContactCard extends StatelessWidget {
  final Seller s;
  const ContactCard(this.s, {super.key});
  @override
  Widget build(BuildContext context) {
    final v = s.showViber && s.viber.isNotEmpty;
    final f = s.showFacebook && s.facebook.isNotEmpty;
    if (!v && !f) return const SizedBox.shrink();
    return Section(
      title: context.t('ရောင်းသူကို ဆက်သွယ်ရန်', 'Contact the seller'),
      children: [
        if (v)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(
              backgroundColor: Color(0xFF7360F2),
              child: Icon(Icons.phone_in_talk_outlined, color: Colors.white),
            ),
            title: const Text('Viber'),
            subtitle: Text(s.viber),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(tooltip: context.t('ကူးရန်', 'Copy'), onPressed: () => copyText(context, s.viber), icon: const Icon(Icons.copy_rounded)),
                IconButton(
                  tooltip: context.t('Viber ဖွင့်ရန်', 'Open Viber'),
                  onPressed: () => launchUrl(
                    Uri.parse('viber://chat?number=%2B95${normPhone(s.viber).substring(1)}'),
                    mode: LaunchMode.externalApplication,
                  ).catchError((_) => false),
                  icon: const Icon(Icons.open_in_new_rounded),
                ),
              ],
            ),
          ),
        if (f)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(
              backgroundColor: Color(0xFF1877F2),
              child: Icon(Icons.facebook, color: Colors.white),
            ),
            title: const Text('Facebook'),
            subtitle: Text(s.facebook.replaceFirst(RegExp(r'^https?://(www\.)?'), '')),
            trailing: const Icon(Icons.open_in_new_rounded),
            onTap: () => launchUrl(Uri.parse(facebookUrl(s.facebook)), mode: LaunchMode.externalApplication).catchError((_) => false),
          ),
        Text(
          context.t(
            'မေးမြန်းရန်သာ။ ဝယ်ယူမှုကို app ထဲတွင် အော်ဒါ တင်ပါ (ဘောက်ချာ နှင့် တိုင်ကြားခွင့် ရရန်)။',
            'For questions only. Order in the app so you get a voucher and can report problems.',
          ),
          style: const TextStyle(color: Brand.muted, fontSize: 13),
        ),
      ],
    );
  }
}

String facebookUrl(String f) {
  f = f.trim();
  if (RegExp(r'^https://(www\.|m\.)?(facebook|fb)\.com/', caseSensitive: false).hasMatch(f)) return f;
  f = f.replaceFirst(RegExp(r'^(https?://)?(www\.|m\.)?(facebook|fb)\.com/', caseSensitive: false), '').replaceFirst('@', '');
  return 'https://www.facebook.com/${Uri.encodeComponent(f)}';
}

class ShopPage extends StatelessWidget {
  final String id;
  const ShopPage(this.id, {super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final sel = s.seller(id)!;
    final list = s.products.where((p) => p.sellerId == id && s.visible(p)).toList();
    return Scaffold(
      appBar: pageBar(context, sellerName(context, sel)),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      SellerAvatar(sel, size: 64),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(sellerName(context, sel), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                                ),
                                const SizedBox(width: 4),
                                verifiedIcon,
                              ],
                            ),
                            Text('★ ${sel.rating} (${sel.reviews}) · ${context.city(sel.city)}', style: const TextStyle(color: Brand.muted)),
                            if (sel.joined.isNotEmpty)
                              Text('${context.t('စတင်', 'Since')} ${monthName(sel.joined, context.mm)}', style: const TextStyle(color: Brand.muted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Banner2(
                    context.t('Zaeelink က ဖုန်း OTP၊ မှတ်ပုံတင် နှင့် selfie ကို စစ်ဆေးပြီးဖြစ်သည်။', 'Zaeelink checked this seller\'s phone, NRC and selfie.'),
                    tone: Tone.ok,
                  ),
                  Wrap(spacing: 8, runSpacing: 8, children: payTags(context, sel)),
                  const SizedBox(height: 12),
                  Section(
                    children: [
                      KV(context.t('ပို့ခ', 'Delivery'), deliveryLine(context, sel)),
                      if (sel.pickup)
                        KV(context.t('ကိုယ်တိုင်လာယူ', 'Self-collection'), [sel.pickupAddress, sel.pickupHours].where((x) => x.isNotEmpty).join(' · ')),
                    ],
                  ),
                  ContactCard(sel),
                  Text(
                    context.t('ပစ္စည်းများ (${list.length})', 'Products (${list.length})'),
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
          if (list.isEmpty)
            SliverToBoxAdapter(child: EmptyState(Icons.inventory_2_outlined, context.t('ပစ္စည်းမရှိသေးပါ', 'No products yet')))
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: .62,
                ),
                delegate: SliverChildBuilderDelegate((c, i) => ProductCard(list[i]), childCount: list.length),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: Brand.red),
                  onPressed: () => showReport(context, aboutProduct: false, target: id),
                  icon: const Icon(Icons.flag_outlined, size: 18),
                  label: Text(context.t('ဒီရောင်းသူကို တိုင်ကြားရန်', 'Report this seller')),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
