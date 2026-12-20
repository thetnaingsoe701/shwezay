import 'package:material_ui/material_ui.dart';

import '../../app_state.dart';
import '../../data/catalog.dart';
import '../../data/models.dart';
import '../../l10n.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class EditProductPage extends StatefulWidget {
  final String? productId;
  const EditProductPage({super.key, this.productId});
  @override
  State<EditProductPage> createState() => _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  final mm = TextEditingController();
  final en = TextEditingController();
  final price = TextEditingController();
  final stock = TextEditingController(text: '1');
  final desc = TextEditingController();
  final sizes = TextEditingController();
  final colours = TextEditingController();
  final brand = TextEditingController();
  final material = TextEditingController();
  final details = TextEditingController();
  final weight = TextEditingController(text: '0.5');
  String category = 'fashion';
  String sub = '';
  bool used = false;
  bool hidden = false;
  List<String> photos = [];
  Product? existing;
  final Map<String, TextEditingController> spec = {};
  final Map<String, TextEditingController> optPrice = {};
  bool perOptionPrice = false;
  bool madeToOrder = false;
  final ready = TextEditingController(text: '3');

  TextEditingController specCtl(String key) => spec.putIfAbsent(
    key,
    () => TextEditingController(text: key == 'material' ? (existing?.specs['material'] ?? existing?.material ?? '') : (existing?.specs[key] ?? '')),
  );

  TextEditingController priceCtl(String opt) => optPrice.putIfAbsent(opt, () => TextEditingController(text: existing?.optionPrices[opt]?.toString() ?? ''));

  @override
  void initState() {
    super.initState();
    final p = widget.productId == null ? null : AppScope.read(context).product(widget.productId!);
    existing = p;
    if (p != null) {
      mm.text = p.nameMm;
      en.text = p.nameEn;
      price.text = '${p.price}';
      stock.text = '${p.stock}';
      desc.text = p.description;
      sizes.text = p.sizes.join(', ');
      colours.text = p.colours.join(', ');
      brand.text = p.brand;
      material.text = p.material;
      details.text = p.details;
      weight.text = '${p.weight}'.replaceAll(RegExp(r'\.0$'), '');
      category = p.category;
      sub = p.sub;
      used = p.used;
      hidden = p.hidden;
      photos = [...p.photos];
      perOptionPrice = p.optionPrices.isNotEmpty;
      madeToOrder = p.readyDays > 0;
      if (p.readyDays > 0) ready.text = '${p.readyDays}';
    }
  }

  List<String> _split(String v) => v.split(RegExp(r'[,،၊]')).map((x) => x.trim()).where((x) => x.isNotEmpty).take(12).toList();

  void _save() {
    final st = AppScope.read(context);
    final n = int.tryParse(asciiDigits(price.text).replaceAll(',', '').trim()) ?? 0;
    final k = int.tryParse(asciiDigits(stock.text).trim());
    if (mm.text.trim().isEmpty && en.text.trim().isEmpty) return toast(context, context.t('အမည် ထည့်ပါ', 'Enter a name'));
    if (n <= 0) return toast(context, context.t('ဈေးနှုန်း ထည့်ပါ', 'Enter a price'));
    if (k == null || k < 0) return toast(context, context.t('လက်ကျန် ထည့်ပါ', 'Enter stock'));
    final subs = subsFor(category);
    if (subs.isNotEmpty && !subs.any((x) => x.$2.id == sub)) {
      return toast(context, context.t('အမျိုးအစားခွဲ ရွေးပါ', 'Choose a sub-category'));
    }
    final cat = categoryOf(category);
    int? toInt(String v) => int.tryParse(asciiDigits(v).replaceAll(',', '').trim());
    final opts = _split(sizes.text);
    final prices = <String, int>{};
    if (perOptionPrice) {
      for (final o in opts) {
        final v = toInt(priceCtl(o).text);
        if (v != null && v > 0 && v != n) prices[o] = v;
      }
    }
    final days = madeToOrder ? (toInt(ready.text) ?? 0) : 0;
    if (madeToOrder && (days < 1 || days > 60)) return toast(context, context.t('ရက် 1 မှ 60 ထည့်ပါ', 'Enter 1 to 60 days'));
    final specs = <String, String>{
      for (final f in cat.specs)
        if (f.key != 'material' && specCtl(f.key).text.trim().isNotEmpty) f.key: specCtl(f.key).text.trim(),
    };
    final hasMaterial = cat.specs.any((f) => f.key == 'material');
    final draft = Product(
      id: existing?.id ?? 'p${DateTime.now().microsecondsSinceEpoch}',
      sellerId: st.sellerId!,
      nameMm: mm.text.trim().isEmpty ? en.text.trim() : mm.text.trim(),
      nameEn: en.text.trim().isEmpty ? mm.text.trim() : en.text.trim(),
      price: n,
      stock: k,
      category: category,
      sub: sub,
      listed: existing?.listed ?? st.today,
      description: desc.text.trim(),
      sizes: opts,
      colours: cat.hasOpt2 ? _split(colours.text) : [],
      brand: brand.text.trim(),
      material: hasMaterial ? specCtl('material').text.trim() : (existing?.material ?? ''),
      specs: specs,
      optionPrices: prices,
      readyDays: days,
      used: used,
      weight: double.tryParse(asciiDigits(weight.text).trim()) ?? 0.5,
      details: details.text.trim(),
      photos: photos,
      hidden: hidden,
    );
    if (!okOr(context, st.saveProduct(existing, draft))) return;
    toast(
      context,
      existing == null
          ? (st.feesOn
                ? context.t('တင်ပြီး။ 100 ကျပ် ကို ဒီလ ငွေတောင်းခံလွှာ ထဲ ထည့်ပြီး', 'Listed. 100 MMK added to this month\'s invoice')
                : context.t('တင်ပြီး', 'Listed'))
          : context.t('သိမ်းပြီး', 'Saved'),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    return Scaffold(
      appBar: pageBar(context, existing == null ? context.t('ပစ္စည်းအသစ်', 'New product') : context.t('ပစ္စည်းပြင်ရန်', 'Edit product')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(context.t('ဓာတ်ပုံ (၄ ပုံအထိ)', 'Photos (up to 4)'), style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          SizedBox(
            height: 96,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (var i = 0; i < photos.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Stack(
                      children: [
                        ClipRRect(borderRadius: BorderRadius.circular(12), child: Img64(photos[i], width: 96, height: 96)),
                        Positioned(
                          right: 2,
                          top: 2,
                          child: IconButton.filledTonal(
                            visualDensity: VisualDensity.compact,
                            iconSize: 16,
                            onPressed: () => setState(() => photos.removeAt(i)),
                            icon: const Icon(Icons.close),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (photos.length < 4)
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () async {
                      final x = await pickPhoto(context);
                      if (x != null) setState(() => photos.add(x));
                    },
                    child: Container(
                      width: 96,
                      decoration: BoxDecoration(
                        border: Border.all(color: Brand.green, width: 1.4),
                        borderRadius: BorderRadius.circular(12),
                        color: Brand.greenLight,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.add_a_photo_outlined, color: Brand.green),
                          Text(context.t('ထည့်ရန်', 'Add'), style: const TextStyle(color: Brand.green)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Field(context.t('အမည် (မြန်မာ)', 'Name (Myanmar)'), mm),
          Field(context.t('အမည် (English)', 'Name (English)'), en),
          DropdownButtonFormField<String>(
            initialValue: category,
            menuMaxHeight: 420,
            decoration: InputDecoration(labelText: context.t('အမျိုးအစား', 'Category')),
            items: [
              for (final c in categories)
                DropdownMenuItem(
                  value: c.id,
                  child: Row(
                    children: [
                      Icon(c.icon, size: 20, color: c.colour),
                      const SizedBox(width: 10),
                      Text(context.mm ? c.mm : c.en),
                    ],
                  ),
                ),
            ],
            onChanged: (v) => setState(() {
              category = v!;
              if (!subsFor(category).any((x) => x.$2.id == sub)) sub = '';
            }),
          ),
          const SizedBox(height: 12),
          Builder(
            builder: (context) {
              final subs = subsFor(category);
              if (subs.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DropdownButtonFormField<String>(
                  key: ValueKey('sub-$category'),
                  initialValue: subs.any((x) => x.$2.id == sub) ? sub : null,
                  menuMaxHeight: 420,
                  decoration: InputDecoration(labelText: context.t('အမျိုးအစားခွဲ (ဝယ်သူ ရှာရလွယ်စေရန်)', 'Sub-category (helps buyers find it)')),
                  items: [
                    for (final (d, x) in subs)
                      DropdownMenuItem(
                        value: x.id,
                        child: Row(
                          children: [
                            Icon(x.icon, size: 20, color: d.colour),
                            const SizedBox(width: 10),
                            Flexible(child: Text(context.mm ? '${d.mm} · ${x.mm}' : '${d.en} · ${x.en}', overflow: TextOverflow.ellipsis)),
                          ],
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() => sub = v ?? ''),
                ),
              );
            },
          ),
          Row(
            children: [
              Expanded(child: Field(context.t('ဈေးနှုန်း (ကျပ်)', 'Price (MMK)'), price, keyboard: TextInputType.number)),
              const SizedBox(width: 10),
              Expanded(child: Field(context.t('လက်ကျန်', 'Stock'), stock, keyboard: TextInputType.number)),
            ],
          ),
          Field(context.t('ဖော်ပြချက်', 'Description'), desc, maxLines: 3),
          Builder(
            builder: (context) {
              final cat = categoryOf(category);
              final o1 = context.mm ? cat.opt1Mm : cat.opt1En;
              final o2 = context.mm ? cat.opt2Mm : cat.opt2En;
              final opts = _split(sizes.text);
              return Section(
                title: context.t('ဝယ်သူ ရွေးရမည့်အရာများ', 'Choices for buyers'),
                children: [
                  Text(
                    context.t('မထည့်လည်းရ။ ကော်မာ (,) ခြား၍ ရေးပါ။', 'Optional. Separate with commas.'),
                    style: const TextStyle(color: Brand.muted, fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                  Field(o1, sizes, hint: cat.opt1Hint, onChanged: (_) => setState(() {})),
                  if (opts.length > 1) ...[
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: perOptionPrice,
                      onChanged: (v) => setState(() => perOptionPrice = v),
                      title: Text(context.t('$o1 အလိုက် ဈေးနှုန်း မတူ', 'Different price for each ${o1.toLowerCase()}')),
                      subtitle: Text(context.t('ဗလာထားလျှင် အထက်ပါ ဈေးနှုန်း', 'Leave empty to use the main price')),
                    ),
                    if (perOptionPrice)
                      for (final o in opts)
                        Row(
                          children: [
                            SizedBox(
                              width: 110,
                              child: Text(o, style: const TextStyle(fontWeight: FontWeight.w700)),
                            ),
                            Expanded(
                              child: Field(context.t('ဈေးနှုန်း', 'Price'), priceCtl(o), keyboard: TextInputType.number, hint: price.text),
                            ),
                          ],
                        ),
                  ],
                  if (cat.hasOpt2) Field(o2, colours, hint: cat.opt2Hint),
                ],
              );
            },
          ),
          Builder(
            builder: (context) {
              final cat = categoryOf(category);
              return Section(
                title: context.t('${context.mm ? cat.mm : cat.en} အသေးစိတ်', '${cat.en} details'),
                children: [
                  Text(
                    context.t('သိသလောက် ဖြည့်ပါ။ ဝယ်သူများ ပိုယုံကြည်ပါမည်။', 'Fill in what you know. Buyers trust detailed listings more.'),
                    style: const TextStyle(color: Brand.muted, fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                  Field(context.t('အမှတ်တံဆိပ်', 'Brand'), brand),
                  for (final f in cat.specs) Field(context.mm ? f.mm : f.en, specCtl(f.key), hint: f.hint.isEmpty ? null : f.hint),
                  Field(context.t('အခြား အသေးစိတ်', 'Other details'), details, maxLines: 2),
                ],
              );
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: madeToOrder,
            onChanged: (v) => setState(() => madeToOrder = v),
            title: Text(context.t('အော်ဒါရမှ ပြုလုပ်သည်', 'Made to order')),
            subtitle: Text(context.t('ဥပမာ မုန့်၊ လက်မှုပစ္စည်း၊ ချုပ်ပေးသော အဝတ်', 'e.g. cakes, handmade items, tailoring')),
          ),
          if (madeToOrder) Field(context.t('အဆင်သင့်ဖြစ်ရန် ရက်', 'Ready in (days)'), ready, keyboard: TextInputType.number, hint: '3'),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: Text(context.t('အသစ်', 'New'))),
              ButtonSegment(value: true, label: Text(context.t('အဟောင်း', 'Used'))),
            ],
            selected: {used},
            onSelectionChanged: (v) => setState(() => used = v.first),
          ),
          const SizedBox(height: 8),
          if (existing == null && st.feesOn)
            Banner2(
              context.t(
                'Listing ကြေး 100 ကျပ်ကို ${monthName(st.month, true)} ငွေတောင်းခံလွှာ ထဲ ပေါင်းထည့်ပါမည်။ App ထဲတွင် ပေးရန်မလိုပါ။',
                'A 100 MMK listing fee will be added to your ${monthName(st.month, false)} invoice. Nothing to pay in the app.',
              ),
            )
          else if (existing != null)
            Tick(hidden, (v) => setState(() => hidden = v), context.t('ဝယ်သူများထံမှ ဖျောက်ထားမည်', 'Hide from buyers')),
          const SizedBox(height: 8),
          FilledButton(onPressed: _save, child: Text(context.t('သိမ်းမည်', 'Save'))),
          if (existing != null)
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Brand.red),
              onPressed: () async {
                if (await confirm(
                  context,
                  title: context.t('ပစ္စည်းဖျက်မည်လား', 'Delete this product?'),
                  body: st.feesOn
                      ? context.t('ဒီလအတွက် 100 ကျပ် ကြေးမလျော့ပါ (နမူနာ စည်းကမ်း)။', 'This month\'s 100 MMK fee stays on the invoice (sample rule).')
                      : context.t('ဤပစ္စည်းကို ဝယ်သူများ မမြင်ရတော့ပါ။', 'Buyers will no longer see this product.'),
                  ok: context.t('ဖျက်မည်', 'Delete'),
                  danger: true,
                )) {
                  st.deleteProduct(existing!);
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: Text(context.t('ပစ္စည်းဖျက်မည်', 'Delete product')),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
