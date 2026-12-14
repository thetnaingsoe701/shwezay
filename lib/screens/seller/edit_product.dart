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
  bool used = false;
  bool hidden = false;
  List<String> photos = [];
  Product? existing;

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
      used = p.used;
      hidden = p.hidden;
      photos = [...p.photos];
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
    final draft = Product(
      id: existing?.id ?? 'p${DateTime.now().microsecondsSinceEpoch}',
      sellerId: st.sellerId!,
      nameMm: mm.text.trim().isEmpty ? en.text.trim() : mm.text.trim(),
      nameEn: en.text.trim().isEmpty ? mm.text.trim() : en.text.trim(),
      price: n,
      stock: k,
      category: category,
      listed: existing?.listed ?? st.today,
      description: desc.text.trim(),
      sizes: _split(sizes.text),
      colours: _split(colours.text),
      brand: brand.text.trim(),
      material: material.text.trim(),
      used: used,
      weight: double.tryParse(asciiDigits(weight.text).trim()) ?? 0.5,
      details: details.text.trim(),
      photos: photos,
      hidden: hidden,
    );
    if (!okOr(context, st.saveProduct(existing, draft))) return;
    toast(context, existing == null ? context.t('တင်ပြီး။ 100 ကျပ် ကို ဒီလ invoice ထဲ ထည့်ပြီး', 'Listed. 100 MMK added to this month\'s invoice') : context.t('သိမ်းပြီး', 'Saved'));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    return Scaffold(
      appBar: pageBar(context, existing == null ? context.t('ပစ္စည်းအသစ်', 'New product') : context.t('ပစ္စည်းပြင်ရန်', 'Edit product')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(context.t('ဓာတ်ပုံ (၄ ပုံအထိ)', 'Photos (up to 4)'), style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        SizedBox(
          height: 96,
          child: ListView(scrollDirection: Axis.horizontal, children: [
            for (var i = 0; i < photos.length; i++)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Stack(children: [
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
                ]),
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
                  decoration: BoxDecoration(border: Border.all(color: Brand.green, width: 1.4), borderRadius: BorderRadius.circular(12), color: Brand.greenLight),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.add_a_photo_outlined, color: Brand.green),
                    Text(context.t('ထည့်ရန်', 'Add'), style: const TextStyle(color: Brand.green)),
                  ]),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 16),
        Field(context.t('အမည် (မြန်မာ)', 'Name (Myanmar)'), mm),
        Field(context.t('အမည် (English)', 'Name (English)'), en),
        DropdownButtonFormField<String>(
          initialValue: category,
          decoration: InputDecoration(labelText: context.t('အမျိုးအစား', 'Category')),
          items: [for (final c in categories) DropdownMenuItem(value: c.id, child: Text(context.mm ? c.mm : c.en))],
          onChanged: (v) => setState(() => category = v!),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: Field(context.t('ဈေးနှုန်း (ကျပ်)', 'Price (MMK)'), price, keyboard: TextInputType.number)),
          const SizedBox(width: 10),
          Expanded(child: Field(context.t('လက်ကျန်', 'Stock'), stock, keyboard: TextInputType.number)),
        ]),
        Field(context.t('ဖော်ပြချက်', 'Description'), desc, maxLines: 3),
        Field(context.t('အရွယ်အစားများ (ကော်မာခြား)', 'Sizes (comma separated)'), sizes, hint: 'S, M, L, XL'),
        Field(context.t('အရောင်များ (ကော်မာခြား)', 'Colours (comma separated)'), colours, hint: 'Red, Black'),
        Row(children: [
          Expanded(child: Field(context.t('အမှတ်တံဆိပ်', 'Brand'), brand)),
          const SizedBox(width: 10),
          Expanded(child: Field(context.t('ပစ္စည်းသား', 'Material'), material)),
        ]),
        Field(
            context.t('ထုပ်ပိုးပြီး အလေးချိန် (kg)', 'Packed weight (kg)') +
                (st.myShop?.extraMode == ExtraMode.weight ? '' : context.t(' – မထည့်လည်းရ', ' – optional')),
            weight,
            keyboard: const TextInputType.numberWithOptions(decimal: true),
            hint: '0.5'),
        Field(context.t('အခြား အသေးစိတ်', 'Other details'), details, hint: context.t('ဥပမာ အလျား 2 ကိုက်', 'e.g. Length 2 yd · 250 g')),
        SegmentedButton<bool>(
          segments: [ButtonSegment(value: false, label: Text(context.t('အသစ်', 'New'))), ButtonSegment(value: true, label: Text(context.t('အဟောင်း', 'Used')))],
          selected: {used},
          onSelectionChanged: (v) => setState(() => used = v.first),
        ),
        const SizedBox(height: 8),
        if (existing == null)
          Banner2(context.t('Listing fee 100 ကျပ်ကို ${monthName(st.month, true)} invoice ထဲ ပေါင်းထည့်ပါမည်။ App ထဲတွင် ပေးရန်မလိုပါ။',
              'A 100 MMK listing fee will be added to your ${monthName(st.month, false)} invoice. Nothing to pay in the app.'))
        else
          Tick(hidden, (v) => setState(() => hidden = v), context.t('ဝယ်သူများထံမှ ဖျောက်ထားမည်', 'Hide from buyers')),
        const SizedBox(height: 8),
        FilledButton(onPressed: _save, child: Text(context.t('သိမ်းမည်', 'Save'))),
        if (existing != null)
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Brand.red),
            onPressed: () async {
              if (await confirm(context,
                  title: context.t('ပစ္စည်းဖျက်မည်လား', 'Delete this product?'),
                  body: context.t('ဒီလအတွက် 100 ကျပ် fee မလျော့ပါ (sample rule)။', 'This month\'s 100 MMK fee stays on the invoice (sample rule).'),
                  ok: context.t('ဖျက်မည်', 'Delete'),
                  danger: true)) {
                st.deleteProduct(existing!);
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: Text(context.t('ပစ္စည်းဖျက်မည်', 'Delete product')),
          ),
        const SizedBox(height: 24),
      ]),
    );
  }
}
