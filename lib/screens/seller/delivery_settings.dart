import 'package:material_ui/material_ui.dart';

import '../../app_state.dart';
import '../../data/catalog.dart';
import '../../data/models.dart';
import '../../l10n.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

/// Seller's delivery fee settings: own city, city price list, other cities,
/// bigger orders (per item or weight), free delivery, bus gate, COD, and a calculator.
class DeliveryTab extends StatefulWidget {
  const DeliveryTab({super.key});
  @override
  State<DeliveryTab> createState() => _DeliveryTabState();
}

int _int(String v) => int.tryParse(asciiDigits(v).replaceAll(',', '').trim()) ?? 0;
double _dbl(String v) => double.tryParse(asciiDigits(v).trim()) ?? 0;

/// "2-3" -> "2-3 days" / "၂-၃ ရက်"
String daysText(BuildContext c, String d) => d.trim().isEmpty ? '' : c.t('${digits2(d)} ရက်', '$d days');
String digits2(String s) => s.split('').map((ch) {
      final i = '0123456789'.indexOf(ch);
      return i < 0 ? ch : '၀၁၂၃၄၅၆၇၈၉'[i];
    }).join();

class _DeliveryTabState extends State<DeliveryTab> {
  late Seller d = Seller.fromJson(AppScope.read(context).myShop!.toJson());
  int _v = 0; // bumps to rebuild fields after reset

  // calculator
  String calcCity = 'Mandalay';
  int calcQty = 2;
  double calcKg = 1.5;
  int calcGoods = 40000;
  bool calcCod = false;
  bool calcGate = false;

  void up(VoidCallback f) => setState(f);

