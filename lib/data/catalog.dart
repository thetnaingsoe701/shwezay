import 'package:material_ui/material_ui.dart';

class Category {
  final String id, mm, en;
  final Color colour;
  final IconData icon;
  const Category(this.id, this.mm, this.en, this.colour, this.icon);
}

const categories = <Category>[
  Category('fashion', 'အဝတ်အထည်', 'Fashion', Color(0xFFD9486A), Icons.checkroom_rounded),
  Category('phone', 'ဖုန်းနှင့် အသုံးအဆောင်', 'Phones', Color(0xFF3567CF), Icons.smartphone_rounded),
  Category('food', 'အစားအသောက်', 'Food', Color(0xFFD67B12), Icons.ramen_dining_rounded),
  Category('beauty', 'အလှကုန်', 'Beauty', Color(0xFFA24FC4), Icons.spa_rounded),
  Category('home', 'အိမ်သုံး', 'Home', Color(0xFF16907F), Icons.chair_rounded),
  Category('bag', 'အိတ်နှင့် ဖိနပ်', 'Bags & shoes', Color(0xFF8A5632), Icons.shopping_bag_rounded),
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
