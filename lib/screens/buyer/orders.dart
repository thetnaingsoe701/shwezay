import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app_state.dart';
import '../../data/models.dart';
import '../../l10n.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../common/legal.dart';
import 'checkout.dart';

class MyOrdersPage extends StatelessWidget {
  const MyOrdersPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final list = s.myOrders;
    return Scaffold(
      appBar: AppBar(title: Text(context.t('ကျွန်ုပ်၏ အော်ဒါများ', 'My orders')), actions: const [LangButton()]),
      body: list.isEmpty
          ? EmptyState(Icons.receipt_long_outlined, context.t('အော်ဒါ မရှိသေးပါ', 'No orders yet'))
          : ListView(padding: const EdgeInsets.all(16), children: [for (final o in list) OrderTile(o, asSeller: false)]),
    );
  }
}

class OrderTile extends StatelessWidget {
  final Order o;
  final bool asSeller;
  const OrderTile(this.o, {super.key, required this.asSeller});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final sel = s.seller(o.sellerId);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OrderPage(o.id, asSeller: asSeller))),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${o.id} · ${asSeller ? o.buyerName : (sel == null ? '' : sellerName(context, sel))}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  StatusPill(o),
                ],
              ),
              const SizedBox(height: 6),
              Text(o.items.map((x) => '${itemName(context, x)} × ${x.qty}').join(', '), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Text(
                '${o.created} · ${methodName(context, o.method)}${o.pickup ? ' · ${context.t('ကိုယ်တိုင်လာယူ', 'Self-collection')}' : ''}',
                style: const TextStyle(color: Brand.muted, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                ks(context, o.total),
                style: const TextStyle(fontWeight: FontWeight.w800, color: Brand.green),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One order. Buyers and sellers see different actions.
class OrderPage extends StatefulWidget {
  final String id;
  final bool asSeller;
  const OrderPage(this.id, {super.key, required this.asSeller});
  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  String? newProof;
  final txn = TextEditingController();
  final code = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final o = s.order(widget.id);
    if (o == null) return Scaffold(appBar: pageBar(context, ''), body: const EmptyState(Icons.search_off, '—'));
    if (txn.text.isEmpty) txn.text = o.txn;
    final sel = s.seller(o.sellerId)!;
    final seller = widget.asSeller;
    final level = switch (o.status) {
      OrderStatus.checking || OrderStatus.notFound => 1,
      OrderStatus.confirmed => 2,
      OrderStatus.shipped => 3,
      OrderStatus.delivered => 4,
      OrderStatus.cancelled => 0,
    };
    final steps = [
      context.t('အော်ဒါ တင်ပြီး', 'Ordered'),
      switch (o.method) {
        PayMethod.shop => context.t('ဆိုင်တွင်ပေးမည်', 'Pay at shop'),
        PayMethod.cod => context.t('COD လက်ခံ', 'COD accepted'),
        _ => context.t('ငွေအတည်ပြု', 'Paid'),
      },
      o.pickup ? context.t('လာယူနိုင်ပြီ', 'Ready') : context.t('ပို့ပြီး', 'Shipped'),
      o.pickup ? context.t('ယူပြီး', 'Collected') : context.t('ရောက်ပြီ', 'Delivered'),
    ];
    return Scaffold(
      appBar: pageBar(context, o.id),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              StatusPill(o),
              const Spacer(),
              Text(o.created, style: const TextStyle(color: Brand.muted)),
            ],
          ),
          if (o.status != OrderStatus.cancelled) _Timeline(steps: steps, level: level),
          Section(
            children: [
              for (final x in o.items) KV('${itemName(context, x)}${x.variant.isEmpty ? '' : ' (${x.variant})'} × ${x.qty}', ks(context, x.amount)),
              const Divider(),
              KV(shipLabel(context, o), ks(context, o.delivery)),
              if (shipNoteText(context, o).isNotEmpty) KV('', shipNoteText(context, o)),
              if (o.codFee > 0) KV('COD fee', ks(context, o.codFee)),
              const Divider(),
              KV(context.t('စုစုပေါင်း', 'Total'), ks(context, o.total), big: true),
            ],
          ),
          Section(
            children: [
              if (seller) ...[
                KV(context.t('ဝယ်သူ', 'Buyer'), o.buyerName),
                if (o.buyerPhone.isNotEmpty && o.buyerPhone != '—')
                  Row(
                    children: [
                      Expanded(child: KV(context.t('ဖုန်း', 'Phone'), o.buyerPhone)),
                      if (looksLikePhone(o.buyerPhone)) ...[
                        IconButton(
                          tooltip: context.t('ဖုန်းခေါ်မည်', 'Call'),
                          onPressed: () => launchUrl(Uri.parse('tel:${normPhone(o.buyerPhone)}')).catchError((_) => false),
                          icon: const Icon(Icons.call_outlined),
                        ),
                        IconButton(
                          tooltip: context.t('ကူးမည်', 'Copy'),
                          onPressed: () => copyText(context, normPhone(o.buyerPhone)),
                          icon: const Icon(Icons.copy_rounded),
                        ),
                      ],
                    ],
                  ),
                if (o.buyerRefund.isNotEmpty) KV(context.t('ငွေပြန်အမ်းရန် wallet', 'Refund wallet'), o.buyerRefund),
                if (o.buyerKpayQr != null || o.buyerWaveQr != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Wrap(
                      spacing: 12,
                      children: [
                        for (final (img, l) in [(o.buyerKpayQr, 'KPay QR'), (o.buyerWaveQr, 'WavePay QR')])
                          if (img != null)
                            Column(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Img64(img, width: 90, height: 90, fit: BoxFit.contain),
                                ),
                                Text(l, style: const TextStyle(fontSize: 12)),
                              ],
                            ),
                      ],
                    ),
                  ),
              ] else
                KV(context.t('ရောင်းသူ', 'Seller'), '${sellerName(context, sel)} · ${sel.phone}'),
              KV(context.t('လိပ်စာ', 'Address'), o.address),
              KV(context.t('ငွေပေးချေမှု', 'Payment'), '${methodName(context, o.method)}${o.txn.isNotEmpty ? ' · ••••${o.txn}' : ''}'),
              if (o.proof != null && newProof == null) ...[
                const SizedBox(height: 8),
                Text(context.t('ငွေလွှဲ screenshot', 'Payment screenshot'), style: const TextStyle(color: Brand.muted)),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: o.proof == 'sample'
                      ? SampleProof(total: o.total, to: (sel.wallet(o.method.name) ?? sel.kpay ?? sel.wave)?.name ?? sel.owner, txn: o.txn)
                      : GestureDetector(
                          onTap: () => showDialog(
                            context: context,
                            builder: (_) => Dialog(
                              child: InteractiveViewer(child: Img64(o.proof!, fit: BoxFit.contain)),
                            ),
                          ),
                          child: ClipRRect(borderRadius: BorderRadius.circular(10), child: Img64(o.proof!, width: 160, height: 220)),
                        ),
                ),
              ],
            ],
          ),
          if (o.pickup && !seller && ![OrderStatus.delivered, OrderStatus.cancelled].contains(o.status))
            Section(
              title: context.t('လာယူရမည့်နေရာ', 'Collect from'),
              children: [
                Text(sel.pickupAddress),
                Text([sel.pickupHours, sel.pickupNote, sel.phone].where((x) => x.isNotEmpty).join(' · '), style: const TextStyle(color: Brand.muted)),
                if (o.status != OrderStatus.shipped)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      context.t(
                        'Pickup code: ${o.pickupCode} · ရောင်းသူက အဆင်သင့်ဟု ပြောမှ လာပါ',
                        'Pickup code: ${o.pickupCode} · Come when the seller marks it ready',
                      ),
                    ),
                  ),
              ],
            ),
          ..._actions(context, s, o),
          const SizedBox(height: 8),
          if (o.status != OrderStatus.cancelled)
            OutlinedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VoucherPage(o.id))),
              icon: const Icon(Icons.receipt_outlined),
              label: Text(context.t('ဘောက်ချာ ကြည့်ရန်', 'View voucher')),
            ),
          if (!seller)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: Brand.red),
                onPressed: () => showReport(context, aboutProduct: false, target: o.sellerId),
                icon: const Icon(Icons.flag_outlined, size: 18),
                label: Text(context.t('ပြဿနာ တိုင်ကြားရန်', 'Report a problem')),
              ),
            ),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(context.t('မှတ်တမ်း', 'History')),
            children: [
              for (final l in o.log.reversed)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.circle, size: 8, color: Brand.green),
                  title: Text(l.text),
                  subtitle: Text(l.date),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// Seller: how was it sent? (optional) + tracking number or rider phone.
  Future<void> _shipSheet(BuildContext context, AppState s, Order o) async {
    var courier = '';
    final track = TextEditingController();
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(c).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.t('ဘယ်လို ပို့ပါသလဲ', 'How did you send it?'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              Text(context.t('မရွေးလည်း ရပါသည်', 'Optional'), style: const TextStyle(color: Brand.muted)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final id in couriers)
                    ChoiceChip(label: Text(courierName(context, id)), selected: courier == id, onSelected: (v) => set(() => courier = v ? id : '')),
                ],
              ),
              const SizedBox(height: 12),
              Field(
                courier == 'rider' || courier == 'gate'
                    ? context.t('ပို့သူ/ကားဂိတ် ဖုန်း (မထည့်လည်းရ)', 'Rider or gate phone (optional)')
                    : context.t('Tracking နံပါတ် (မထည့်လည်းရ)', 'Tracking number (optional)'),
                track,
              ),
              FilledButton(
                onPressed: () {
                  s.ship(o, courier: courier, tracking: track.text);
                  Navigator.pop(c);
                  toast(context, context.t('ပို့ပြီးကြောင်း ဝယ်သူကို အကြောင်းကြားပြီး', 'Buyer told it\'s on the way'));
                },
                child: Text(context.t('ပို့ပြီ', 'Shipped')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _actions(BuildContext context, AppState s, Order o) {
    final seller = widget.asSeller;
    Widget btn(String t, VoidCallback f, {bool danger = false, bool outline = false}) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: outline
          ? OutlinedButton(onPressed: f, child: Text(t))
          : FilledButton(
              style: danger ? FilledButton.styleFrom(backgroundColor: Brand.red) : null,
              onPressed: f,
              child: Text(t),
            ),
    );
    if (seller) {
      switch (o.status) {
        case OrderStatus.checking:
          return [
            Banner2(
              context.t(
                'သင့် ${methodName(context, o.method)} app ထဲတွင် ${ks(context, o.total)} ဝင်/မဝင် နှင့် ငွေလွှဲ အမှတ် ••••${o.txn} ကို စစ်ပါ။',
                'Open your ${methodName(context, o.method)} app and check that ${ks(context, o.total)} arrived with transaction ••••${o.txn}.',
              ),
              tone: Tone.warn,
            ),
            Row(
              children: [
                Expanded(child: btn(context.t('ငွေရပြီ', 'Payment received'), () => s.setStatus(o, OrderStatus.confirmed))),
                const SizedBox(width: 10),
                Expanded(child: btn(context.t('ငွေမဝင်ပါ', 'Not received'), () => s.setStatus(o, OrderStatus.notFound), danger: true)),
              ],
            ),
          ];
        case OrderStatus.confirmed:
          return [
            btn(
              o.pickup ? context.t('လာယူနိုင်ပြီဟု အကြောင်းကြားမည်', 'Mark ready for collection') : context.t('ပို့ပြီးကြောင်း မှတ်မည်', 'Mark as shipped'),
              () => o.pickup ? s.setStatus(o, OrderStatus.shipped) : _shipSheet(context, s, o),
            ),
          ];
        case OrderStatus.shipped when o.pickup:
          return [
            const SizedBox(height: 8),
            Field(context.t('ဝယ်သူ၏ လာယူရန် ကုဒ် (ဂဏန်း ၄ လုံး)', 'Buyer\'s pickup code (4 digits)'), code, keyboard: TextInputType.number, maxLength: 4),
            btn(o.method == PayMethod.shop ? context.t('ငွေသားရပြီး ပေးအပ်ပြီ', 'Cash received, handed over') : context.t('ပေးအပ်ပြီ', 'Handed over'), () {
              if (okOr(context, s.handOver(o, code.text))) toast(context, context.t('ပေးအပ်ပြီး', 'Handed over'));
            }),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Brand.red),
              onPressed: () async {
                if (await confirm(
                  context,
                  title: context.t('အော်ဒါ ပယ်ဖျက်မည်လား', 'Cancel this order?'),
                  body: context.t('၃ ရက်အတွင်း မလာယူ၍ ပယ်ဖျက်ပြီး လက်ကျန် ပြန်ထည့်မည်။', 'Not collected in 3 days. The stock goes back.'),
                  ok: context.t('ပယ်ဖျက်မည်', 'Cancel order'),
                  danger: true,
                )) {
                  s.notCollected(o);
                }
              },
              child: Text(context.t('၃ ရက်အတွင်း မလာယူ၍ ပယ်ဖျက်မည်', 'Cancel: not collected in 3 days')),
            ),
          ];
        case OrderStatus.shipped:
          return [
            if (o.courier.isNotEmpty || o.tracking.isNotEmpty) _ShipInfo(o),
            btn(
              o.method == PayMethod.cod
                  ? context.t('ရောက်ပြီ၊ ငွေသားရပြီ', 'Delivered, cash received')
                  : context.t('ရောက်ပြီးကြောင်း မှတ်မည်', 'Mark delivered'),
              () => s.setStatus(o, OrderStatus.delivered),
            ),
          ];
        default:
          return [];
      }
    }
    // buyer
    final proofEditor = <Widget>[
      ProofPicker(
        proof: newProof,
        sample: SampleProof(total: o.total, to: '', txn: txn.text),
        onPicked: (v) => setState(() => newProof = v),
      ),
      Field(context.t('ငွေလွှဲ အမှတ် နောက်ဆုံး ၆ လုံး', 'Last 6 digits of the transaction number'), txn, keyboard: TextInputType.number, maxLength: 6),
    ];
    switch (o.status) {
      case OrderStatus.checking:
        return [
          if (!o.cash)
            Section(
              title: context.t('ငွေလွှဲအထောက်အထား ပြင်ရန်', 'Fix payment proof'),
              children: [
                Text(
                  context.t('ပုံမှား/မရှင်းရင် ရောင်းသူ မစစ်ခင် ပြောင်းနိုင်ပါသည်။', 'Wrong or unclear? Change it before the seller checks.'),
                  style: const TextStyle(color: Brand.muted),
                ),
                const SizedBox(height: 10),
                ...proofEditor,
                FilledButton(
                  onPressed: () {
                    if (okOr(context, s.updateProof(o, newProof, txn.text))) {
                      setState(() => newProof = null);
                      toast(context, context.t('သိမ်းပြီး၊ ရောင်းသူ ပြန်စစ်ပါမည်', 'Saved. The seller will check the new proof'));
                    }
                  },
                  child: Text(context.t('ပြင်ဆင်ချက် သိမ်းမည်', 'Save changes')),
                ),
              ],
            ),
          btn(context.t('အော်ဒါ ပယ်ဖျက်မည်', 'Cancel order'), () async {
            if (await confirm(
              context,
              title: context.t('အော်ဒါ ပယ်ဖျက်မည်လား', 'Cancel this order?'),
              body: context.t('ငွေပေးပြီးသားဆိုလျှင် ရောင်းသူထံ ငွေပြန်တောင်းရပါမည်။', 'If you already paid, ask the seller to send it back.'),
              ok: context.t('ပယ်ဖျက်မည်', 'Cancel order'),
              danger: true,
            )) {
              s.setStatus(o, OrderStatus.cancelled);
            }
          }, outline: true),
        ];
      case OrderStatus.notFound:
        return [
          Banner2(
            context.t(
              'ရောင်းသူက သင့်ငွေကို မတွေ့ပါ။ Screenshot နှင့် ငွေလွှဲ အမှတ် နံပါတ် ပြန်စစ်ပြီး ထပ်ပို့ပါ။',
              'The seller could not find your payment. Check the screenshot and transaction number, then send again.',
            ),
            tone: Tone.danger,
          ),
          ...proofEditor,
          btn(context.t('ထပ်ပို့မည်', 'Send again'), () {
            if (okOr(context, s.updateProof(o, newProof, txn.text))) {
              setState(() => newProof = null);
              toast(context, context.t('ထပ်ပို့ပြီး', 'Sent again'));
            }
          }),
        ];
      case OrderStatus.shipped when o.pickup:
        return [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: Brand.green, borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                Text(context.t('ဆိုင်တွင် ဤ code ကို ပြပါ', 'Show this code at the shop'), style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 6),
                Text(
                  o.pickupCode,
                  style: const TextStyle(color: Brand.gold, fontSize: 44, fontWeight: FontWeight.w800, letterSpacing: 10),
                ),
              ],
            ),
          ),
        ];
      case OrderStatus.shipped:
        return [
          if (o.courier.isNotEmpty || o.tracking.isNotEmpty) _ShipInfo(o),
          btn(context.t('ပစ္စည်းရပြီ', 'I received it'), () => s.setStatus(o, OrderStatus.delivered)),
        ];
      case OrderStatus.delivered when o.review == null:
        return [
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: Brand.gold, foregroundColor: Brand.ink),
              onPressed: () => _rate(context, s, o),
              icon: const Icon(Icons.star_rounded),
              label: Text(context.t('ရောင်းသူကို အဆင့်သတ်မှတ်မည်', 'Rate the seller')),
            ),
          ),
        ];
      case OrderStatus.delivered:
        return [
          Section(
            children: [
              Text('★' * o.review!.stars, style: const TextStyle(color: Brand.gold, fontSize: 22)),
              if (o.review!.text.isNotEmpty) Text(o.review!.text),
            ],
          ),
        ];
      default:
        return [];
    }
  }

  Future<void> _rate(BuildContext context, AppState s, Order o) async {
    var stars = 5;
    final text = TextEditingController();
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(c).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.t('ရောင်းသူကို အဆင့်သတ်မှတ်ရန်', 'Rate the seller'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 1; i <= 5; i++)
                    IconButton(
                      iconSize: 40,
                      onPressed: () => set(() => stars = i),
                      icon: Icon(i <= stars ? Icons.star_rounded : Icons.star_outline_rounded, color: Brand.gold),
                    ),
                ],
              ),
              Field(context.t('မှတ်ချက်', 'Comment'), text, maxLines: 3),
              FilledButton(
                onPressed: () {
                  s.review(o, stars, text.text.trim());
                  Navigator.pop(c);
                  toast(context, context.t('ကျေးဇူးတင်ပါသည်', 'Thank you'));
                },
                child: Text(context.t('ပို့မည်', 'Submit')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  final List<String> steps;
  final int level;
  const _Timeline({required this.steps, required this.level});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 16),
    child: Row(
      children: [
        for (var i = 0; i < steps.length; i++)
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: Container(height: 3, color: i == 0 ? Colors.transparent : (i < level ? Brand.green : Brand.line))),
                    CircleAvatar(
                      radius: 11,
                      backgroundColor: i < level ? Brand.green : Brand.line,
                      child: i < level ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
                    ),
                    Expanded(child: Container(height: 3, color: i == steps.length - 1 ? Colors.transparent : (i + 1 < level ? Brand.green : Brand.line))),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  steps[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, fontWeight: i < level ? FontWeight.w700 : FontWeight.w400, color: i < level ? Brand.ink : Brand.muted),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

/// A receipt for one order that buyer and seller can copy into Viber.
class VoucherPage extends StatelessWidget {
  final String id;
  const VoucherPage(this.id, {super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final o = s.order(id)!;
    final sel = s.seller(o.sellerId)!;
    final (stamp, colour) = o.status == OrderStatus.cancelled
        ? (context.t('ပယ်ဖျက်ပြီး', 'CANCELLED'), Brand.red)
        : o.paid
        ? (context.t('ငွေရပြီး', 'PAID'), Brand.green)
        : o.method == PayMethod.shop
        ? (context.t('ဆိုင်တွင် ပေးမည်', 'PAY AT SHOP'), const Color(0xFFB07A00))
        : o.method == PayMethod.cod
        ? (context.t('ပစ္စည်းရောက်ငွေချေ', 'PAY ON DELIVERY'), const Color(0xFFB07A00))
        : (context.t('ငွေစစ်ဆဲ', 'PAYMENT NOT CONFIRMED'), const Color(0xFFB07A00));
    final vno = 'V-${o.id.substring(3)}';
    final text = [
      '${sel.name} – Voucher $vno',
      'Date: ${o.created}',
      'Buyer: ${o.buyerName}',
      for (final x in o.items) '${x.nameEn}${x.variant.isEmpty ? '' : ' (${x.variant})'} ${x.qty} × ${digits(x.price)} = ${digits(x.amount)}',
      '${o.pickup
          ? 'Self-collection'
          : o.gate
          ? 'Bus gate'
          : 'Delivery'}: ${digits(o.delivery)}${o.shipNote.isEmpty ? '' : ' (${o.shipNote})'}',
      if (o.gate) 'Bus fare: paid by buyer at the gate',
      if (o.codFee > 0) 'COD fee: ${digits(o.codFee)}',
      'Total: ${digits(o.total)} MMK',
      'Payment: ${methodName(context, o.method)}${o.txn.isNotEmpty ? ' ••••${o.txn}' : ''} – $stamp',
    ].join('\n');
    return Scaffold(
      appBar: pageBar(context, context.t('ဘောက်ချာ', 'Voucher')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  color: Brand.green,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        sellerName(context, sel),
                        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                      ),
                      Text('${context.city(sel.city)} · ${sel.phone}', style: const TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      KV(context.t('ဘောက်ချာ နံပါတ်', 'Voucher no.'), vno),
                      KV(context.t('ရက်စွဲ', 'Date'), o.created),
                      KV(context.t('ဝယ်သူ', 'Buyer'), o.buyerName),
                      KV('Order', o.id),
                      const Divider(height: 20),
                      for (final x in o.items)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(itemName(context, x), style: const TextStyle(fontWeight: FontWeight.w600)),
                                    Text(
                                      '${x.variant.isEmpty ? '' : '${x.variant} · '}${x.qty} × ${digits(x.price)}',
                                      style: const TextStyle(color: Brand.muted, fontSize: 13),
                                    ),
                                  ],
                                ),
                              ),
                              Text(digits(x.amount), style: const TextStyle(fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                      const Divider(height: 20),
                      KV(shipLabel(context, o), digits(o.delivery)),
                      if (shipNoteText(context, o).isNotEmpty) KV('', shipNoteText(context, o)),
                      if (o.codFee > 0) KV('COD fee', digits(o.codFee)),
                      KV(context.t('စုစုပေါင်း', 'Total'), ks(context, o.total), big: true),
                      KV(context.t('ငွေပေးချေမှု', 'Payment'), '${methodName(context, o.method)}${o.txn.isNotEmpty ? ' ••••${o.txn}' : ''}'),
                      const SizedBox(height: 12),
                      Center(
                        child: Transform.rotate(
                          angle: -.05,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              border: Border.all(color: colour, width: 2.5),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              stamp,
                              style: TextStyle(color: colour, fontWeight: FontWeight.w900, fontSize: 18, letterSpacing: 1),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        context.t(
                          'Zaeelink မှ ထုတ်ပေးသည်။ ငွေကို ရောင်းသူထံ တိုက်ရိုက် ပေးချေထားသည်။',
                          'Issued through Zaeelink. Payment was made directly to the seller.',
                        ),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Brand.muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          FilledButton.icon(
            onPressed: () => copyText(context, text),
            icon: const Icon(Icons.copy_rounded),
            label: Text(context.t('ဘောက်ချာ စာသား ကူးရန် (Viber သို့ ပို့ရန်)', 'Copy voucher text (to send by Viber)')),
          ),
        ],
      ),
    );
  }
}

/// Shows how the order was sent, with a copy button for the tracking number / phone.
class _ShipInfo extends StatelessWidget {
  final Order o;
  const _ShipInfo(this.o);
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 8),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: Brand.greenLight, borderRadius: BorderRadius.circular(12)),
    child: Row(
      children: [
        const Icon(Icons.local_shipping_outlined, color: Brand.green),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                o.courier.isEmpty
                    ? context.t('ပို့ပြီး', 'On the way')
                    : context.t('${courierName(context, o.courier)} ဖြင့် ပို့ထားသည်', 'Sent by ${courierName(context, o.courier)}'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              if (o.tracking.isNotEmpty) Text(o.tracking, style: const TextStyle(fontSize: 16, letterSpacing: .5)),
            ],
          ),
        ),
        if (o.tracking.isNotEmpty)
          IconButton(
            tooltip: context.t('ကူးရန်', 'Copy'),
            icon: const Icon(Icons.copy_rounded),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: o.tracking));
              toast(context, context.t('ကူးပြီး', 'Copied'));
            },
          ),
      ],
    ),
  );
}
