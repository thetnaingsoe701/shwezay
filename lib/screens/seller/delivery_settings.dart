import 'package:material_ui/material_ui.dart';

import '../../app_state.dart';
import '../../data/models.dart';
import '../../l10n.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

/// Seller's delivery fee settings: own cities, city price list, other cities,
/// free delivery, COD, and a calculator.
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
  int _v = 0; // bumps to rebuild fields after undo

  // calculator
  String calcCity = 'Mandalay';
  int calcGoods = 40000;
  bool calcCod = false;
  bool more = false; // "More options" open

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

  Widget text(String label, String value, ValueChanged<String> on, {String? hint, Key? key, String? suffix}) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      key: key ?? ValueKey('$label$_v'),
      initialValue: value,
      decoration: InputDecoration(labelText: label, hintText: hint, suffixText: suffix),
      onChanged: (v) => up(() => on(v)),
    ),
  );

  /// Lets the seller pick a city not used yet, or type a new one.
  Future<String?> pickCity() async {
    final st = AppScope.read(context);
    final taken = {d.city, ...d.localCities, ...d.rates.map((r) => r.city)};
    final left = st.allCities.where((c) => !taken.contains(c)).toList();
    final pick = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * .7),
          child: ListView(
            shrinkWrap: true,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(ctx.t('မြို့ ရွေးပါ', 'Choose a city'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              ),
              ListTile(
                leading: const Icon(Icons.edit_outlined, color: Brand.green),
                title: Text(
                  ctx.t('စာရင်းတွင် မပါသော မြို့ ရိုက်ထည့်ရန်', 'Type a city not in the list'),
                  style: const TextStyle(color: Brand.green, fontWeight: FontWeight.w700),
                ),
                onTap: () => Navigator.pop(ctx, '\u0000type'),
              ),
              const Divider(height: 1),
              for (final c in left) ListTile(leading: const Icon(Icons.location_city_outlined), title: Text(ctx.city(c)), onTap: () => Navigator.pop(ctx, c)),
            ],
          ),
        ),
      ),
    );
    if (pick != '\u0000type' || !mounted) return pick;
    final ctl = TextEditingController();
    final typed = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.t('မြို့အမည်', 'City name')),
        content: TextField(
          controller: ctl,
          autofocus: true,
          decoration: InputDecoration(hintText: ctx.t('ဥပမာ Hmawbi', 'e.g. Hmawbi')),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(ctx.t('မလုပ်တော့', 'Cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctl.text), child: Text(ctx.t('ထည့်မည်', 'Add'))),
        ],
      ),
    );
    if (typed == null || typed.trim().length < 2) return null;
    final name = st.addCity(typed);
    if (taken.contains(name)) {
      if (mounted) toast(context, context.t('ဤမြို့ ထည့်ပြီးသား', 'That city is already listed'));
      return null;
    }
    return name;
  }

  Future<void> deleteRate(CityRate r) async {
    if (await confirm(
      context,
      title: context.t('${context.city(r.city)} ကို ဖျက်မည်လား', 'Delete ${r.city}?'),
      body: context.t(
        'ဤမြို့သည် "ကျန်မြို့များ" ဈေးနှုန်းသို့ ပြန်သွားမည် (ပိတ်ထားလျှင် မပို့ပါ)။ သိမ်းမှ အတည်ဖြစ်မည်။',
        'This city will use the "other cities" price (or not be served if that is off). Tap Save to keep the change.',
      ),
      ok: context.t('ဖျက်မည်', 'Delete'),
      danger: true,
    )) {
      up(() => d.rates.remove(r));
    }
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final all = st.allCities;
    if (!all.contains(calcCity)) calcCity = all.first;
    final q = st.quote(d, calcCity, qty: 1, m: calcCod ? PayMethod.cod : PayMethod.kpay, goods: calcGoods);
    final codOk = d.cod && (!d.codLocalOnly || d.isLocal(calcCity));
    final deleteBtn = TextButton.styleFrom(foregroundColor: Brand.red, padding: const EdgeInsets.symmetric(horizontal: 8));

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Banner2(
                context.t(
                  'ပို့ခ ၂ ခု နှင့် COD သတ်မှတ်ပြီး သိမ်းပါ။ အခြားရွေးစရာများ "နောက်ထပ် ရွေးစရာ" ထဲတွင် ရှိသည်။',
                  'Set your 2 delivery fees and COD, then save. Extra choices are under "More options".',
                ),
              ),

              // 1. delivery fees (simple)
              Section(
                title: context.t('၁။ ပို့ခ', '1. Delivery fee'),
                children: [
                  DropdownButtonFormField<String>(
                    key: ValueKey('city$_v${all.length}'),
                    initialValue: all.contains(d.city) ? d.city : 'Yangon',
                    decoration: InputDecoration(labelText: context.t('ဆိုင်ရှိရာမြို့', 'Your shop\'s city')),
                    items: [for (final c in all) DropdownMenuItem(value: c, child: Text(context.city(c)))],
                    onChanged: (v) => up(() {
                      d.city = v!;
                      d.localCities.remove(v);
                      d.rates.removeWhere((r) => r.city == v);
                    }),
                  ),
                  const SizedBox(height: 12),
                  Text(context.t('ကိုယ့်မြို့တွင်း', 'In my city'), style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: num(context.t('မြို့တွင်း ပို့ခ', 'Delivery fee'), d.delivery, (v) => d.delivery = v)),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: text(context.t('ကြာချိန်', 'Days'), d.daysLocal, (v) => d.daysLocal = v, hint: '1-2', suffix: context.t('ရက်', 'days')),
                      ),
                    ],
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: !d.noOtherCities,
                    onChanged: (v) => up(() => d.noOtherCities = !v),
                    title: Text(context.t('အခြားမြို့များသို့လည်း ပို့သည်', 'Deliver to other cities')),
                    subtitle: Text(context.t('ပိတ်ထားလျှင် ကိုယ့်မြို့တွင်သာ ပို့သည်', 'Off = I deliver only in my city')),
                  ),
                  if (!d.noOtherCities)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: num(context.t('ကျန်မြို့များ ပို့ခ', 'Other cities fee'), d.deliveryOther, (v) => d.deliveryOther = v)),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: text(context.t('ကြာချိန်', 'Days'), d.daysOther, (v) => d.daysOther = v, hint: '3-5', suffix: context.t('ရက်', 'days')),
                        ),
                      ],
                    ),
                  if (d.rates.isNotEmpty)
                    Text(context.t('မြို့ ${d.rates.length} ခုတွင် ကိုယ်ပိုင်ဈေး ရှိသည် ("နောက်ထပ် ရွေးစရာ")', '${d.rates.length} cities have their own price (see "More options")'),
                        style: const TextStyle(color: Brand.muted, fontSize: 13)),
                ],
              ),

              // 4. COD
              Section(
                title: context.t('၂။ ပစ္စည်းရောက်ငွေချေ (COD)', '2. Cash on delivery (COD)'),
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: d.cod,
                    onChanged: (v) => up(() => d.cod = v),
                    title: Text(context.t('COD လက်ခံသည်', 'Accept cash on delivery')),
                  ),
                  if (d.cod) ...[
                    if (d.codPercent)
                      text(context.t('ရာခိုင်နှုန်း', 'Percent'), d.codPct == 0 ? '' : '${d.codPct}', (v) => d.codPct = _dbl(v), hint: '2', suffix: '%')
                    else
                      num('COD fee', d.codFee, (v) => d.codFee = v, hint: '1000'),
                  ],
                ],
              ),

              // more options
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => setState(() => more = !more),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.tune_rounded, color: Brand.green),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(context.t('နောက်ထပ် ရွေးစရာ', 'More options'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                              Text(
                                context.t('မြို့အလိုက် ပို့ခ၊ ပို့ခ အခမဲ့၊ COD %၊ တွက်စက်', 'Price per city, free delivery, COD %, calculator'),
                                style: const TextStyle(color: Brand.muted, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                        Icon(more ? Icons.expand_less_rounded : Icons.expand_more_rounded),
                      ],
                    ),
                  ),
                ),
              ),
              if (more) ...[
                Section(
                  title: context.t('ကိုယ့်မြို့ဈေးဖြင့် ပို့သော မြို့များ', 'Same price as my city'),
                  children: [
                    Text(
                      context.t('ဤဈေးနှုန်းအတိုင်း ပို့သော အခြားမြို့များ', 'Other cities at my-city price'),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Chip(label: Text(context.city(d.city)), avatar: const Icon(Icons.storefront_outlined, size: 18)),
                        for (final c in d.localCities)
                          InputChip(
                            label: Text(context.city(c)),
                            deleteIcon: const Icon(Icons.close_rounded, size: 18),
                            deleteButtonTooltipMessage: context.t('ဖျက်ရန်', 'Delete'),
                            onDeleted: () => up(() => d.localCities.remove(c)),
                          ),
                        ActionChip(
                          avatar: const Icon(Icons.add_rounded, size: 18, color: Brand.green),
                          label: Text(
                            context.t('မြို့ ထည့်ရန်', 'Add city'),
                            style: const TextStyle(color: Brand.green, fontWeight: FontWeight.w700),
                          ),
                          onPressed: () async {
                            final c = await pickCity();
                            if (c != null) up(() => d.localCities.add(c));
                          },
                        ),
                      ],
                    ),
                  ],
                ),
                // more: city price list
                Section(
                  title: context.t('မြို့အလိုက် ပို့ခ', 'Price for each city'),
                  children: [
                    Text(context.t('ပို့ခ မတူသော မြို့များကို ထည့်ပါ။', 'Add cities that have a different price.'), style: const TextStyle(color: Brand.muted)),
                    const SizedBox(height: 12),
                    for (final r in d.rates)
                      Container(
                        key: ObjectKey(r),
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.fromLTRB(12, 6, 4, 0),
                        decoration: BoxDecoration(
                          border: Border.all(color: Brand.line),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.location_city_outlined, size: 20, color: Brand.muted),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(context.city(r.city), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                                ),
                                TextButton.icon(
                                  style: deleteBtn,
                                  onPressed: () => deleteRate(r),
                                  icon: const Icon(Icons.delete_outline_rounded, size: 20),
                                  label: Text(context.t('ဖျက်ရန်', 'Delete')),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: num(context.t('ပို့ခ', 'Fee'), r.fee, (v) => r.fee = v, key: ValueKey('f${identityHashCode(r)}$_v')),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    flex: 2,
                                    child: text(
                                      context.t('ကြာချိန်', 'Days'),
                                      r.days,
                                      (v) => r.days = v,
                                      hint: '2-3',
                                      suffix: context.t('ရက်', 'days'),
                                      key: ValueKey('d${identityHashCode(r)}$_v'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final c = await pickCity();
                          if (c != null) up(() => d.rates.add(CityRate(c, d.deliveryOther, d.daysOther)));
                        },
                        icon: const Icon(Icons.add_rounded),
                        label: Text(context.t('မြို့ ထည့်ရန်', 'Add city')),
                      ),
                    ),
                  ],
                ),

                // 3. free delivery
                Section(
                  title: context.t('ပို့ခ အခမဲ့', 'Free delivery'),
                  children: [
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
                      Tick(d.freeLocalOnly, (v) => up(() => d.freeLocalOnly = v), context.t('ကိုယ့်မြို့တွင်သာ', 'Only in my city')),
                    ],
                  ],
                ),

                Section(
                  title: context.t('COD ကြေး ပုံစံ', 'COD fee type'),
                  children: [
                    SegmentedButton<bool>(
                      segments: [
                        ButtonSegment(value: false, label: Text(context.t('ပုံသေ (ကျပ်)', 'Fixed (MMK)'))),
                        ButtonSegment(value: true, label: Text(context.t('ပစ္စည်းဖိုး၏ %', '% of goods'))),
                      ],
                      selected: {d.codPercent},
                      onSelectionChanged: (v) => up(() => d.codPercent = v.first),
                    ),
                    const SizedBox(height: 8),
                    Tick(d.codLocalOnly, (v) => up(() => d.codLocalOnly = v), context.t('COD ကို ကိုယ့်မြို့တွင်သာ', 'COD only in my city')),
                  ],
                ),
                // calculator
                Card(
                  color: Brand.goldLight,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.calculate_outlined),
                            const SizedBox(width: 8),
                            Text(context.t('ပို့ခ တွက်စက်', 'Fee calculator'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          context.t('မသိမ်းရသေးသော ပြင်ဆင်ချက်များဖြင့် တွက်ပြသည်', 'Uses the settings above, even before you save'),
                          style: const TextStyle(color: Brand.muted, fontSize: 12),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          key: ValueKey('calc${all.length}'),
                          initialValue: calcCity,
                          decoration: InputDecoration(labelText: context.t('ဝယ်သူ့မြို့', 'Buyer\'s city'), filled: true, fillColor: Colors.white),
                          items: [for (final c in all) DropdownMenuItem(value: c, child: Text(context.city(c)))],
                          onChanged: (v) => up(() => calcCity = v!),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          initialValue: '$calcGoods',
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: context.t('ပစ္စည်းဖိုး', 'Goods'),
                            suffixText: context.t('ကျပ်', 'MMK'),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          onChanged: (v) => up(() => calcGoods = _int(v)),
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: FilterChip(label: const Text('COD'), selected: calcCod, onSelected: (v) => up(() => calcCod = v)),
                        ),
                        const Divider(height: 24),
                        if (q == null)
                          Text(
                            context.t('ဤမြို့သို့ မပို့ပါ', 'You don\'t deliver to this city'),
                            style: const TextStyle(color: Brand.red, fontWeight: FontWeight.w700),
                          )
                        else ...[
                          KV(context.t('ပို့ခ', 'Delivery'), q.free ? context.t('အခမဲ့', 'FREE') : ks(context, q.base)),
                          if (calcCod) KV('COD fee', codOk ? ks(context, q.cod) : context.t('COD မရ', 'No COD here')),
                          KV(context.t('ကြာချိန်', 'Time'), q.days.isEmpty ? '—' : daysText(context, q.days)),
                          const Divider(),
                          KV(context.t('ဝယ်သူ ပေးရမည်', 'Buyer pays'), ks(context, calcGoods + q.ship + (calcCod && codOk ? q.cod : 0)), big: true),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              children: [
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
              ],
            ),
          ),
        ),
      ],
    );
  }
}