  Widget num(String label, int value, ValueChanged<int> on, {String? hint, Key? key}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          key: key ?? ValueKey('$label$_v'),
          initialValue: value == 0 ? '' : '$value',
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: label, hintText: hint ?? '0', suffixText: context.t('ကျပ်', 'MMK')),
          onChanged: (v) => up(() => on(_int(v))),
        ),
      );

  Widget text(String label, String value, ValueChanged<String> on, {String? hint, Key? key, String? suffix, int lines = 1}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          key: key ?? ValueKey('$label$_v'),
          initialValue: value,
          maxLines: lines,
          decoration: InputDecoration(labelText: label, hintText: hint, suffixText: suffix),
          onChanged: (v) => up(() => on(v)),
        ),
      );

  Future<void> addCity() async {
    final taken = {d.city, ...d.rates.map((r) => r.city)};
    final left = cities.where((c) => !taken.contains(c)).toList();
    if (left.isEmpty) return toast(context, context.t('မြို့အားလုံး ထည့်ပြီးပါပြီ', 'All cities are already listed'));
    final pick = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => ListView(shrinkWrap: true, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Text(ctx.t('မြို့ ရွေးပါ', 'Choose a city'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        ),
        for (final c in left) ListTile(leading: const Icon(Icons.location_city_outlined), title: Text(ctx.city(c)), onTap: () => Navigator.pop(ctx, c)),
      ]),
    );
    if (pick != null) up(() => d.rates.add(CityRate(pick, d.deliveryOther, d.daysOther)));
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final mmk = context.t('ကျပ်', 'MMK');
    if (calcCity == d.city && !cities.contains(calcCity)) calcCity = cities.first;
    final q = st.quote(d, calcCity,
        qty: calcQty, kg: calcKg, m: calcCod ? PayMethod.cod : PayMethod.kpay, goods: calcGoods, gate: calcGate);
    final codOk = !calcGate && d.cod && (!d.codLocalOnly || calcCity == d.city);

    return Column(children: [
      Expanded(
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Banner2(context.t('ဝယ်သူ ပေးရမည့် ပို့ခကို ဤနေရာတွင် သတ်မှတ်ပါ။ အောက်ဆုံးရှိ တွက်စက်ဖြင့် စစ်ကြည့်ပြီးမှ သိမ်းပါ။',
              'Set what buyers pay for delivery here. Check it with the calculator at the bottom, then save.')),

          // 1. own city
          Section(title: context.t('၁။ ဆိုင်ရှိရာမြို့', '1. Your city'), children: [
            DropdownButtonFormField<String>(
              key: ValueKey('city$_v'),
              initialValue: cities.contains(d.city) ? d.city : 'Yangon',
              decoration: InputDecoration(labelText: context.t('ဆိုင်ရှိရာမြို့', 'Your shop\'s city')),
              items: [for (final c in cities) DropdownMenuItem(value: c, child: Text(context.city(c)))],
              onChanged: (v) => up(() {
                d.city = v!;
                d.rates.removeWhere((r) => r.city == v);
              }),
            ),
            const SizedBox(height: 12),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(flex: 3, child: num(context.t('မြို့တွင်း ပို့ခ', 'Delivery fee'), d.delivery, (v) => d.delivery = v)),
              const SizedBox(width: 10),
              Expanded(flex: 2, child: text(context.t('ကြာချိန်', 'Days'), d.daysLocal, (v) => d.daysLocal = v, hint: '1-2', suffix: context.t('ရက်', 'days'))),
            ]),
          ]),

          // 2. city price list
          Section(title: context.t('၂။ မြို့အလိုက် ပို့ခ', '2. Price for each city'), children: [
            Text(context.t('မြို့တစ်မြို့ချင်း ပို့ခ မတူလျှင် ဤနေရာတွင် ထည့်ပါ။', 'Add cities that have their own price.'),
                style: const TextStyle(color: Brand.muted)),
            const SizedBox(height: 12),
            for (final r in d.rates)
              Row(key: ObjectKey(r), crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(
                  width: 96,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(context.city(r.city), style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
                Expanded(flex: 3, child: num(context.t('ပို့ခ', 'Fee'), r.fee, (v) => r.fee = v, key: ValueKey('f${identityHashCode(r)}$_v'))),
                const SizedBox(width: 8),
                Expanded(flex: 2, child: text(context.t('ရက်', 'Days'), r.days, (v) => r.days = v, hint: '2-3', key: ValueKey('d${identityHashCode(r)}$_v'))),
                IconButton(
                  tooltip: context.t('ဖယ်ရန်', 'Remove'),
                  padding: const EdgeInsets.only(top: 12),
                  onPressed: () => up(() => d.rates.remove(r)),
                  icon: const Icon(Icons.close_rounded, color: Brand.muted),
                ),
              ]),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(onPressed: addCity, icon: const Icon(Icons.add_rounded), label: Text(context.t('မြို့ ထည့်ရန်', 'Add city'))),
            ),
            const Divider(height: 28),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: !d.noOtherCities,
              onChanged: (v) => up(() => d.noOtherCities = !v),
              title: Text(context.t('ကျန်မြို့အားလုံးသို့လည်း ပို့သည်', 'Also deliver to all other cities')),
              subtitle: Text(context.t('အထက်တွင် မပါသော မြို့များ', 'Cities not listed above')),
            ),
            if (!d.noOtherCities)
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(flex: 3, child: num(context.t('ကျန်မြို့များ ပို့ခ', 'Other cities fee'), d.deliveryOther, (v) => d.deliveryOther = v)),
                const SizedBox(width: 10),
                Expanded(flex: 2, child: text(context.t('ကြာချိန်', 'Days'), d.daysOther, (v) => d.daysOther = v, hint: '3-5', suffix: context.t('ရက်', 'days'))),
              ]),
          ]),

          // 3. bigger orders
          Section(title: context.t('၃။ ပစ္စည်းများလျှင် / လေးလျှင်', '3. Bigger or heavier orders'), children: [
            SegmentedButton<ExtraMode>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: ExtraMode.none, label: Text(context.t('မပေါင်း', 'No extra'))),
                ButtonSegment(value: ExtraMode.item, label: Text(context.t('အရေအတွက်', 'Per item'))),
                ButtonSegment(value: ExtraMode.weight, label: Text(context.t('အလေးချိန်', 'By weight'))),
              ],
              selected: {d.extraMode},
              onSelectionChanged: (v) => up(() => d.extraMode = v.first),
            ),
            const SizedBox(height: 12),
            if (d.extraMode == ExtraMode.item)
              num(context.t('ပစ္စည်း တစ်ခုတိုးတိုင်း ထပ်ပေါင်း', 'Add for each extra item'), d.deliveryPerItem, (v) => d.deliveryPerItem = v, hint: '500'),
            if (d.extraMode == ExtraMode.weight) ...[
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: text(context.t('ပို့ခတွင် ပါဝင်သော အလေးချိန်', 'Weight included'), d.kgIncluded == 0 ? '' : '${d.kgIncluded}'.replaceAll(RegExp(r'\.0$'), ''),
                      (v) => d.kgIncluded = _dbl(v), hint: '1', suffix: 'kg'),
                ),
                const SizedBox(width: 10),
                Expanded(child: num(context.t('၁ kg တိုးတိုင်း', 'Each extra kg'), d.perKg, (v) => d.perKg = v, hint: '1000')),
              ]),
              Text(context.t('ပစ္စည်းတစ်ခုချင်း၏ အလေးချိန်ကို ပစ္စည်း › ပြင်ရန် တွင် ထည့်ပါ။ kg မပြည့်လျှင် ၁ kg ဟု တွက်သည်။',
                  'Set each product\'s weight in Products › Edit. Part of a kg counts as a full kg.'),
                  style: const TextStyle(color: Brand.muted, fontSize: 13)),
            ],
            if (d.extraMode == ExtraMode.none)
              Text(context.t('ပစ္စည်း ဘယ်နှခုဝယ်ဝယ် ပို့ခ တစ်ခါသာ ယူသည်။', 'One delivery fee, however many items.'), style: const TextStyle(color: Brand.muted)),
          ]),

          // 4. free delivery
          Section(title: context.t('၄။ ပို့ခ အခမဲ့', '4. Free delivery'), children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: d.freeOver > 0,
              onChanged: (v) => up(() {
                d.freeOver = v ? 50000 : 0;
                _v++;
              }),
              title: Text(context.t('ဝယ်ယူမှု ပမာဏ ပြည့်လျှင် ပို့ခ အခမဲ့', 'Free delivery when the order reaches an amount')),
            ),
            if (d.freeOver > 0) ...[
              num(context.t('ပစ္စည်းဖိုး အနည်းဆုံး', 'Minimum goods amount'), d.freeOver, (v) => d.freeOver = v, hint: '50000'),
              Tick(d.freeLocalOnly, (v) => up(() => d.freeLocalOnly = v), context.t('ဆိုင်ရှိရာမြို့တွင်သာ', 'Only in my city')),
            ],
          ]),

          // 5. bus gate
          Section(title: context.t('၅။ ကားဂိတ်မှ ပို့ခြင်း', '5. Send by bus / car gate'), children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: d.gate,
              onChanged: (v) => up(() => d.gate = v),
              title: Text(context.t('အခြားမြို့များသို့ ကားဂိတ်မှ ပို့ပေးသည်', 'I can send to other cities by highway bus')),
              subtitle: Text(context.t('ဝယ်သူက ကားခကို ဂိတ်တွင် ပေးပြီး ကိုယ်တိုင် ထုတ်ယူသည်။ COD မရပါ။',
                  'The buyer pays the bus fare at the gate and collects the parcel. No COD.')),
            ),
            if (d.gate) ...[
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(flex: 3, child: num(context.t('ဂိတ်ပို့ခ (သင်ယူမည်)', 'Your fee to the gate'), d.gateFee, (v) => d.gateFee = v, hint: '1500')),
                const SizedBox(width: 10),
                Expanded(flex: 2, child: text(context.t('ကြာချိန်', 'Days'), d.gateDays, (v) => d.gateDays = v, hint: '1-2', suffix: context.t('ရက်', 'days'))),
              ]),
              text(context.t('ဝယ်သူအတွက် မှတ်ချက် (ကားလိုင်း စသည်)', 'Note for buyers (bus line etc.)'), d.gateNote, (v) => d.gateNote = v,
                  hint: context.t('ဥပမာ - ရွှေမန္တလာ ကားလိုင်းဖြင့် ပို့သည်', 'e.g. Sent by Shwe Mandalar Express'), lines: 2),
            ],
          ]),

          // 6. COD
          Section(title: context.t('၆။ COD (ပစ္စည်းရောက်ငွေချေ)', '6. Cash on delivery (COD)'), children: [
            SwitchListTile(contentPadding: EdgeInsets.zero, value: d.cod, onChanged: (v) => up(() => d.cod = v), title: Text(context.t('COD လက်ခံသည်', 'Accept cash on delivery'))),
            if (d.cod) ...[
              SegmentedButton<bool>(
                segments: [ButtonSegment(value: false, label: Text(context.t('ပုံသေ (ကျပ်)', 'Fixed (MMK)'))), ButtonSegment(value: true, label: Text(context.t('ပစ္စည်းဖိုး၏ %', '% of goods')))],
                selected: {d.codPercent},
                onSelectionChanged: (v) => up(() => d.codPercent = v.first),
              ),
              const SizedBox(height: 12),
              if (d.codPercent)
                text(context.t('ရာခိုင်နှုန်း', 'Percent'), d.codPct == 0 ? '' : '${d.codPct}', (v) => d.codPct = _dbl(v), hint: '2', suffix: '%')
              else
                num('COD fee', d.codFee, (v) => d.codFee = v, hint: '1000'),
              Tick(d.codLocalOnly, (v) => up(() => d.codLocalOnly = v), context.t('COD ကို ဆိုင်ရှိရာမြို့တွင်သာ လက်ခံသည်', 'Accept COD only in my city')),
            ],
          ]),

          // 7. calculator
          Card(
            color: Brand.goldLight,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  const Icon(Icons.calculate_outlined),
                  const SizedBox(width: 8),
                  Text(context.t('ပို့ခ တွက်စက်', 'Fee calculator'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                ]),
                const SizedBox(height: 4),
                Text(context.t('မသိမ်းရသေးသော ပြင်ဆင်ချက်များဖြင့် တွက်ပြသည်', 'Uses the settings above, even before you save'),
                    style: const TextStyle(color: Brand.muted, fontSize: 12)),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: calcCity,
                  decoration: InputDecoration(labelText: context.t('ဝယ်သူ့မြို့', 'Buyer\'s city'), filled: true, fillColor: Colors.white),
                  items: [for (final c in cities) DropdownMenuItem(value: c, child: Text(context.city(c)))],
                  onChanged: (v) => up(() => calcCity = v!),
                ),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: '$calcGoods',
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: context.t('ပစ္စည်းဖိုး', 'Goods'), suffixText: mmk, filled: true, fillColor: Colors.white),
                      onChanged: (v) => up(() => calcGoods = _int(v)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 86,
                    child: TextFormField(
                      initialValue: '$calcKg',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'kg', filled: true, fillColor: Colors.white),
                      onChanged: (v) => up(() => calcKg = _dbl(v)),
                    ),
                  ),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  Text(context.t('အရေအတွက်', 'Items')),
                  IconButton(onPressed: calcQty > 1 ? () => up(() => calcQty--) : null, icon: const Icon(Icons.remove_circle_outline)),
                  Text(digits(calcQty), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  IconButton(onPressed: () => up(() => calcQty++), icon: const Icon(Icons.add_circle_outline)),
                ]),
                Wrap(spacing: 8, runSpacing: 4, children: [
                  FilterChip(label: const Text('COD'), selected: calcCod, onSelected: (v) => up(() => calcCod = v)),
                  if (d.gate) FilterChip(label: Text(context.t('ကားဂိတ်', 'Bus gate')), selected: calcGate, onSelected: (v) => up(() => calcGate = v)),
                ]),
                const Divider(height: 24),
                if (q == null)
                  Text(
                      calcGate && calcCity == d.city
                          ? context.t('မြို့တွင်းကို ကားဂိတ်ဖြင့် မပို့ပါ', 'Bus gate is for other cities only')
                          : context.t('ဤမြို့သို့ မပို့ပါ', 'You don\'t deliver to this city'),
                      style: const TextStyle(color: Brand.red, fontWeight: FontWeight.w700))
                else ...[
                  if (q.free)
                    KV(context.t('ပို့ခ', 'Delivery'), context.t('အခမဲ့', 'FREE'))
                  else ...[
                    KV(q.gate ? context.t('ကားဂိတ်ပို့ခ', 'To bus gate') : context.t('ပို့ခ', 'Delivery'), ks(context, q.base)),
                    if (q.extra > 0)
                      KV(d.extraMode == ExtraMode.weight ? context.t('အလေးချိန် ထပ်ပေါင်း', 'Extra weight') : context.t('ပစ္စည်း ထပ်ပေါင်း', 'Extra items'), ks(context, q.extra)),
                  ],
                  if (calcCod) KV('COD fee', codOk ? ks(context, q.cod) : context.t('COD မရ', 'No COD here')),
                  KV(context.t('ကြာချိန်', 'Time'), q.days.isEmpty ? '—' : daysText(context, q.days)),
                  const Divider(),
                  KV(context.t('ဝယ်သူ ပေးရမည်', 'Buyer pays'), ks(context, calcGoods + q.ship + (calcCod && codOk ? q.cod : 0)), big: true),
                  if (q.gate) Text(context.t('+ ကားခ (ဂိတ်တွင် ဝယ်သူပေး)', '+ bus fare (buyer pays at the gate)'), style: const TextStyle(color: Brand.muted, fontSize: 12)),
                ],
              ]),
            ),
          ),
          const SizedBox(height: 12),
        ]),
      ),
      SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(children: [
            OutlinedButton(
              onPressed: () => up(() {
                d = Seller.fromJson(st.myShop!.toJson());
                _v++;
              }),
              child: Text(context.t('ပြန်စ', 'Undo')),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                icon: const Icon(Icons.check_rounded),
                onPressed: () {
                  if (okOr(context, st.saveDeliverySettings(d))) toast(context, context.t('ပို့ခ သတ်မှတ်ချက် သိမ်းပြီး', 'Delivery settings saved'));
                },
                label: Text(context.t('သိမ်းမည်', 'Save')),
              ),
            ),
          ]),
        ),
      ),
    ]);
  }
}
