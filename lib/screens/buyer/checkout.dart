import 'package:material_ui/material_ui.dart';

import '../../app_state.dart';
import '../../data/models.dart';
import '../../l10n.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../seller/delivery_settings.dart' show daysText;
import 'orders.dart';

class CheckoutPage extends StatefulWidget {
  final String sellerId;
  const CheckoutPage(this.sellerId, {super.key});
  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  bool pickup = false;
  late String city;
  PayMethod? method;
  String? proof;
  bool agree = false;
  final address = TextEditingController();
  final phone = TextEditingController();
  final txn = TextEditingController();

  @override
  void initState() {
    super.initState();
    final me = AppScope.read(context).me!;
    city = AppScope.read(context).allCities.contains(me.city) ? me.city : 'Yangon';
    address.text = me.address;
    phone.text = me.contactPhone.isNotEmpty ? me.contactPhone : me.phone;
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final sel = s.seller(widget.sellerId)!;
    final lines = s.cartFor(sel.id);
    if (lines.isEmpty) {
      return Scaffold(
        appBar: pageBar(context, context.t('ငွေချေရန်', 'Checkout')),
        body: EmptyState(Icons.shopping_cart_outlined, context.t('ပစ္စည်းမရှိပါ', 'Nothing to pay for')),
      );
    }
    final pk = sel.pickup && pickup;
    final goods = lines.fold(0, (a, c) => a + s.unitPrice(c) * c.qty);
    final qty = lines.fold(0, (a, c) => a + c.qty);
    final kg = lines.fold(0.0, (a, c) => a + s.product(c.productId)!.weight * c.qty);
    final methods = s.payMethods(sel, city, pickup: pk);
    final m = methods.contains(method) ? method! : (methods.isEmpty ? null : methods.first);
    final q = pk ? Quote.free0 : (m == null ? null : s.quote(sel, city, qty: qty, kg: kg, m: m, goods: goods));
    final gap = pk ? null : s.freeGap(sel, city, goods);
    final total = goods + (q?.total ?? 0);
    final cash = m == PayMethod.cod || m == PayMethod.shop;
    final acct = (m?.isWallet ?? false) ? sel.wallet(m!.name) : null;
    var step = 0;

    return Scaffold(
      appBar: pageBar(context, context.t('ငွေချေရန်', 'Checkout')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Section(
            title: sellerName(context, sel),
            trailing: verifiedIcon,
            children: [
              for (final c in lines)
                Builder(
                  builder: (context) {
                    final p = s.product(c.productId)!;
                    return KV('${productName(context, p)}${c.variant.isEmpty ? '' : ' (${c.variant})'} × ${c.qty}', ks(context, s.unitPrice(c) * c.qty));
                  },
                ),
              const Divider(),
              if (q != null) ...[
                KV(
                  pk
                      ? context.t('ကိုယ်တိုင်လာယူ', 'Self-collection')
                      : '${q.gate ? context.t('ကားဂိတ်ပို့ခ', 'To bus gate') : context.t('ပို့ခ', 'Delivery')} · ${context.city(city)}',
                  q.free ? context.t('အခမဲ့', 'FREE') : ks(context, q.base),
                ),
                if (q.extra > 0)
                  KV(
                    sel.extraMode == ExtraMode.weight
                        ? context.t('အလေးချိန် ထပ်ပေါင်း (${kg.toStringAsFixed(1)} kg)', 'Extra weight (${kg.toStringAsFixed(1)} kg)')
                        : context.t('ပစ္စည်း ${qty - 1} ခု ထပ်ပေါင်း', '${qty - 1} extra item(s)'),
                    ks(context, q.extra),
                  ),
                if (!pk && q.days.isNotEmpty) KV(context.t('ရောက်ရန် ကြာချိန်', 'Arrives in'), daysText(context, q.days)),
                if (q.gate) KV(context.t('ကားခ', 'Bus fare'), context.t('ဂိတ်တွင် ပေးပါ', 'Pay at the gate')),
                if (q.cod > 0) KV('COD fee', ks(context, q.cod)),
              ] else
                KV(context.t('ပို့ခ', 'Delivery'), '—'),
              const Divider(),
              KV(context.t('စုစုပေါင်း', 'Total'), ks(context, total), big: true),
            ],
          ),

          StepTitle(
            ++step,
            sel.pickup ? context.t('ပို့ခြင်း သို့မဟုတ် ကိုယ်တိုင်လာယူ', 'Delivery or self-collection') : context.t('ပို့ရမည့်လိပ်စာ', 'Delivery address'),
          ),
          Field(
            context.t('ဆက်သွယ်ရန် ဖုန်းနံပါတ်', 'Contact phone number'),
            phone,
            keyboard: TextInputType.phone,
            hint: context.t('ရောင်းသူက ဤနံပါတ်ဖြင့် ဆက်သွယ်ပါမည်', 'The seller will call you on this number'),
          ),
          if (sel.pickup)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: false, icon: const Icon(Icons.local_shipping_outlined), label: Text(context.t('ပို့ပေးပါ', 'Deliver to me'))),
                  ButtonSegment(value: true, icon: const Icon(Icons.storefront_outlined), label: Text(context.t('ကိုယ်တိုင်လာယူမည်', 'I will collect'))),
                ],
                selected: {pk},
                onSelectionChanged: (v) => setState(() {
                  pickup = v.first;
                  method = null;
                }),
              ),
            ),
          if (pk)
            Section(
              title: context.t('လာယူရမည့်နေရာ', 'Collect from'),
              children: [
                Text(sel.pickupAddress),
                const SizedBox(height: 4),
                Text([sel.pickupHours, sel.pickupNote, sel.phone].where((x) => x.isNotEmpty).join(' · '), style: const TextStyle(color: Brand.muted)),
                const SizedBox(height: 8),
                Text(
                  context.t(
                    'အော်ဒါ တင်ပြီးလျှင် လာယူရန် ကုဒ် ရပါမည်။ ၃ ရက်အတွင်း လာယူပါ (နမူနာ စည်းကမ်း)။',
                    'You get a pickup code after ordering. Collect within 3 days (sample rule).',
                  ),
                  style: const TextStyle(color: Brand.muted, fontSize: 13),
                ),
              ],
            )
          else ...[
            DropdownButtonFormField<String>(
              initialValue: city,
              decoration: InputDecoration(labelText: context.t('မြို့', 'City')),
              items: [for (final c in s.allCities) DropdownMenuItem(value: c, child: Text(context.city(c)))],
              onChanged: (v) => setState(() {
                city = v!;
                method = null;
              }),
            ),
            const SizedBox(height: 12),
            if (gap != null)
              Banner2(context.t('နောက်ထပ် ${ks(context, gap)} ဝယ်လျှင် ပို့ခ အခမဲ့', 'Add ${ks(context, gap)} more for free delivery'), tone: Tone.ok),
            if (q != null && q.free) Banner2(context.t('ပို့ခ အခမဲ့ ရပါပြီ', 'You get free delivery'), tone: Tone.ok),
            if (q == null && m != null)
              Banner2(context.t('ဤရောင်းသူသည် ${context.city(city)} သို့ မပို့ပါ', 'This seller does not deliver to $city'), tone: Tone.danger),
            Field(context.t('လိပ်စာ အပြည့်အစုံ', 'Full address'), address, maxLines: 2),
          ],

          StepTitle(++step, context.t('ငွေပေးချေမည့်နည်း ရွေးပါ', 'Choose how to pay')),
          RadioGroup<PayMethod>(
            groupValue: m,
            onChanged: (v) => setState(() => method = v),
            child: Column(
              children: [
                for (final x in methods)
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: x == m ? Brand.green : Brand.line, width: x == m ? 2 : 1),
                    ),
                    child: RadioListTile<PayMethod>(
                      value: x,
                      title: Text(methodName(context, x), style: const TextStyle(fontWeight: FontWeight.w700)),
                      secondary: Icon(switch (x) {
                        PayMethod.kpay || PayMethod.wave || PayMethod.aya || PayMethod.cb => Icons.qr_code_2_rounded,
                        PayMethod.cod => Icons.payments_outlined,
                        PayMethod.shop => Icons.storefront_outlined,
                      }),
                    ),
                  ),
              ],
            ),
          ),
          if (cash)
            Banner2(
              m == PayMethod.shop
                  ? context.t('ပစ္စည်းလာယူချိန်တွင် ဆိုင်၌ ငွေသားပေးပါ။ COD ကြေးမရှိပါ။', 'Pay cash at the shop when you collect. No COD fee.')
                  : context.t('ပစ္စည်းရောက်မှ ရောင်းသူ၏ ပို့သူထံ ငွေသားပေးပါ။', 'Pay cash to the seller\'s delivery person when it arrives.'),
            )
          else if (acct != null) ...[
            _PayCard(seller: sel, wallet: acct, method: m!, total: total),
            StepTitle(++step, context.t('ပေးပြီး အထောက်အထား တင်ပါ', 'Pay, then send proof')),
            Text(
              context.t(
                '${methodName(context, m)} app ဖြင့် QR scan ဖတ်ပါ သို့မဟုတ် "ငွေလွှဲ" တွင် အထက်ပါ နံပါတ်ကို ရိုက်ပြီး ${ks(context, total)} အတိအကျ ပေးပါ။ အမည် "${acct.name}" ဟုတ်မဟုတ် စစ်ပါ။',
                'In your ${methodName(context, m)} app, scan the QR or choose Transfer and enter the number above. Pay exactly ${ks(context, total)} and check the name shows "${acct.name}".',
              ),
              style: const TextStyle(height: 1.45),
            ),
            const SizedBox(height: 12),
            ProofPicker(
              proof: proof,
              sample: SampleProof(total: total, to: acct.name, txn: txn.text.isEmpty ? '000000' : txn.text),
              onPicked: (v) => setState(() {
                proof = v;
                if (v == 'sample' && txn.text.isEmpty) txn.text = '394021';
              }),
            ),
            const SizedBox(height: 12),
            Field(context.t('ငွေလွှဲ အမှတ် နောက်ဆုံး ၆ လုံး', 'Last 6 digits of the transaction number'), txn, keyboard: TextInputType.number, maxLength: 6),
          ],
          if (cash) StepTitle(++step, context.t('အတည်ပြုပါ', 'Confirm')),
          const SizedBox(height: 8),
          Banner2(
            context.t(
              'ဤငွေကို ရောင်းသူထံ တိုက်ရိုက်ပေးခြင်းဖြစ်သည်။ Zaeelink သည် ငွေကို မကိုင်၊ မထိန်းထား၊ ပြန်မအမ်းပေးနိုင်ပါ။ ပြဿနာရှိပါက ရောင်းသူကို ဆက်သွယ်ပြီး app တွင် တိုင်ကြားပါ။',
              'This money goes straight to the seller. Zaeelink does not hold it and cannot refund it. If something goes wrong, contact the seller and report it in the app.',
            ),
            tone: Tone.danger,
            title: context.t('သတိပြုရန်', 'Please note'),
          ),
          Tick(
            agree,
            (v) => setState(() => agree = v),
            context.t('နားလည်ပါသည်။ ရောင်းသူထံ တိုက်ရိုက်ပေးချေပါမည်။', 'I understand. I am paying the seller directly.'),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: m == null || q == null
                ? null
                : () {
                    if (!agree) {
                      toast(context, context.t('သတိပေးချက်ကို အမှန်ခြစ်ပါ', 'Please tick the direct-payment notice'));
                      return;
                    }
                    final (o, err) = s.placeOrder(
                      s: sel,
                      pickup: pk,
                      city: city,
                      address: address.text,
                      phone: phone.text,
                      method: m,
                      proof: proof,
                      txn: txn.text,
                    );
                    if (!okOr(context, err)) return;
                    toast(
                      context,
                      cash
                          ? context.t('အော်ဒါ တင်ပြီး', 'Order placed')
                          : context.t('အော်ဒါ တင်ပြီး။ ရောင်းသူက ငွေစစ်ပြီး အတည်ပြုပါမည်။', 'Order placed. The seller will check the payment and confirm.'),
                    );
                    Navigator.of(context)
                      ..popUntil((r) => r.isFirst)
                      ..push(MaterialPageRoute(builder: (_) => OrderPage(o!.id, asSeller: false)));
                  },
            child: Text(context.t('အော်ဒါ တင်မည် · ${ks(context, total)}', 'Place order · ${ks(context, total)}')),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _PayCard extends StatelessWidget {
  final Seller seller;
  final Wallet wallet;
  final PayMethod method;
  final int total;
  const _PayCard({required this.seller, required this.wallet, required this.method, required this.total});
  @override
  Widget build(BuildContext context) {
    final colour = method == PayMethod.kpay ? Brand.blue : Color(walletColours[method.name] ?? 0xFF0098DA);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: colour,
            padding: const EdgeInsets.all(12),
            child: Text(
              '${methodName(context, method)} · ${context.t('ရောင်းသူ၏ ကိုယ်ပိုင်အကောင့်', 'Seller\'s own account')}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                if (wallet.qr != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Img64(wallet.qr!, width: 200, height: 200, fit: BoxFit.contain),
                  )
                else if (wallet.sample) ...[
                  SampleQr(seller.id + method.name),
                  Text(context.t('Sample QR (demo)', 'Sample QR (demo)'), style: const TextStyle(color: Brand.muted, fontSize: 12)),
                ],
                const SizedBox(height: 10),
                Text(wallet.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(wallet.phone, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: .5)),
                    IconButton(
                      tooltip: context.t('ကူးရန်', 'Copy'),
                      onPressed: () => copyText(context, normPhone(wallet.phone)),
                      icon: const Icon(Icons.copy_rounded),
                    ),
                  ],
                ),
                Container(
                  margin: const EdgeInsets.only(top: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(color: Brand.goldLight, borderRadius: BorderRadius.circular(20)),
                  child: Text(ks(context, total), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Upload or change a payment screenshot. Demo offers a sample one.
class ProofPicker extends StatelessWidget {
  final String? proof;
  final Widget sample;
  final ValueChanged<String> onPicked;
  const ProofPicker({super.key, required this.proof, required this.sample, required this.onPicked});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      OutlinedButton.icon(
        onPressed: () async {
          final img = await pickPhoto(context);
          if (img != null) onPicked(img);
        },
        icon: const Icon(Icons.upload_rounded),
        label: Text(proof == null ? context.t('Screenshot တင်ရန်', 'Upload screenshot') : context.t('Screenshot ပြောင်းရန်', 'Change screenshot')),
      ),
      const SizedBox(height: 10),
      if (proof == 'sample')
        Align(alignment: Alignment.centerLeft, child: sample)
      else if (proof != null)
        Align(
          alignment: Alignment.centerLeft,
          child: ClipRRect(borderRadius: BorderRadius.circular(10), child: Img64(proof!, width: 160, height: 220)),
        )
      else
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(onPressed: () => onPicked('sample'), child: Text(context.t('Demo: sample screenshot သုံးရန်', 'Demo: use a sample screenshot'))),
        ),
    ],
  );
}
