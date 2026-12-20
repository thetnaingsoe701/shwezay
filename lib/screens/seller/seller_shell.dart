import 'package:material_ui/material_ui.dart';

import '../../app_state.dart';
import '../../data/models.dart';
import '../../l10n.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../buyer/orders.dart';
import '../common/legal.dart';
import 'edit_product.dart';
import 'sales_report.dart';
import 'shop_settings.dart';

class SellerShell extends StatefulWidget {
  const SellerShell({super.key});
  @override
  State<SellerShell> createState() => _SellerShellState();
}

class _SellerShellState extends State<SellerShell> {
  int tab = 0;

  @override
  void initState() {
    super.initState();
    guideOnce(context, Role.seller);
  }

  void go(int i) => setState(() => tab = i);

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final toCheck = s.shopOrders(s.sellerId!).where((o) => o.status == OrderStatus.checking).length;
    return HomeTab(
      goHome: () => go(0),
      child: Scaffold(
        body: IndexedStack(
          index: tab,
          children: [
            Dashboard(openOrders: () => go(2)),
            const MyProducts(),
            const ShopOrders(),
            const ShopSettings(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: go,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.space_dashboard_outlined),
              selectedIcon: const Icon(Icons.space_dashboard),
              label: context.t('အကျဉ်း', 'Dashboard'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.inventory_2_outlined),
              selectedIcon: const Icon(Icons.inventory_2),
              label: context.t('ပစ္စည်း', 'Products'),
            ),
            NavigationDestination(
              icon: Badge(isLabelVisible: toCheck > 0, label: Text('$toCheck'), child: const Icon(Icons.receipt_long_outlined)),
              selectedIcon: const Icon(Icons.receipt_long),
              label: context.t('အော်ဒါ', 'Orders'),
            ),
            NavigationDestination(icon: const Icon(Icons.storefront_outlined), selectedIcon: const Icon(Icons.storefront), label: context.t('ဆိုင်', 'Shop')),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value, label;
  final bool highlight;
  final IconData icon;
  const _Stat(this.value, this.label, this.icon, {this.highlight = false});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: highlight ? Brand.green : Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: highlight ? Brand.green : Brand.line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: highlight ? Brand.gold : Brand.green, size: 22),
        const Spacer(),
        FittedBox(
          child: Text(
            value,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: highlight ? Colors.white : Brand.ink),
          ),
        ),
        Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 12, color: highlight ? Colors.white70 : Brand.muted),
        ),
      ],
    ),
  );
}

/// Current sales: today and this month, paid orders only (goods amount).
class _SalesCard extends StatelessWidget {
  final Seller shop;
  const _SalesCard({required this.shop});
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final mine = st.shopOrders(shop.id);
    (int, int, int) sum(String prefix) {
      final list = mine.where((o) => o.paid && o.created.startsWith(prefix));
      return (list.fold(0, (a, o) => a + o.goods), list.length, list.fold(0, (a, o) => a + o.delivery + o.codFee));
    }

