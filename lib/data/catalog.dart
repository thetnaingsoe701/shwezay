import 'package:material_ui/material_ui.dart';

/// A detail field a category asks sellers to fill in (all optional).
class SpecField {
  final String key, mm, en, hint;
  const SpecField(this.key, this.mm, this.en, [this.hint = '']);
}

class Category {
  final String id, mm, en;
  final Color colour;
  final IconData icon;
  // names of the two buyer choices (stored in Product.sizes / Product.colours); '' = not used
  final String opt1Mm, opt1En, opt1Hint, opt2Mm, opt2En, opt2Hint;
  final List<SpecField> specs;
  const Category(this.id, this.mm, this.en, this.colour, this.icon,
      {this.opt1Mm = 'အရွယ်အစား', this.opt1En = 'Size', this.opt1Hint = 'S, M, L, XL',
      this.opt2Mm = 'အရောင်', this.opt2En = 'Colour', this.opt2Hint = 'Red, Black', this.specs = const []});
  bool get hasOpt2 => opt2En.isNotEmpty;
}

const _material = SpecField('material', 'ပစ္စည်းသား', 'Material', 'Cotton, leather, wood...');
const _madeIn = SpecField('madeIn', 'ထုတ်လုပ်သည့်နိုင်ငံ', 'Made in', 'Myanmar, Thailand...');
const _warranty = SpecField('warranty', 'အာမခံ', 'Warranty', '6 months shop warranty');
const _expiry = SpecField('expiry', 'သက်တမ်းကုန်ရက်', 'Expiry / best before', '2027-06');
const _dims = SpecField('dimensions', 'အရွယ် (အလျား x အနံ x အမြင့်)', 'Dimensions', '40 x 30 x 20 cm');
const _model = SpecField('model', 'မော်ဒယ်', 'Model', '');

