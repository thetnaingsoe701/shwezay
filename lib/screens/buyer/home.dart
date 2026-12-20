import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app_state.dart';
import '../../data/catalog.dart';
import '../../data/models.dart';
import '../../l10n.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../../widgets/logo.dart';
import 'product.dart';

class BuyerHome extends StatefulWidget {
  final VoidCallback openCart;
  const BuyerHome({super.key, required this.openCart});
  @override
  State<BuyerHome> createState() => _BuyerHomeState();
}

class _BuyerHomeState extends State<BuyerHome> {
  String q = '';
  final search = TextEditingController();

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  String quickName(BuildContext context, String id) => switch (id) {
    'new' => context.t('အသစ်ရောက်', 'New arrivals'),
    'free' => context.t('ပို့ခ အခမဲ့ ဆိုင်', 'Free delivery'),
    'order' => context.t('အော်ဒါဖြင့် လုပ်ပေး', 'Made to order'),
    'used' => context.t('အဟောင်း', 'Used / 2nd-hand'),
    _ => context.t('အရောင်းရဆုံး', 'Best sellers'),
  };

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final list = s.browseList(q);
    final cartN = s.cartCount;
    final searching = q.trim().isNotEmpty;
    final dept = s.homeDept == 'all' ? null : deptOf(s.homeDept);
    final filtered = s.homeSub.isNotEmpty || s.homeQuick.isNotEmpty;
    final sub = subOf(s.homeSub);

    Widget? photoFor(bool Function(Product) test) {
      final p = s.products.where((p) => s.visible(p) && p.photos.isNotEmpty && test(p)).firstOrNull;
      return p == null ? null : ProductImage(p, radius: 0);
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            floating: true,
            backgroundColor: Brand.navy,
            foregroundColor: Colors.white,
            titleSpacing: 16,
            title: Row(
              children: [
                const Logo(size: 34),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Zaeelink',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20),
                    ),
                    Text(context.t('ယုံကြည်ရသော အွန်လိုင်းဈေး', 'Trusted online market'), style: const TextStyle(color: Brand.gold, fontSize: 12)),
                  ],
                ),
              ],
            ),
            actions: [
              IconButton(
                onPressed: widget.openCart,
                icon: Badge(
                  isLabelVisible: cartN > 0,
                  label: Text('$cartN'),
                  child: const Icon(Icons.shopping_cart_outlined, color: Colors.white),
                ),
              ),
              Theme(
                data: Theme.of(context).copyWith(
                  textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: Colors.white)),
                ),
                child: const LangButton(),
              ),
              const LogoutButton(color: Colors.white),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(108),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                    child: TextField(
                      controller: search,
                      onChanged: (v) => setState(() => q = v),
                      decoration: InputDecoration(
                        hintText: context.t('ပစ္စည်း သို့မဟုတ် ဆိုင် ရှာရန်', 'Search products or shops'),
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: q.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.close),
                                onPressed: () => setState(() {
                                  q = '';
                                  search.clear();
                                }),
                              ),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: BorderSide.none),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      children: [
                        _DeptTab(context.t('အားလုံး', 'All'), s.homeDept == 'all', () => s.browse()),
                        for (final d in departments) _DeptTab(context.mm ? d.mm : d.en, s.homeDept == d.id, () => s.browse(dept: d.id)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (!searching && !filtered && dept == null) const SliverToBoxAdapter(child: _BannerSlider()),
          if (!searching && !filtered)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
              sliver: SliverToBoxAdapter(
                child: Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Wrap(
                      alignment: WrapAlignment.start,
                      children: [
                        if (dept == null)
                          for (final d in departments)
                            RoundTile(context.mm ? d.mm : d.en, d.icon, d.colour, photoFor((p) => s.inDept(p, d)), () => s.browse(dept: d.id))
                        else
                          for (final x in dept.subs)
                            RoundTile(context.mm ? x.mm : x.en, x.icon, dept.colour, photoFor((p) => p.sub == x.id), () => s.browse(sub: x.id)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (!searching && filtered)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    InputChip(
                      label: Text(sub != null ? (context.mm ? sub.mm : sub.en) : quickName(context, s.homeQuick)),
                      onDeleted: () => s.browse(dept: sub != null ? s.homeDept : 'all'),
                      selected: true,
                      showCheckmark: false,
                    ),
                  ],
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Text(
                searching
                    ? context.t('ရှာဖွေမှု ရလဒ် (${list.length})', 'Search results (${list.length})')
                    : dept == null && !filtered
                    ? context.t('သင့်အတွက်', 'For you')
                    : context.t('ပစ္စည်း (${list.length})', 'Products (${list.length})'),
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          if (list.isEmpty)
            SliverToBoxAdapter(child: EmptyState(Icons.search_off_rounded, context.t('ရှာမတွေ့ပါ။', 'No products found.')))
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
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
        ],
      ),
    );
  }
}

/// A top department tab (white text on green, gold underline when on).
class _DeptTab extends StatelessWidget {
  final String label;
  final bool on;
  final VoidCallback onTap;
  const _DeptTab(this.label, this.on, this.onTap);
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(color: on ? Colors.white : Colors.white70, fontSize: 15, fontWeight: on ? FontWeight.w800 : FontWeight.w500),
          ),
          const SizedBox(height: 4),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 3,
            width: on ? 22 : 0,
            decoration: BoxDecoration(color: Brand.gold, borderRadius: BorderRadius.circular(2)),
          ),
        ],
      ),
    ),
  );
}