    final (dayAmt, dayN, _) = sum(st.today);
    final (monAmt, monN, monShip) = sum(st.month);
    final pending = mine.where((o) => o.status != OrderStatus.cancelled && !o.paid);
    final pendAmt = pending.fold(0, (a, o) => a + o.goods);
    const white70 = TextStyle(color: Colors.white70, fontSize: 13);
    Widget col(String label, int amt, int n) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: white70),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              ks(context, amt),
              style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800),
            ),
          ),
          Text(
            context.t('အော်ဒါ $n ခု', '$n order${n == 1 ? '' : 's'}'),
            style: const TextStyle(color: Brand.gold, fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
    return Material(
      color: Brand.green,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SalesReportPage())),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.trending_up_rounded, color: Brand.gold),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      context.t('လက်ရှိ ရောင်းရငွေ', 'Current sales'),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
                    ),
                  ),
                  Text(context.t('အသေးစိတ်', 'Details'), style: white70),
                  const Icon(Icons.chevron_right, color: Colors.white70),
                ],
              ),
              const SizedBox(height: 12),
              Row(children: [col(context.t('ယနေ့', 'Today'), dayAmt, dayN), col(context.t('ဒီလ', 'This month'), monAmt, monN)]),
              const Divider(color: Colors.white24, height: 22),
              Text(
                context.t(
                  'ပစ္စည်းတန်ဖိုးသာ (ငွေရပြီး အော်ဒါ)။ ဒီလ ပို့ခ/COD ${ks(context, monShip)} သီးသန့်။',
                  'Goods only, paid orders. Delivery/COD fees this month: ${ks(context, monShip)} extra.',
                ),
                style: white70,
              ),
              if (pending.isNotEmpty)
                Text(
                  context.t('ငွေမရသေး: ${pending.length} ခု · ${ks(context, pendAmt)}', 'Not paid yet: ${pending.length} · ${ks(context, pendAmt)}'),
                  style: const TextStyle(color: Brand.gold, fontSize: 13),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class Dashboard extends StatelessWidget {
  final VoidCallback openOrders;
  const Dashboard({super.key, required this.openOrders});
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final s = st.myShop!;
    final mine = st.shopOrders(s.id);
    final check = mine.where((o) => o.status == OrderStatus.checking).length;
    final ship = mine.where((o) => o.status == OrderStatus.confirmed).length;
    final listed = st.listedIn(s.id, st.month);
    final products = st.products.where((p) => p.sellerId == s.id).toList();
    final soldOut = products.where((p) => p.stock < 1).toList();
    final low = products.where((p) => p.stock > 0 && p.stock < 3).toList();
    (int, int) sold(String pid) {
      var q = 0, m = 0;
      for (final o in mine.where((o) => o.paid)) {
        for (final x in o.items.where((x) => x.productId == pid)) {
          q += x.qty;
          m += x.amount;
        }
      }
      return (q, m);
    }

    Widget productRow(Product product, String sub, String action) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: SizedBox(width: 52, height: 52, child: ProductImage(product)),
      title: Text(productName(context, product), maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(sub),
      trailing: OutlinedButton(
        style: OutlinedButton.styleFrom(minimumSize: const Size(60, 38)),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EditProductPage(productId: product.id))),
        child: Text(action),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Flexible(child: Text(sellerName(context, s))),
            const SizedBox(width: 6),
            verifiedIcon,
          ],
        ),
        actions: const [LangButton(), LogoutButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SalesCard(shop: s),
          const SizedBox(height: 12),
          if (st.feesOn && s.listingsPaused)
            Banner2(
              context.t(
                'ငွေတောင်းခံလွှာ မပေးရသေး၍ ပစ္စည်းအသစ်တင်ခွင့် ခေတ္တပိတ်ထားသည်။ ပေးပြီးပါက admin ထံ screenshot ပို့ပါ။',
                'New listings are paused because an invoice is unpaid. Send your payment screenshot to admin to restore.',
              ),
              tone: Tone.danger,
            ),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.45,
            children: [
              _Stat('$check', context.t('ငွေစစ်ရန် အော်ဒါ', 'Payments to check'), Icons.fact_check_outlined, highlight: true),
              _Stat('$ship', context.t('ပို့ရန် အော်ဒါ', 'To ship'), Icons.local_shipping_outlined),
              _Stat(
                '${products.where((p) => !p.hidden && !p.hiddenByAdmin && p.stock > 0).length}',
                context.t('ရောင်းနေသော ပစ္စည်း', 'Products on sale'),
                Icons.inventory_2_outlined,
              ),
              _Stat(ks(context, listed * 100), context.t('ဒီလ ကြေး · ပစ္စည်း $listed ခု', 'Fee this month · $listed listed'), Icons.receipt_outlined),
            ],
          ),
          const SizedBox(height: 12),
          Banner2(
            context.t('ရောင်းရငွေ အားလုံး သင့် wallet ထဲသို့ တိုက်ရိုက် ဝင်ပါသည်။', 'All sales money goes straight into your own wallet.'),
            tone: Tone.ok,
          ),
          if (check > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: Brand.gold, foregroundColor: Brand.ink),
                onPressed: openOrders,
                icon: const Icon(Icons.notifications_active_outlined),
                label: Text(context.t('ငွေစစ်ရန် $check ခု ရှိသည်', '$check payment(s) to check')),
              ),
            ),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SalesReportPage())),
            icon: const Icon(Icons.bar_chart_rounded),
            label: Text(context.t('အရောင်းစာရင်း နှင့် စုစုပေါင်း', 'Sales report and totals')),
          ),
          const SizedBox(height: 12),
          if (soldOut.isNotEmpty)
            Section(
              title: context.t('ကုန်သွားပြီ', 'Sold out'),
              children: [
                for (final p in soldOut)
                  Builder(
                    builder: (_) {
                      final (q, m) = sold(p.id);
                      return productRow(
                        p,
                        context.t('$q ခု ရောင်းရ · စုစုပေါင်း ${ks(context, m)}', '$q sold · total ${ks(context, m)}'),
                        context.t('ထပ်ဖြည့်', 'Restock'),
                      );
                    },
                  ),
              ],
            ),
          Section(
            title: context.t('လက်ကျန်နည်းနေသည်', 'Low stock'),
            children: [
              if (low.isEmpty) Text(context.t('မရှိပါ', 'None'), style: const TextStyle(color: Brand.muted)),
              for (final p in low) productRow(p, '${context.t('လက်ကျန်', 'Stock')} ${p.stock}', context.t('ပြင်ရန်', 'Edit')),
            ],
          ),
        ],
      ),
    );
  }
}