const categories = <Category>[
  Category('fashion', 'အဝတ်အထည်', 'Fashion', Color(0xFFD9486A), Icons.checkroom_rounded,
      specs: [_material, SpecField('fit', 'အရွယ်အစား လမ်းညွှန်', 'Size guide', 'M = chest 38 in, length 27 in'), SpecField('care', 'ထိန်းသိမ်းနည်း', 'Care', 'Hand wash, cold water')]),
  Category('bag', 'အိတ်နှင့် ဖိနပ်', 'Bags & shoes', Color(0xFF8A5632), Icons.shopping_bag_rounded,
      opt1Mm: 'အရွယ်/ဖိနပ်ဆိုဒ်', opt1En: 'Size', opt1Hint: '38, 39, 40, 41', specs: [_material, _dims]),
  Category('phone', 'ဖုန်းနှင့် အသုံးအဆောင်', 'Phones & gadgets', Color(0xFF3567CF), Icons.smartphone_rounded,
      opt1Mm: 'Storage', opt1En: 'Storage', opt1Hint: '128GB, 256GB',
      specs: [_model, SpecField('ram', 'RAM', 'RAM', '8GB'), _warranty, SpecField('battery', 'ဘက်ထရီ အခြေအနေ', 'Battery health', '92% (used phones)'), SpecField('sim', 'SIM', 'SIM', 'Dual SIM')]),
  Category('electronics', 'လျှပ်စစ်ပစ္စည်း', 'Electronics', Color(0xFF2B7A9E), Icons.tv_rounded,
      opt1Mm: 'အမျိုးအစား', opt1En: 'Type', opt1Hint: '32 inch, 43 inch',
      specs: [_model, SpecField('power', 'ပါဝါ / ဗို့', 'Power / voltage', '220V, 1200W'), _warranty, _dims, _madeIn]),
  Category('beauty', 'အလှကုန်', 'Beauty', Color(0xFFA24FC4), Icons.spa_rounded,
      opt1Mm: 'ပမာဏ', opt1En: 'Size', opt1Hint: '30ml, 50ml', opt2Mm: 'အရောင် (Shade)', opt2En: 'Shade', opt2Hint: 'Light, Natural',
      specs: [SpecField('skin', 'အသားအရေ အမျိုးအစား', 'Skin type', 'All, oily, dry'), _expiry, SpecField('fda', 'FDA မှတ်ပုံတင်အမှတ်', 'FDA registration no.', ''), _madeIn]),
  Category('food', 'အစားအသောက်', 'Food & snacks', Color(0xFFD67B12), Icons.ramen_dining_rounded,
      opt1Mm: 'ထုပ်ပိုးအရွယ်', opt1En: 'Pack size', opt1Hint: '250g, 500g, 1kg', opt2Mm: 'အရသာ', opt2En: 'Flavour', opt2Hint: 'Original, Spicy',
      specs: [SpecField('net', 'အသားတင် အလေးချိန်/ပမာဏ', 'Net weight / volume', '250 g'), _expiry, SpecField('ingredients', 'ပါဝင်ပစ္စည်း', 'Ingredients', ''), SpecField('keep', 'သိမ်းဆည်းနည်း', 'How to keep', 'Keep in a cool, dry place'), _madeIn]),
  Category('home', 'အိမ်နှင့် မီးဖိုချောင်', 'Home & kitchen', Color(0xFF16907F), Icons.chair_rounded, specs: [_material, _dims, _warranty]),
  Category('baby', 'ကလေးနှင့် မိခင်', 'Baby & kids', Color(0xFFE0749B), Icons.child_friendly_rounded,
      specs: [SpecField('age', 'အသက်အပိုင်းအခြား', 'Age range', '0-6 months'), _material, _madeIn]),
  Category('books', 'စာအုပ်နှင့် စာရေးကိရိယာ', 'Books & stationery', Color(0xFF5B6B2E), Icons.menu_book_rounded,
      opt1Mm: 'အမျိုးအစား', opt1En: 'Edition', opt1Hint: 'Paperback, Hardcover', opt2Mm: '', opt2En: '', opt2Hint: '',
      specs: [SpecField('author', 'စာရေးသူ', 'Author', ''), SpecField('publisher', 'ထုတ်ဝေသူ', 'Publisher', ''), SpecField('language', 'ဘာသာစကား', 'Language', 'Myanmar'), SpecField('pages', 'စာမျက်နှာ', 'Pages', '240')]),
  Category('sports', 'အားကစား', 'Sports', Color(0xFF2E8B57), Icons.sports_soccer_rounded, specs: [_material, _dims]),
  Category('motor', 'ဆိုင်ကယ်/ကား ပစ္စည်း', 'Motorbike & car', Color(0xFF55595E), Icons.two_wheeler_rounded,
      opt1Mm: 'အမျိုးအစား', opt1En: 'Type', opt1Hint: 'Front, Rear',
      specs: [SpecField('fits', 'တပ်ဆင်နိုင်သော မော်ဒယ်', 'Fits model', 'Honda Wave 110'), SpecField('partNo', 'Part no.', 'Part no.', ''), SpecField('genuine', 'စစ်/အတု', 'Genuine or copy', 'Genuine'), _warranty]),
  Category('garden', 'အပင်နှင့် ဥယျာဉ်', 'Plants & garden', Color(0xFF3E9B3A), Icons.local_florist_rounded,
      opt1Hint: 'Small, Medium, Large', opt2Mm: 'မျိုး', opt2En: 'Variety', opt2Hint: '',
      specs: [SpecField('height', 'အမြင့်', 'Height', '30 cm'), SpecField('care', 'စောင့်ရှောက်နည်း', 'Care', 'Half sun, water every 2 days')]),
  Category('handmade', 'လက်မှုပစ္စည်း', 'Handmade', Color(0xFFB5651D), Icons.palette_rounded,
      specs: [_material, SpecField('maker', 'ပြုလုပ်သူ/ဒေသ', 'Made by / where', 'Inle Lake weavers'), _dims]),
  Category('pets', 'အိမ်မွေးတိရစ္ဆာန်', 'Pets', Color(0xFF9C6B30), Icons.pets_rounded,
      opt2Mm: 'အရသာ', opt2En: 'Flavour', opt2Hint: 'Chicken, Fish',
      specs: [SpecField('pet', 'မည်သည့် တိရစ္ဆာန်အတွက်', 'For which pet', 'Cats'), SpecField('net', 'အသားတင်', 'Net weight', '1.5 kg'), _expiry]),
  Category('other', 'အခြား', 'Others', Color(0xFF6F7780), Icons.category_rounded,
      opt1Mm: 'ရွေးချယ်စရာ', opt1En: 'Option', opt1Hint: 'A, B, C'),
];

