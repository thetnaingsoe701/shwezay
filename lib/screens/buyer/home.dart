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
  String cat = 'all';
  String q = '';

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final query = q.trim().toLowerCase();
    final list = s.products.where((p) {
      if (!s.visible(p) || (cat != 'all' && p.category != cat)) return false;
      if (query.isEmpty) return true;
      final sel = s.seller(p.sellerId)!;
      return '${p.nameMm} ${p.nameEn} ${p.brand} ${sel.name} ${sel.nameMm}'.toLowerCase().contains(query);
    }).toList();
    final cartN = s.cartCount;
    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar(
          pinned: true,
          floating: true,
          backgroundColor: Brand.green,
          foregroundColor: Colors.white,
          titleSpacing: 16,
          title: Row(children: [
            const Logo(size: 34),
            const SizedBox(width: 10),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Zaeelink', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20)),
              Text(context.t('ယုံကြည်ရသော အွန်လိုင်းဈေး', 'Trusted online market'), style: const TextStyle(color: Brand.gold, fontSize: 12)),
            ]),
          ]),
          actions: [
            IconButton(
              onPressed: widget.openCart,
              icon: Badge(isLabelVisible: cartN > 0, label: Text('$cartN'), child: const Icon(Icons.shopping_cart_outlined, color: Colors.white)),
            ),
            Theme(data: Theme.of(context).copyWith(textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: Colors.white))), child: const LangButton()),
            const LogoutButton(color: Colors.white),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(64),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: TextField(
                onChanged: (v) => setState(() => q = v),
                decoration: InputDecoration(
                  hintText: context.t('ပစ္စည်း သို့မဟုတ် ဆိုင် ရှာရန်', 'Search products or shops'),
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: BorderSide.none),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Banner2(context.t('ငွေကို ရောင်းသူထံ တိုက်ရိုက် ပေးချေပါသည်။ Zaeelink က ငွေမကိုင်ပါ။', 'You pay the seller directly. Zaeelink never holds your money.'),
                tone: Tone.ok, icon: Icons.shield_outlined),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 96,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
              _CatTile(icon: Icons.apps_rounded, label: context.t('အားလုံး', 'All'), colour: Brand.green, on: cat == 'all', onTap: () => setState(() => cat = 'all')),
              for (final c in categories)
                _CatTile(icon: c.icon, label: context.mm ? c.mm : c.en, colour: c.colour, on: cat == c.id, onTap: () => setState(() => cat = c.id)),
            ]),
          ),
        ),
        if (list.isEmpty)
          SliverToBoxAdapter(child: EmptyState(Icons.search_off_rounded, context.t('ရှာမတွေ့ပါ။', 'No products found.')))
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 220, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: .62),
              delegate: SliverChildBuilderDelegate((c, i) => ProductCard(list[i]), childCount: list.length),
            ),
          ),
      ]),
    );
  }
}

class _CatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color colour;
  final bool on;
  final VoidCallback onTap;
  const _CatTile({required this.icon, required this.label, required this.colour, required this.on, required this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 78,
          child: Column(children: [
            const SizedBox(height: 6),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: on ? colour : colour.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: on ? Colors.white : colour),
            ),
            const SizedBox(height: 6),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, fontWeight: on ? FontWeight.w800 : FontWeight.w500)),
          ]),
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
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          AspectRatio(
            aspectRatio: 1,
            child: Stack(fit: StackFit.expand, children: [
              ProductImage(p, radius: 0),
              if (p.stock < 1)
                Container(
                  color: Colors.black38,
                  alignment: Alignment.center,
                  child: Tag(context.t('ကုန်သွားပြီ', 'Sold out'), colour: Colors.white),
                ),
              if (p.used) Positioned(left: 8, top: 8, child: Tag(context.t('အဟောင်း', 'Used'), colour: const Color(0xFF8A6100))),
            ]),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(productName(context, p), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, height: 1.3)),
                const Spacer(),
                Text(p.priceVaries ? context.t('${ks(context, p.minPrice)} မှစ', 'from ${ks(context, p.minPrice)}') : ks(context, p.price), style: const TextStyle(color: Brand.green, fontWeight: FontWeight.w800, fontSize: 15)),
                const SizedBox(height: 2),
                Row(children: [
                  Flexible(child: Text(sellerName(context, sel), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Brand.muted, fontSize: 12))),
                  const SizedBox(width: 3),
                  const Icon(Icons.verified_rounded, size: 13, color: Brand.green),
                ]),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