class MyProducts extends StatelessWidget {
  const MyProducts({super.key});
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final s = st.myShop!;
    final list = st.products.where((p) => p.sellerId == s.id).toList();
    return Scaffold(
      appBar: AppBar(title: Text(context.t('ကျွန်ုပ်၏ ပစ္စည်းများ', 'My products')), actions: const [LangButton()]),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: st.feesOn && s.listingsPaused ? Brand.line : Brand.gold,
        foregroundColor: Brand.ink,
        onPressed: st.feesOn && s.listingsPaused
            ? () => toast(context, context.t('ပစ္စည်းအသစ်တင်ခွင့် ခေတ္တပိတ်ထားသည်', 'New listings are paused'))
            : () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProductPage())),
        icon: const Icon(Icons.add),
        label: Text(context.t('ပစ္စည်းအသစ်', 'Add product')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Banner2(
            st.feesOn
                ? context.t(
                    'တင်တိုင်း 100 ကျပ်၊ လကုန် ငွေတောင်းခံလွှာ ထဲ ထည့်ပေါင်းသည်။ App ထဲတွင် ပေးရန် မလိုပါ။',
                    '100 MMK per new listing, added to your monthly invoice. Nothing to pay in the app.',
                  )
                : context.t('ပစ္စည်းတင်ခြင်း အခမဲ့ ဖြစ်သည်။ ကြေး မရှိပါ။', 'Listing products is free. No fees.'),
          ),
          if (list.isEmpty) EmptyState(Icons.inventory_2_outlined, context.t('ပစ္စည်းမရှိသေးပါ', 'No products yet')),
          for (final p in list)
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(10),
                leading: SizedBox(width: 60, height: 60, child: ProductImage(p)),
                title: Text(
                  productName(context, p),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        p.priceVaries ? context.t('${ks(context, p.minPrice)} မှစ', 'from ${ks(context, p.minPrice)}') : ks(context, p.price),
                        style: const TextStyle(color: Brand.green, fontWeight: FontWeight.w700),
                      ),
                      Tag('${context.t('လက်ကျန်', 'Stock')} ${p.stock}', colour: p.stock < 1 ? Brand.red : Brand.muted),
                      if (p.hiddenByAdmin)
                        Tag(context.t('အက်ဒမင် ဖျောက်ထား', 'Hidden by admin'), colour: Brand.red)
                      else if (p.hidden)
                        Tag(context.t('ဖျောက်ထား', 'Hidden'), colour: Brand.muted),
                    ],
                  ),
                ),
                trailing: const Icon(Icons.edit_outlined),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EditProductPage(productId: p.id))),
              ),
            ),
        ],
      ),
    );
  }
}

class ShopOrders extends StatefulWidget {
  const ShopOrders({super.key});
  @override
  State<ShopOrders> createState() => _ShopOrdersState();
}

class _ShopOrdersState extends State<ShopOrders> {
  String f = 'check';
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final mine = st.shopOrders(st.sellerId!);
    final groups = {
      'check': [OrderStatus.checking, OrderStatus.notFound],
      'ship': [OrderStatus.confirmed],
      'shipped': [OrderStatus.shipped],
      'done': [OrderStatus.delivered, OrderStatus.cancelled],
    };
    final labels = {
      'check': context.t('ငွေစစ်ရန်', 'To check'),
      'ship': context.t('ပို့ရန်', 'To ship'),
      'shipped': context.t('ပို့ပြီး/လာယူရန်', 'Shipped'),
      'done': context.t('ပြီးဆုံး', 'Done'),
    };
    final list = mine.where((o) => groups[f]!.contains(o.status)).toList();
    return Scaffold(
      appBar: AppBar(title: Text(context.t('အော်ဒါများ', 'Orders')), actions: const [LangButton()]),
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
              children: [
                for (final k in groups.keys)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text('${labels[k]} (${mine.where((o) => groups[k]!.contains(o.status)).length})'),
                      selected: f == k,
                      onSelected: (_) => setState(() => f = k),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? EmptyState(Icons.inbox_outlined, context.t('မရှိပါ', 'Nothing here'))
                : ListView(padding: const EdgeInsets.all(16), children: [for (final o in list) OrderTile(o, asSeller: true)]),
          ),
        ],
      ),
    );
  }
}