/// Banner slider on the Home "All" tab. Banners open real filters.
class _BannerSlider extends StatefulWidget {
  const _BannerSlider();
  @override
  State<_BannerSlider> createState() => _BannerSliderState();
}

class _BannerSliderState extends State<_BannerSlider> {
  final ctl = PageController();
  int page = 0;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (ctl.hasClients) ctl.animateToPage((page + 1) % 3, duration: const Duration(milliseconds: 450), curve: Curves.easeOut);
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.read(context);
    final banners = [
      (
        context.t('ပို့ခ အခမဲ့', 'Free delivery'),
        context.t('ဈေးဝယ်ပမာဏ ပြည့်လျှင် ပို့ခ အခမဲ့ ဆိုင်များ', 'Shops that deliver free over a set amount'),
        Icons.local_shipping_rounded,
        const [Color(0xFF0B5A34), Color(0xFF16907F)],
        () => s.browse(quick: 'free'),
      ),
      (
        context.t('မြန်မာ့ လက်မှုပစ္စည်း', 'Made in Myanmar'),
        context.t('လက်ဖြင့် ပြုလုပ်ထားသော ဒေသထွက် ပစ္စည်းများ', 'Handmade goods from local makers'),
        Icons.palette_rounded,
        const [Color(0xFFB5651D), Color(0xFFE09A2D)],
        () => s.browse(sub: 'o-hand'),
      ),
      (
        context.t('အော်ဒါဖြင့် လတ်လတ်ဆတ်ဆတ်', 'Fresh, made to order'),
        context.t('အိမ်လုပ် အစားအစာ နှင့် စိတ်ကြိုက် ပစ္စည်း', 'Homemade food and custom items'),
        Icons.bakery_dining_rounded,
        const [Color(0xFFD23A2E), Color(0xFFE86A9A)],
        () => s.browse(quick: 'order'),
      ),
    ];
    return Column(
      children: [
        SizedBox(
          height: 150,
          child: PageView(
            controller: ctl,
            onPageChanged: (i) => setState(() => page = i),
            children: [
              for (final (title, sub, icon, colours, go) in banners)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Material(
                    borderRadius: BorderRadius.circular(18),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: go,
                      child: Ink(
                        decoration: BoxDecoration(gradient: LinearGradient(colors: colours)),
                        padding: const EdgeInsets.fromLTRB(18, 14, 12, 14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    sub,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Colors.white, fontSize: 13),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                    decoration: BoxDecoration(color: Brand.gold, borderRadius: BorderRadius.circular(20)),
                                    child: Text(
                                      context.t('ကြည့်မည်', 'Shop now'),
                                      style: const TextStyle(fontWeight: FontWeight.w800, color: Brand.ink, fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(icon, color: Colors.white.withValues(alpha: .9), size: 64),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < banners.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == page ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(color: i == page ? Brand.green : Brand.line, borderRadius: BorderRadius.circular(3)),
              ),
          ],
        ),
      ],
    );
  }
}

/// Splits a label into at most two lines at the space nearest the middle.
List<String> _twoLines(String s) {
  final words = s.split(' ');
  if (words.length < 2) return [s];
  var best = 1, diff = 1 << 30;
  for (var i = 1; i < words.length; i++) {
    final d = (words.take(i).join(' ').length - words.skip(i).join(' ').length).abs();
    if (d < diff) (best, diff) = (i, d);
  }
  return [words.take(best).join(' '), words.skip(best).join(' ')];
}

/// Round category tile: product photo if there is one, else an icon.
class RoundTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color colour;
  final Widget? photo;
  final VoidCallback onTap;
  final double width;
  const RoundTile(this.label, this.icon, this.colour, this.photo, this.onTap, {super.key, this.width = 76});
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colour.withValues(alpha: .12),
                border: Border.all(color: colour.withValues(alpha: .25)),
              ),
              child: photo ?? Icon(icon, color: colour, size: 30),
            ),
            const SizedBox(height: 6),
            // Myanmar words must not break mid-syllable: split only at spaces, shrink to fit.
            for (final line in _twoLines(label))
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(line, maxLines: 1, softWrap: false, style: const TextStyle(fontSize: 12, height: 1.25)),
              ),
          ],
        ),
      ),
    ),
  );
}

class ProductCard extends StatelessWidget {
  final Product p;
  const ProductCard(this.p, {super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final sel = s.seller(p.sellerId)!;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductPage(p.id))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ProductImage(p, radius: 0),
                  if (p.stock < 1)
                    Container(
                      color: Colors.black38,
                      alignment: Alignment.center,
                      child: Tag(context.t('ကုန်သွားပြီ', 'Sold out'), colour: Colors.white),
                    ),
                  if (p.used) Positioned(left: 8, top: 8, child: Tag(context.t('အဟောင်း', 'Used'), colour: const Color(0xFF8A6100))),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      productName(context, p),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600, height: 1.3),
                    ),
                    const Spacer(),
                    Text(
                      p.priceVaries ? context.t('${ks(context, p.minPrice)} မှစ', 'from ${ks(context, p.minPrice)}') : ks(context, p.price),
                      style: const TextStyle(color: Brand.green, fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            sellerName(context, sel),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Brand.muted, fontSize: 12),
                          ),
                        ),
                        const SizedBox(width: 3),
                        const Icon(Icons.verified_rounded, size: 13, color: Brand.green),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
