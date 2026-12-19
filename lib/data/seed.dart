import 'models.dart';

String ymd(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
String ym(DateTime d) => ymd(d).substring(0, 7);

/// Demo data. Dates are relative to today so "this month" always has activity.
class Seed {
  final DateTime now;
  Seed(this.now);

  String ago(int days) => ymd(now.subtract(Duration(days: days)));
  String get prevMonth => ym(DateTime(now.year, now.month - 1, 1));

  List<Buyer> buyers() => [
        Buyer(id: 'b1', name: 'Ko Aung', phone: '09 450 123 456', email: 'aung@example.com', password: 'demo123',
            address: 'No. 12, Bogyoke Road, Lanmadaw, Yangon', refundKpay: '09 450 123 456'),
      ];

  List<Seller> sellers() => [
        Seller(id: 's1', name: 'Ma Hla Fashion', nameMm: 'မလှ ဖက်ရှင်', owner: 'Daw Hla Hla', email: 'hla@example.com',
            password: 'demo123', phone: '09 777 111 222', city: 'Yangon', status: SellerStatus.approved, rating: 4.7,
            reviews: 38, joined: '2026-10', colour: 0xFFD9486A,
            kpay: Wallet(name: 'Daw Hla Hla', phone: '09 777 111 222', sample: true),
            wave: Wallet(name: 'Daw Hla Hla', phone: '09 777 111 222', sample: true),
            delivery: 2500, deliveryOther: 4500, cod: true, codFee: 1000, codLocalOnly: true,
            rates: [CityRate('Mandalay', 4000, '2-4'), CityRate('Nay Pyi Taw', 4000, '2-3'), CityRate('Bago', 3000, '1-2')],
            localCities: ['Thanlyin'], freeOver: 60000, freeLocalOnly: true,
            pickup: true, pickupAddress: 'Room 12, Bogyoke Market (West wing), Pabedan, Yangon',
            pickupHours: 'Tue–Sun 10:00–17:00', pickupNote: 'Please call before you come',
            viber: '09 777 111 222', facebook: 'facebook.com/mahlafashion', showViber: true, showFacebook: true),
        Seller(id: 's2', name: 'Mandalay Phone Shop', nameMm: 'မန္တလေး ဖုန်းဆိုင်', owner: 'U Kyaw Zin',
            email: 'kyaw@example.com', password: 'demo123', phone: '09 680 333 444', city: 'Mandalay',
            status: SellerStatus.approved, rating: 4.4, reviews: 61, joined: '2026-09', colour: 0xFF3567CF,
            kpay: Wallet(name: 'U Kyaw Zin', phone: '09 680 333 444', sample: true),
            delivery: 4000, deliveryOther: 6000, cod: false, daysLocal: '1', daysOther: '3-5',
            rates: [CityRate('Yangon', 5000, '2-3')],
            freeOver: 500000,
            facebook: 'facebook.com/mdyphoneshop', showFacebook: true),
        Seller(id: 's3', name: 'Shwe Taung Snacks', nameMm: 'ရွှေတောင် မုန့်ဆိုင်', owner: 'Ma Thandar',
            email: 'thandar@example.com', password: 'demo123', phone: '09 420 555 666', city: 'Bago',
            status: SellerStatus.approved, rating: 4.8, reviews: 22, joined: '2026-11', colour: 0xFFD67B12,
            kpay: Wallet(name: 'Ma Thandar', phone: '09 420 555 666', sample: true),
            wave: Wallet(name: 'Ma Thandar', phone: '09 420 555 666', sample: true),
            delivery: 3000, deliveryOther: 3500, cod: true, codPercent: true, codPct: 2,
            pickup: true, pickupAddress: 'No. 7, Main Road, near Shwemawdaw Pagoda, Bago', pickupHours: 'Daily 8:00–20:00',
            viber: '09 420 555 666', showViber: true),
        Seller(id: 's4', name: 'Thida Cosmetics', nameMm: 'သီတာ အလှကုန်', owner: 'Ma Thida', phone: '09 950 777 888',
            city: 'Yangon', status: SellerStatus.pending, joined: ym(now), applied: ago(1), colour: 0xFFA24FC4,
            kpay: Wallet(name: 'Ma Thida', phone: '09 950 777 888', sample: true)),
      ];

  List<Product> products() => [
        Product(id: 'p1', sellerId: 's1', sub: 'w-htamein', nameMm: 'ပိုးလုံချည် (အမျိုးသမီး)', nameEn: 'Silk longyi (women)', price: 35000,
            stock: 8, category: 'fashion', listed: ago(24), description: 'မန္တလေး ပိုးထည်၊ အရောင် ၄ မျိုး။ / Mandalay silk, 4 colours.',
            colours: ['Red', 'Maroon', 'Navy', 'Gold'], brand: 'Mandalay Silk', material: '100% silk',
            details: 'Length 2 yd (183 cm)'),
        Product(id: 'p2', sellerId: 's1', sub: 'w-tops', nameMm: 'ချည်အင်္ကျီ', nameEn: 'Cotton blouse', price: 18500, stock: 12,
            category: 'fashion', listed: ago(12), description: 'အရွယ် S–XL ရနိုင်သည်။ / Sizes S to XL.',
            sizes: ['S', 'M', 'L', 'XL'], colours: ['White', 'Pink', 'Blue'], material: 'Cotton',
            details: 'Chest: S 34" · M 36" · L 38" · XL 40"'),
        Product(id: 'p3', sellerId: 's1', sub: 'w-bags', nameMm: 'ရှမ်းလွယ်အိတ်', nameEn: 'Shan shoulder bag', price: 12000, stock: 5,
            category: 'bag', listed: ago(9), description: 'လက်ရက် ချည်ထည်။ / Hand-woven cotton.',
            colours: ['Red', 'Black', 'Green'], material: 'Hand-woven cotton', details: '30 × 35 cm, strap 120 cm'),
        Product(id: 'p4', sellerId: 's1', sub: 'w-shoes', nameMm: 'ကတ္တီပါ ဖိနပ်', nameEn: 'Velvet slippers', price: 15000, stock: 0,
            category: 'bag', listed: ago(6), description: 'အရွယ် ၆ မှ ၁၀။ / Sizes 6 to 10.',
            sizes: ['6', '7', '8', '9', '10'], colours: ['Black', 'Maroon'], material: 'Velvet, rubber sole'),
        Product(id: 'p5', sellerId: 's2', sub: 'p-phone', nameMm: 'Redmi Note 13', nameEn: 'Redmi Note 13',
            price: 520000, stock: 4, category: 'phone', listed: ago(29), description: 'ဆိုင်အာမခံ ၆ လ။ / 6-month shop warranty.',
            sizes: ['128GB', '256GB'], optionPrices: {'128GB': 460000}, colours: ['Black', 'Blue'], brand: 'Xiaomi',
            specs: {'model': 'Note 13 4G', 'ram': '8GB', 'warranty': '6 months shop warranty', 'sim': 'Dual SIM'},
            details: '6.67" AMOLED screen'),
        Product(id: 'p6', sellerId: 's2', sub: 'p-charge', nameMm: 'အမြန်အားသွင်းကြိုး 20W', nameEn: 'Fast charger 20W', price: 9500,
            stock: 30, category: 'phone', listed: ago(11), description: 'Type-C ကြိုးပါ။ / Type-C cable included.',
            colours: ['White'], details: '20 W, Type-C, 1 m cable'),
        Product(id: 'p7', sellerId: 's2', sub: 'p-phone', nameMm: 'iPhone 15 Pro (256GB)', nameEn: 'iPhone 15 Pro (256GB)',
            price: 1200000, stock: 1, category: 'phone', listed: ago(8), used: true,
            description: 'သုံးပြီးသား၊ ဘက်ထရီ ၉၁%။ / Used, battery 91%.', colours: ['Natural titanium'], brand: 'Apple',
            specs: {'model': 'A3102', 'ram': '8GB', 'battery': '91%', 'warranty': '1 month shop warranty'}, details: 'Box included'),
        Product(id: 'p8', sellerId: 's2', sub: 'p-audio', nameMm: 'ကြိုးမဲ့ နားကြပ်', nameEn: 'Wireless earbuds', price: 25000, stock: 15,
            category: 'phone', listed: ago(7), description: 'ဘက်ထရီ ၂၀ နာရီ။ / 20-hour battery.',
            colours: ['Black', 'White'], details: 'Bluetooth 5.3 · 20 h battery'),
        Product(id: 'p9', sellerId: 's3', sub: 'f-tea', nameMm: 'လက်ဖက်သုပ် အစုံ', nameEn: 'Tea-leaf salad set', price: 6500, stock: 40,
            category: 'food', listed: ago(34), description: 'ပဲကြော်၊ နှမ်း၊ ကြက်သွန်ဖြူကြော် ပါ။ / With fried beans, sesame and garlic.',
            sizes: ['250g', '500g'], optionPrices: {'500g': 12000}, colours: ['Original', 'Spicy'],
            specs: {'net': '250 g / 500 g', 'expiry': 'Best within 3 months', 'ingredients': 'Pickled tea leaves, fried beans, sesame, garlic, peanut oil',
              'keep': 'Keep in a cool, dry place', 'madeIn': 'Myanmar'}),
        Product(id: 'p10', sellerId: 's3', sub: 'b-thanaka', nameMm: 'သနပ်ခါး တုံး', nameEn: 'Thanaka log', price: 3000, stock: 25,
            category: 'beauty', listed: ago(13), description: 'ရွှေဘို သနပ်ခါး။ / Shwebo thanaka.', details: 'Log about 15 cm'),
        Product(id: 'p11', sellerId: 's3', sub: 'f-tea', nameMm: 'လက်ဖက်စို ၅၀၀ ဂရမ်', nameEn: 'Pickled tea leaves 500g', price: 8000,
            stock: 0, category: 'food', listed: ago(10), description: 'ရှမ်းပြည် လက်ဖက်။ / From Shan State.',
            details: 'Net 500 g'),
        Product(id: 'p12', sellerId: 's3', sub: 'h-store', nameMm: 'ဝါးခြင်းတောင်း', nameEn: 'Bamboo basket', price: 7500, stock: 9,
            category: 'home', listed: ago(5), description: 'လက်လုပ် ဝါးထည်။ / Handmade bamboo.', material: 'Bamboo',
            details: '35 cm across'),
        Product(id: 'p14', sellerId: 's3', sub: 'f-home', nameMm: 'မုန့်လုံးကြော် (အော်ဒါ)', nameEn: 'Fried rice-balls (to order)', price: 5000,
            stock: 50, category: 'food', listed: ago(3), readyDays: 2,
            description: 'အော်ဒါရမှ လတ်လတ်ဆတ်ဆတ် ကြော်ပေးသည်။ / Freshly made after you order.',
            sizes: ['10 pcs', '20 pcs'], optionPrices: {'20 pcs': 9500},
            specs: {'expiry': 'Eat within 2 days', 'keep': 'Room temperature'}),
        Product(id: 'p15', sellerId: 's1', sub: 'o-books', nameMm: 'ရွှေမြို့တော် ဝတ္ထုတို', nameEn: 'Golden City short stories', price: 6000, stock: 6,
            category: 'books', listed: ago(4), sizes: ['Paperback', 'Hardcover'], optionPrices: {'Hardcover': 9000},
            specs: {'author': 'Ma Ma Lay', 'language': 'Myanmar', 'pages': '220'}),
        Product(id: 'p13', sellerId: 's4', sub: 'b-makeup', nameMm: 'နှုတ်ခမ်းနီ', nameEn: 'Lipstick', price: 9000, stock: 20,
            category: 'beauty', listed: ago(6), description: 'အရောင် ၆ မျိုး။ / 6 shades.'),
      ];

  OrderItem _i(String pid, String mm, String en, int qty, int price, {String size = '', String colour = ''}) =>
      OrderItem(productId: pid, nameMm: mm, nameEn: en, qty: qty, price: price, size: size, colour: colour);

  List<Order> orders() {
    const addrAung = 'No. 12, Bogyoke Road, Lanmadaw, Yangon';
    const addrSu = 'Room 5B, Pyay Road, Kamayut, Yangon';
    return [
      Order(id: 'SZ-1041', buyerId: 'b1', buyerName: 'Ko Aung', buyerPhone: '09 450 123 456', buyerRefund: 'KBZPay 09 450 123 456',
          sellerId: 's1', items: [_i('p2', 'ချည်အင်္ကျီ', 'Cotton blouse', 2, 18500, size: 'M', colour: 'White')],
          delivery: 2500, total: 39500, method: PayMethod.kpay, proof: 'sample', txn: '208814',
          status: OrderStatus.checking, city: 'Yangon', address: addrAung, created: ago(1),
          log: [LogEntry(ago(1), 'Order placed, KBZPay screenshot sent')]),
      Order(id: 'SZ-1040', buyerId: 'b1', buyerName: 'Ko Aung', buyerPhone: '09 450 123 456', sellerId: 's2',
          items: [_i('p6', 'အမြန်အားသွင်းကြိုး 20W', 'Fast charger 20W', 1, 9500)], delivery: 6000, total: 15500,
          method: PayMethod.kpay, proof: 'sample', txn: '556120', status: OrderStatus.shipped, city: 'Yangon',
          address: addrAung, created: ago(3),
          log: [LogEntry(ago(3), 'Order placed'), LogEntry(ago(3), 'Seller confirmed payment'), LogEntry(ago(2), 'Shipped by bus parcel')]),
      Order(id: 'SZ-1039', buyerId: 'x2', buyerName: 'Ma Su', buyerPhone: '09 260 987 654', sellerId: 's1',
          items: [_i('p1', 'ပိုးလုံချည် (အမျိုးသမီး)', 'Silk longyi (women)', 1, 35000, colour: 'Navy')], delivery: 2500,
          total: 37500, method: PayMethod.wave, proof: 'sample', txn: '771203', status: OrderStatus.confirmed,
          city: 'Yangon', address: addrSu, created: ago(2),
          log: [LogEntry(ago(2), 'Order placed'), LogEntry(ago(2), 'Seller confirmed payment')]),
      Order(id: 'SZ-1038', buyerId: 'x2', buyerName: 'Ma Su', buyerPhone: '09 260 987 654', sellerId: 's1',
          items: [_i('p4', 'ကတ္တီပါ ဖိနပ်', 'Velvet slippers', 1, 15000, size: '7', colour: 'Black')], delivery: 2500,
          codFee: 1000, total: 18500, method: PayMethod.cod, status: OrderStatus.confirmed, city: 'Yangon',
          address: addrSu, created: ago(1), log: [LogEntry(ago(1), 'Order placed (cash on delivery)')]),
      Order(id: 'SZ-1037', buyerId: 'x3', buyerName: 'Ko Min', buyerPhone: '09 790 222 101', sellerId: 's1',
          items: [
            _i('p4', 'ကတ္တီပါ ဖိနပ်', 'Velvet slippers', 1, 15000, size: '8', colour: 'Maroon'),
            _i('p3', 'ရှမ်းလွယ်အိတ်', 'Shan shoulder bag', 1, 12000, colour: 'Red'),
          ],
          delivery: 3000, total: 30000, method: PayMethod.kpay, proof: 'sample', txn: '610447',
          status: OrderStatus.delivered, city: 'Yangon', address: 'No. 8, 33rd Street, Kyauktada, Yangon',
          created: ago(2),
          log: [LogEntry(ago(2), 'Order placed'), LogEntry(ago(2), 'Seller confirmed payment'), LogEntry(ago(1), 'Delivered')]),
      Order(id: 'SZ-1036', buyerId: 'b1', buyerName: 'Ko Aung', buyerPhone: '09 450 123 456', sellerId: 's3',
          items: [_i('p9', 'လက်ဖက်သုပ် အစုံ', 'Tea-leaf salad set', 2, 6500)], delivery: 3800, codFee: 260, total: 17060,
          method: PayMethod.cod, status: OrderStatus.delivered, city: 'Yangon', address: addrAung, created: ago(8),
          log: [LogEntry(ago(8), 'Order placed (cash on delivery)'), LogEntry(ago(7), 'Shipped'), LogEntry(ago(5), 'Delivered, cash received')]),
      Order(id: 'SZ-1034', buyerId: 'x4', buyerName: 'Ma Nwe', buyerPhone: '09 250 444 818', sellerId: 's1',
          items: [_i('p1', 'ပိုးလုံချည် (အမျိုးသမီး)', 'Silk longyi (women)', 1, 35000, colour: 'Maroon')], delivery: 0,
          total: 35000, method: PayMethod.shop, status: OrderStatus.shipped, pickup: true, pickupCode: '4821',
          city: 'Yangon', address: 'Self-collection: Room 12, Bogyoke Market (West wing), Pabedan, Yangon',
          created: ago(1),
          log: [LogEntry(ago(1), 'Order placed (self-collection, pay at shop)'), LogEntry(ago(1), 'Ready for collection')]),
      Order(id: 'SZ-1031', buyerId: 'x5', buyerName: 'Daw Mya', buyerPhone: '09 450 777 303', sellerId: 's1',
          items: [_i('p1', 'ပိုးလုံချည် (အမျိုးသမီး)', 'Silk longyi (women)', 2, 35000, colour: 'Red')], delivery: 3000,
          total: 73000, method: PayMethod.wave, proof: 'sample', txn: '118265', status: OrderStatus.delivered,
          city: 'Yangon', address: 'No. 21, Inya Road, Kamayut, Yangon', created: ago(20),
          log: [LogEntry(ago(20), 'Order placed'), LogEntry(ago(20), 'Seller confirmed payment'), LogEntry(ago(18), 'Delivered')]),
      Order(id: 'SZ-1028', buyerId: 'x6', buyerName: 'Ko Htet', buyerPhone: '09 420 111 909', sellerId: 's1',
          items: [_i('p1', 'ပိုးလုံချည် (အမျိုးသမီး)', 'Silk longyi (women)', 1, 35000, colour: 'Gold')], delivery: 2500,
          total: 37500, method: PayMethod.kpay, proof: 'sample', txn: '903311', status: OrderStatus.cancelled,
          city: 'Yangon', address: 'Hlaing, Yangon', created: ago(23),
          log: [LogEntry(ago(23), 'Order placed'), LogEntry(ago(23), 'Cancelled by buyer')]),
    ];
  }

  List<Report> reports() => [
        Report(id: 'R-07', aboutProduct: true, target: 'p7', reason: 'scam',
            note: 'Price far below market, asks to pay first.', by: 'Ko Ye', date: ago(2)),
        Report(id: 'R-06', aboutProduct: false, target: 's3', reason: 'late', note: 'Order took 9 days.', by: 'Ma Nwe',
            date: ago(6)),
      ];

  List<Invoice> invoices() => [
        Invoice(sellerId: 's1', month: prevMonth, count: 14, paid: true, paidOn: ago(10)),
        Invoice(sellerId: 's2', month: prevMonth, count: 9),
        Invoice(sellerId: 's3', month: prevMonth, count: 6, paid: true, paidOn: ago(8)),
      ];

  List<CartLine> cart() => [CartLine(productId: 'p3', qty: 1, colour: 'Red')];
}