Category categoryOf(String id) => categories.firstWhere((c) => c.id == id, orElse: () => categories.first);

/// Words that block a listing (banned items: medicine, alcohol, tobacco, weapons, gambling).
const bannedWords = [
  'ဆေး', 'medicine', 'drug', 'pill', 'အရက်', 'alcohol', 'beer', 'whisky', 'wine', 'gun', 'weapon', 'သေနတ်',
  'ဓား', 'knife', 'vape', 'ဆေးလိပ်', 'cigarette', 'လောင်းကစား', 'gambling',
];

const cities = [
  'Yangon', 'Mandalay', 'Nay Pyi Taw', 'Bago', 'Mawlamyine', 'Taunggyi', 'Pathein', 'Monywa', 'Magway', 'Pyay',
  'Meiktila', 'Myitkyina', 'Sittwe', 'Dawei', 'Lashio', 'Hpa-An', 'Thanlyin', 'Sagaing', 'Pyin Oo Lwin', 'Myeik',
  'Hinthada',
];

const cityMm = {
  'Yangon': 'ရန်ကုန်', 'Mandalay': 'မန္တလေး', 'Nay Pyi Taw': 'နေပြည်တော်', 'Bago': 'ပဲခူး',
  'Mawlamyine': 'မော်လမြိုင်', 'Taunggyi': 'တောင်ကြီး', 'Pathein': 'ပုသိမ်', 'Monywa': 'မုံရွာ', 'Magway': 'မကွေး',
  'Pyay': 'ပြည်', 'Meiktila': 'မိတ္ထီလာ', 'Myitkyina': 'မြစ်ကြီးနား', 'Sittwe': 'စစ်တွေ', 'Dawei': 'ထားဝယ်',
  'Lashio': 'လားရှိုး', 'Hpa-An': 'ဘားအံ', 'Thanlyin': 'သန်လျင်', 'Sagaing': 'စစ်ကိုင်း', 'Pyin Oo Lwin': 'ပြင်ဦးလွင်',
  'Myeik': 'မြိတ်', 'Hinthada': 'ဟင်္သာတ',
};

const _swatches = {
  'red': Color(0xFFD23A2E), 'black': Color(0xFF111111), 'white': Color(0xFFF4F4F4), 'blue': Color(0xFF2F5FD0),
  'green': Color(0xFF1F8A4C), 'pink': Color(0xFFE86A9A), 'gold': Color(0xFFD4A017), 'brown': Color(0xFF7A4A2A),
  'grey': Color(0xFF8A8F94), 'gray': Color(0xFF8A8F94), 'purple': Color(0xFF7D4CC2), 'maroon': Color(0xFF7A1F2B),
  'navy': Color(0xFF1D2B5A), 'yellow': Color(0xFFF4C400), 'orange': Color(0xFFE57A1F), 'cream': Color(0xFFEFE3C8),
  'silver': Color(0xFFC0C4C8), 'titanium': Color(0xFFB9B4AA), 'beige': Color(0xFFD9C7A7),
};

Color swatchOf(String name) =>
    _swatches[name.toLowerCase().trim().split(RegExp(r'\s+')).last] ?? const Color(0xFFBBBBBB);
