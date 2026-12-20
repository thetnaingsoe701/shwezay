import 'package:material_ui/material_ui.dart';

import '../../app_state.dart';
import '../../data/models.dart';
import '../../data/seed.dart';
import '../../l10n.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class SalesReportPage extends StatefulWidget {
  const SalesReportPage({super.key});
  @override
  State<SalesReportPage> createState() => _SalesReportPageState();
}

class _SalesReportPageState extends State<SalesReportPage> {
  String period = 'month';
  DateTimeRange? range;

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final s = st.myShop!;
    final from = range == null ? '' : ymd(range!.start);
    final to = range == null ? '' : ymd(range!.end);
    bool inPeriod(Order o) => switch (period) {
      'all' => true,
      'prev' => o.created.startsWith(st.prevMonth),
      'custom' => range == null || (o.created.compareTo(from) >= 0 && o.created.compareTo(to) <= 0),
      _ => o.created.startsWith(st.month),
    };
    final mine = st.shopOrders(s.id).where(inPeriod).toList();
    final done = mine.where((o) => o.paid).toList();
    final pending = mine.where((o) => o.status != OrderStatus.cancelled && !o.paid).toList();
    final cancelled = mine.where((o) => o.status == OrderStatus.cancelled).length;
    final by = <String, (int, int)>{};
    for (final o in done) {
      for (final x in o.items) {
        final r = by[x.productId] ?? (0, 0);
        by[x.productId] = (r.$1 + x.qty, r.$2 + x.amount);
      }
    }
    final goods = done.fold(0, (a, o) => a + o.goods);
    final fees = done.fold(0, (a, o) => a + o.total) - goods;
    final items = by.values.fold(0, (a, r) => a + r.$1);
    final rows = st.products.where((p) => p.sellerId == s.id).map((p) => (p, by[p.id] ?? (0, 0))).toList()
      ..sort((a, b) {
        // sold-out first, then by amount
        final sa = a.$1.stock > 0 ? 1 : 0, sb = b.$1.stock > 0 ? 1 : 0;
        return sa != sb ? sa - sb : b.$2.$2 - a.$2.$2;
      });
    final label = switch (period) {
      'prev' => monthName(st.prevMonth, context.mm),
      'all' => context.t('အားလုံး', 'All time'),
      'custom' => range == null ? context.t('ရက်ရွေးရန်', 'Pick dates') : '$from – $to',
      _ => monthName(st.month, context.mm),
    };
    final text = [
      '${s.name} – Sales report ($label)',
      for (final (p, r) in rows.where((r) => r.$2.$1 > 0)) '${p.nameEn}: ${r.$1} pcs = ${digits(r.$2)} MMK${p.stock < 1 ? ' (sold out)' : ''}',
      'Goods: ${digits(goods)} MMK',
      'Delivery + COD: ${digits(fees)} MMK',
      'Total: ${digits(goods + fees)} MMK (${done.length} orders)',
    ].join('\n');

    Widget chip(String k, String l) => Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(l),
        selected: period == k,
        onSelected: (_) async {
          if (k == 'custom') {
            final r = await showDateRangePicker(
              context: context,
              firstDate: DateTime(2025),
              lastDate: st.now,
              initialDateRange: range ?? DateTimeRange(start: DateTime(st.now.year, st.now.month - 1, 1), end: st.now),
            );
            if (r == null) return;
            range = r;
          }
          setState(() => period = k);
        },
      ),
    );
    return Scaffold(
      appBar: pageBar(context, context.t('အရောင်းစာရင်း', 'Sales report')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                chip('month', monthName(st.month, context.mm)),
                chip('prev', monthName(st.prevMonth, context.mm)),
                chip('all', context.t('အားလုံး', 'All time')),
                chip('custom', period == 'custom' && range != null ? '$from – $to' : context.t('ရက်ရွေးရန်', 'Pick dates')),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            color: Brand.green,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.t('စုစုပေါင်း ရရှိငွေ', 'Total received'), style: const TextStyle(color: Colors.white70)),
                  Text(
                    ks(context, goods + fees),
                    style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 18,
                    runSpacing: 6,
                    children: [
                      _mini(context.t('ပစ္စည်းဖိုး', 'Goods'), ks(context, goods)),
                      _mini(context.t('ပို့ခ + COD', 'Delivery + COD'), ks(context, fees)),
                      _mini(context.t('ရောင်းရ', 'Items sold'), '$items · ${done.length} ${context.t('အော်ဒါ', 'orders')}'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (pending.isNotEmpty)
            Banner2(
              context.t(
                'ငွေမရသေးသော အော်ဒါ ${pending.length} ခု (${ks(context, pending.fold(0, (a, o) => a + o.total))}) မပါသေးပါ (ငွေစစ်ဆဲ သို့မဟုတ် COD/ဆိုင်ငွေ မရသေး)။',
                '${pending.length} order(s) not paid yet (${ks(context, pending.fold(0, (a, o) => a + o.total))}) are not counted: payment being checked, or cash not received yet.',
              ),
              tone: Tone.warn,
            ),
          if (cancelled > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                context.t('ပယ်ဖျက် အော်ဒါ $cancelled ခု မထည့်ပါ။', '$cancelled cancelled order(s) not counted.'),
                style: const TextStyle(color: Brand.muted),
              ),
            ),
          Section(
            title: context.t('ပစ္စည်းအလိုက်', 'By product'),
            children: [
              for (final (p, r) in rows)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: SizedBox(width: 44, height: 44, child: ProductImage(p, radius: 8)),
                  title: Text(productName(context, p), maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(
                    p.stock < 1 ? context.t('ကုန်ပြီ', 'Sold out') : '${context.t('လက်ကျန်', 'Left')} ${p.stock}',
                    style: TextStyle(color: p.stock < 1 ? Brand.red : Brand.muted),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(ks(context, r.$2), style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text('× ${r.$1}', style: const TextStyle(color: Brand.muted)),
                    ],
                  ),
                ),
              const Divider(),
              KV(context.t('စုစုပေါင်း', 'Total'), '${ks(context, goods)} · $items', bold: true),
            ],
          ),
          Banner2(
            context.t(
              'ငွေများ သင့် wallet ထဲ တိုက်ရိုက်ဝင်ပြီးဖြစ်သည်။ ဤစာရင်းကို KPay/WavePay မှတ်တမ်းနှင့် တိုက်စစ်ရန် သုံးပါ။',
              'The money already went straight to your wallet. Use this to check against your KPay/WavePay history.',
            ),
            tone: Tone.ok,
          ),
          FilledButton.icon(
            onPressed: () => copyText(context, text),
            icon: const Icon(Icons.copy_rounded),
            label: Text(context.t('စာရင်း ကူးရန်', 'Copy summary')),
          ),
        ],
      ),
    );
  }

  Widget _mini(String k, String v) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(k, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      Text(
        v,
        style: const TextStyle(color: Brand.gold, fontWeight: FontWeight.w700),
      ),
    ],
  );
}
