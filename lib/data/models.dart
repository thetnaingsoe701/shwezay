// Data models for Zaeelink. All money is in MMK (whole kyat).

class Wallet {
  String name;
  String phone;
  String? qr; // base64 image the seller uploaded
  bool sample; // demo only: show a sample QR

  Wallet({required this.name, required this.phone, this.qr, this.sample = false});

  Map<String, dynamic> toJson() => {'name': name, 'phone': phone, 'qr': qr, 'sample': sample};
  factory Wallet.fromJson(Map<String, dynamic> j) => Wallet(name: j['name'] ?? '', phone: j['phone'] ?? '', qr: j['qr'], sample: j['sample'] ?? false);
}

/// A seller's delivery price for one city.
class CityRate {
  String city;
  int fee;
  String days; // e.g. "2-3"
  CityRate(this.city, this.fee, [this.days = '']);
  Map<String, dynamic> toJson() => {'city': city, 'fee': fee, 'days': days};
  factory CityRate.fromJson(Map<String, dynamic> j) => CityRate(j['city'], j['fee'] ?? 0, j['days'] ?? '');
}

/// How bigger orders cost more to deliver.
enum ExtraMode { none, item, weight }

enum SellerStatus { draft, pending, approved, rejected, suspended, deleted }

class Seller {
  String id;
  String name;
  String nameMm;
  String owner;
  String email;
  String password;
  String phone;
  String city;
  SellerStatus status;
  String? rejectReason;
  double rating;
  int reviews;
  String joined; // yyyy-MM
  String applied; // yyyy-MM-dd
  int colour;
  // where buyers pay
  Wallet? kpay;
  Wallet? wave;
  Wallet? aya;
  Wallet? cb;

  /// The wallet of a kind: kpay, wave, aya or cb.
  Wallet? wallet(String k) => switch (k) {
    'kpay' => kpay,
    'wave' => wave,
    'aya' => aya,
    _ => cb,
  };
  void setWallet(String k, Wallet? w) {
    switch (k) {
      case 'kpay':
        kpay = w;
      case 'wave':
        wave = w;
      case 'aya':
        aya = w;
      default:
        cb = w;
    }
  }

  List<String> get walletsOn => [
    for (final k in walletKinds)
      if (wallet(k) != null) k,
  ];
  // delivery
  int delivery; // same city
  int deliveryOther; // other cities
  int deliveryPerItem;
  bool noOtherCities;
  String daysLocal;
  String daysOther;
  List<CityRate> rates; // prices for named cities, besides the shop's own
  List<String> localCities; // more cities charged the same as the shop's own city
  bool otherAll; // also deliver to every city not in rates, at deliveryOther
  ExtraMode extraMode;
  double kgIncluded; // weight included in the base fee
  int perKg; // per extra kg (or part of one)
  int freeOver; // free delivery when goods reach this; 0 = off
  bool freeLocalOnly;
  bool gate; // can send by highway bus / car gate
  int gateFee; // seller's fee to take the parcel to the gate
  String gateDays;
  String gateNote;
  bool cod;
  bool codPercent;
  int codFee;
  double codPct;
  bool codLocalOnly;
  // self-collection
  bool pickup;
  String pickupAddress;
  String pickupHours;
  String pickupNote;
  // contact
  String viber;
  String facebook;
  bool showViber;
  bool showFacebook;
  // verification documents (base64)
  Map<String, String?> docs;
  bool listingsPaused;

  Seller({
    required this.id,
    required this.name,
    String? nameMm,
    this.owner = '',
    this.email = '',
    this.password = '',
    this.phone = '',
    this.city = 'Yangon',
    this.status = SellerStatus.draft,
    this.rejectReason,
    this.rating = 0,
    this.reviews = 0,
    this.joined = '',
    this.applied = '',
    this.colour = 0xFF0B5A34,
    this.kpay,
    this.wave,
    this.aya,
    this.cb,
    this.delivery = 2500,
    int? deliveryOther,
    this.deliveryPerItem = 0,
    this.noOtherCities = false,
    this.daysLocal = '1-2',
    this.daysOther = '3-5',
    List<CityRate>? rates,
    List<String>? localCities,
    this.otherAll = true,
    ExtraMode? extraMode,
    this.kgIncluded = 1,
    this.perKg = 0,
    this.freeOver = 0,
    this.freeLocalOnly = false,
    this.gate = false,
    this.gateFee = 0,
    this.gateDays = '1-3',
    this.gateNote = '',
    this.cod = true,
    this.codPercent = false,
    this.codFee = 0,
    this.codPct = 0,
    this.codLocalOnly = false,
    this.pickup = false,
    this.pickupAddress = '',
    this.pickupHours = '',
    this.pickupNote = '',
    this.viber = '',
    this.facebook = '',
    this.showViber = false,
    this.showFacebook = false,
    Map<String, String?>? docs,
    this.listingsPaused = false,
  }) : nameMm = nameMm ?? name,
       deliveryOther = deliveryOther ?? delivery,
       rates = rates ?? [],
       localCities = localCities ?? [],
       extraMode = extraMode ?? (deliveryPerItem > 0 ? ExtraMode.item : ExtraMode.none),
       docs = docs ?? {};

  bool get live => status == SellerStatus.approved;

  /// The shop's own city, or one charged the same.
  bool isLocal(String c) => c == city || localCities.contains(c);

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'nameMm': nameMm,
    'owner': owner,
    'email': email,
    'password': password,
    'phone': phone,
    'city': city,
    'status': status.name,
    'rejectReason': rejectReason,
    'rating': rating,
    'reviews': reviews,
    'joined': joined,
    'applied': applied,
    'colour': colour,
    'kpay': kpay?.toJson(),
    'wave': wave?.toJson(),
    'aya': aya?.toJson(),
    'cb': cb?.toJson(),
    'delivery': delivery,
    'deliveryOther': deliveryOther,
    'deliveryPerItem': deliveryPerItem,
    'noOtherCities': noOtherCities,
    'daysLocal': daysLocal,
    'daysOther': daysOther,
    'rates': rates.map((e) => e.toJson()).toList(),
    'localCities': localCities,
    'otherAll': otherAll,
    'extraMode': extraMode.name,
    'kgIncluded': kgIncluded,
    'perKg': perKg,
    'freeOver': freeOver,
    'freeLocalOnly': freeLocalOnly,
    'gate': gate,
    'gateFee': gateFee,
    'gateDays': gateDays,
    'gateNote': gateNote,
    'cod': cod,
    'codPercent': codPercent,
    'codFee': codFee,
    'codPct': codPct,
    'codLocalOnly': codLocalOnly,
    'pickup': pickup,
    'pickupAddress': pickupAddress,
    'pickupHours': pickupHours,
    'pickupNote': pickupNote,
    'viber': viber,
    'facebook': facebook,
    'showViber': showViber,
    'showFacebook': showFacebook,
    'docs': docs,
    'listingsPaused': listingsPaused,
  };

  factory Seller.fromJson(Map<String, dynamic> j) => Seller(
    id: j['id'],
    name: j['name'],
    nameMm: j['nameMm'],
    owner: j['owner'] ?? '',
    email: j['email'] ?? '',
    password: j['password'] ?? '',
    phone: j['phone'] ?? '',
    city: j['city'] ?? 'Yangon',
    status: SellerStatus.values.byName(j['status'] ?? 'draft'),
    rejectReason: j['rejectReason'],
    rating: (j['rating'] ?? 0).toDouble(),
    reviews: j['reviews'] ?? 0,
    joined: j['joined'] ?? '',
    applied: j['applied'] ?? '',
    colour: j['colour'] ?? 0xFF0B5A34,
    kpay: j['kpay'] == null ? null : Wallet.fromJson(Map<String, dynamic>.from(j['kpay'])),
    wave: j['wave'] == null ? null : Wallet.fromJson(Map<String, dynamic>.from(j['wave'])),
    aya: j['aya'] == null ? null : Wallet.fromJson(Map<String, dynamic>.from(j['aya'])),
    cb: j['cb'] == null ? null : Wallet.fromJson(Map<String, dynamic>.from(j['cb'])),
    delivery: j['delivery'] ?? 0,
    deliveryOther: j['deliveryOther'],
    deliveryPerItem: j['deliveryPerItem'] ?? 0,
    noOtherCities: j['noOtherCities'] ?? false,
    daysLocal: j['daysLocal'] ?? '1-2',
    daysOther: j['daysOther'] ?? '3-5',
    localCities: List<String>.from(j['localCities'] ?? []),
    otherAll: j['otherAll'] ?? true,
    rates: [for (final x in (j['rates'] ?? [])) CityRate.fromJson(Map<String, dynamic>.from(x))],
    extraMode: j['extraMode'] == null ? null : ExtraMode.values.byName(j['extraMode']),
    kgIncluded: (j['kgIncluded'] ?? 1).toDouble(),
    perKg: j['perKg'] ?? 0,
    freeOver: j['freeOver'] ?? 0,
    freeLocalOnly: j['freeLocalOnly'] ?? false,
    gate: j['gate'] ?? false,
    gateFee: j['gateFee'] ?? 0,
    gateDays: j['gateDays'] ?? '1-3',
    gateNote: j['gateNote'] ?? '',
    cod: j['cod'] ?? false,
    codPercent: j['codPercent'] ?? false,
    codFee: j['codFee'] ?? 0,
    codPct: (j['codPct'] ?? 0).toDouble(),
    codLocalOnly: j['codLocalOnly'] ?? false,
    pickup: j['pickup'] ?? false,
    pickupAddress: j['pickupAddress'] ?? '',
    pickupHours: j['pickupHours'] ?? '',
    pickupNote: j['pickupNote'] ?? '',
    viber: j['viber'] ?? '',
    facebook: j['facebook'] ?? '',
    showViber: j['showViber'] ?? false,
    showFacebook: j['showFacebook'] ?? false,
    docs: Map<String, String?>.from(j['docs'] ?? {}),
    listingsPaused: j['listingsPaused'] ?? false,
  );
}

class Product {
  String id;
  String sellerId;
  String nameMm;
  String nameEn;
  int price;
  int stock;
  String category;
  String sub; // sub-category id (catalog.dart departments), '' = none
  String listed; // yyyy-MM-dd
  String description;
  List<String> sizes;
  List<String> colours;
  String brand;
  String material;
  bool used;
  double weight; // kg, for shops that charge by weight
  Map<String, String> specs; // category detail fields (see catalog.dart)
  Map<String, int> optionPrices; // price for some first-option values (e.g. 256GB); others use [price]
  int readyDays; // made to order: ready in this many days; 0 = ready now
  String details;
  List<String> photos; // base64
  bool hidden;
  bool hiddenByAdmin;

  Product({
    required this.id,
    required this.sellerId,
    required this.nameMm,
    required this.nameEn,
    required this.price,
    required this.stock,
    required this.category,
    this.sub = '',
    required this.listed,
    this.description = '',
    List<String>? sizes,
    List<String>? colours,
    this.brand = '',
    this.material = '',
    this.used = false,
    this.weight = 0.5,
    Map<String, String>? specs,
    Map<String, int>? optionPrices,
    this.readyDays = 0,
    this.details = '',
    List<String>? photos,
    this.hidden = false,
    this.hiddenByAdmin = false,
  }) : sizes = sizes ?? [],
       colours = colours ?? [],
       specs = specs ?? {},
       optionPrices = optionPrices ?? {},
       photos = photos ?? [];

  /// Price for a chosen first option (e.g. storage size).
  int priceFor(String opt1) => optionPrices[opt1] ?? price;

  /// Lowest price, for "from ..." on cards.
  int get minPrice => sizes.isEmpty ? price : sizes.map(priceFor).reduce((a, b) => a < b ? a : b);
  bool get priceVaries => sizes.map(priceFor).toSet().length > 1;

  Map<String, dynamic> toJson() => {
    'id': id,
    'sellerId': sellerId,
    'nameMm': nameMm,
    'nameEn': nameEn,
    'price': price,
    'stock': stock,
    'category': category,
    'sub': sub,
    'listed': listed,
    'description': description,
    'sizes': sizes,
    'colours': colours,
    'brand': brand,
    'material': material,
    'used': used,
    'weight': weight,
    'specs': specs,
    'optionPrices': optionPrices,
    'readyDays': readyDays,
    'details': details,
    'photos': photos,
    'hidden': hidden,
    'hiddenByAdmin': hiddenByAdmin,
  };

  factory Product.fromJson(Map<String, dynamic> j) => Product(
    id: j['id'],
    sellerId: j['sellerId'],
    nameMm: j['nameMm'],
    nameEn: j['nameEn'],
    price: j['price'],
    stock: j['stock'],
    category: j['category'],
    sub: j['sub'] ?? '',
    listed: j['listed'],
    description: j['description'] ?? '',
    sizes: List<String>.from(j['sizes'] ?? []),
    colours: List<String>.from(j['colours'] ?? []),
    brand: j['brand'] ?? '',
    material: j['material'] ?? '',
    used: j['used'] ?? false,
    weight: (j['weight'] ?? 0.5).toDouble(),
    specs: Map<String, String>.from(j['specs'] ?? {}),
    optionPrices: Map<String, int>.from(j['optionPrices'] ?? {}),
    readyDays: j['readyDays'] ?? 0,
    details: j['details'] ?? '',
    photos: List<String>.from(j['photos'] ?? []),
    hidden: j['hidden'] ?? false,
    hiddenByAdmin: j['hiddenByAdmin'] ?? false,
  );
}

class CartLine {
  String productId;
  int qty;
  String size;
  String colour;
  CartLine({required this.productId, required this.qty, this.size = '', this.colour = ''});
  String get variant => [size, colour].where((x) => x.isNotEmpty).join(' · ');
  Map<String, dynamic> toJson() => {'productId': productId, 'qty': qty, 'size': size, 'colour': colour};
  factory CartLine.fromJson(Map<String, dynamic> j) => CartLine(productId: j['productId'], qty: j['qty'], size: j['size'] ?? '', colour: j['colour'] ?? '');
}

class OrderItem {
  String productId;
  String nameMm;
  String nameEn;
  int qty;
  int price;
  String size;
  String colour;
  OrderItem({required this.productId, required this.nameMm, required this.nameEn, required this.qty, required this.price, this.size = '', this.colour = ''});
  int get amount => qty * price;
  String get variant => [size, colour].where((x) => x.isNotEmpty).join(' · ');
  Map<String, dynamic> toJson() => {'productId': productId, 'nameMm': nameMm, 'nameEn': nameEn, 'qty': qty, 'price': price, 'size': size, 'colour': colour};
  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(
    productId: j['productId'],
    nameMm: j['nameMm'],
    nameEn: j['nameEn'],
    qty: j['qty'],
    price: j['price'],
    size: j['size'] ?? '',
    colour: j['colour'] ?? '',
  );
}

/// How the buyer pays.
enum PayMethod { kpay, wave, aya, cb, cod, shop }

/// Wallets a seller can take payment with; ids match PayMethod names.
const walletKinds = ['kpay', 'wave', 'aya', 'cb'];
const walletNames = {'kpay': 'KBZPay', 'wave': 'WavePay', 'aya': 'AYA Pay', 'cb': 'CB Pay'};
const walletColours = {'kpay': 0xFF1C4FA0, 'wave': 0xFF0098DA, 'aya': 0xFFC8102E, 'cb': 0xFF00838F};

extension PayMethodWallet on PayMethod {
  bool get isWallet => walletKinds.contains(name);
}

/// Order status, from placing to the end.
enum OrderStatus { checking, notFound, confirmed, shipped, delivered, cancelled }

class LogEntry {
  String date;
  String text;
  LogEntry(this.date, this.text);
  Map<String, dynamic> toJson() => {'date': date, 'text': text};
  factory LogEntry.fromJson(Map<String, dynamic> j) => LogEntry(j['date'], j['text']);
}

class Review {
  int stars;
  String text;
  Review(this.stars, this.text);
  Map<String, dynamic> toJson() => {'stars': stars, 'text': text};
  factory Review.fromJson(Map<String, dynamic> j) => Review(j['stars'], j['text'] ?? '');
}

class Order {
  String id;
  String buyerId;
  String buyerName;
  String buyerPhone;
  String buyerRefund; // text of buyer refund wallets
  String? buyerKpayQr;
  String? buyerWaveQr;
  String sellerId;
  List<OrderItem> items;
  int delivery;
  int codFee;
  int total;
  PayMethod method;
  String? proof; // base64, or 'sample'
  String txn;
  OrderStatus status;
  bool pickup;
  bool gate; // sent by bus / car gate; buyer pays the bus fare there
  String shipNote; // e.g. "2-3 days", "Free delivery"
  String courier; // how the seller sent it: rider | royal | ninja | post | gate | other ('' = not said)
  String tracking; // tracking number or rider phone
  String pickupCode;
  String city;
  String address;
  String created;
  Review? review;
  List<LogEntry> log;

  Order({
    required this.id,
    required this.buyerId,
    required this.buyerName,
    required this.buyerPhone,
    this.buyerRefund = '',
    this.buyerKpayQr,
    this.buyerWaveQr,
    required this.sellerId,
    required this.items,
    required this.delivery,
    this.codFee = 0,
    required this.total,
    required this.method,
    this.proof,
    this.txn = '',
    required this.status,
    this.pickup = false,
    this.gate = false,
    this.shipNote = '',
    this.courier = '',
    this.tracking = '',
    this.pickupCode = '',
    this.city = '',
    required this.address,
    required this.created,
    this.review,
    List<LogEntry>? log,
  }) : log = log ?? [];

  bool get cash => method == PayMethod.cod || method == PayMethod.shop;
  int get goods => items.fold(0, (a, x) => a + x.amount);

  /// Money counts as received: wallet payments once the seller confirms,
  /// cash only after hand-over.
  bool get paid => cash ? status == OrderStatus.delivered : [OrderStatus.confirmed, OrderStatus.shipped, OrderStatus.delivered].contains(status);

  Map<String, dynamic> toJson() => {
    'id': id,
    'buyerId': buyerId,
    'buyerName': buyerName,
    'buyerPhone': buyerPhone,
    'buyerRefund': buyerRefund,
    'buyerKpayQr': buyerKpayQr,
    'buyerWaveQr': buyerWaveQr,
    'sellerId': sellerId,
    'items': items.map((e) => e.toJson()).toList(),
    'delivery': delivery,
    'codFee': codFee,
    'total': total,
    'method': method.name,
    'proof': proof,
    'txn': txn,
    'status': status.name,
    'pickup': pickup,
    'gate': gate,
    'shipNote': shipNote,
    'courier': courier,
    'tracking': tracking,
    'pickupCode': pickupCode,
    'city': city,
    'address': address,
    'created': created,
    'review': review?.toJson(),
    'log': log.map((e) => e.toJson()).toList(),
  };

  factory Order.fromJson(Map<String, dynamic> j) => Order(
    id: j['id'],
    buyerId: j['buyerId'] ?? '',
    buyerName: j['buyerName'],
    buyerPhone: j['buyerPhone'] ?? '',
    buyerRefund: j['buyerRefund'] ?? '',
    buyerKpayQr: j['buyerKpayQr'],
    buyerWaveQr: j['buyerWaveQr'],
    sellerId: j['sellerId'],
    items: (j['items'] as List).map((e) => OrderItem.fromJson(Map<String, dynamic>.from(e))).toList(),
    delivery: j['delivery'] ?? 0,
    codFee: j['codFee'] ?? 0,
    total: j['total'],
    method: PayMethod.values.byName(j['method']),
    proof: j['proof'],
    txn: j['txn'] ?? '',
    status: OrderStatus.values.byName(j['status']),
    pickup: j['pickup'] ?? false,
    gate: j['gate'] ?? false,
    shipNote: j['shipNote'] ?? '',
    courier: j['courier'] ?? '',
    tracking: j['tracking'] ?? '',
    pickupCode: j['pickupCode'] ?? '',
    city: j['city'] ?? '',
    address: j['address'] ?? '',
    created: j['created'],
    review: j['review'] == null ? null : Review.fromJson(Map<String, dynamic>.from(j['review'])),
    log: ((j['log'] ?? []) as List).map((e) => LogEntry.fromJson(Map<String, dynamic>.from(e))).toList(),
  );
}

class Buyer {
  String id;
  String name;
  String phone;
  String email;
  String password;
  String city;
  String address;
  String refundKpay;
  String refundWave;
  String? refundKpayQr;
  String? refundWaveQr;
  String contactPhone; // last phone given at checkout (for email accounts)

  Buyer({
    required this.id,
    required this.name,
    this.phone = '',
    this.email = '',
    this.password = '',
    this.city = 'Yangon',
    this.address = '',
    this.refundKpay = '',
    this.refundWave = '',
    this.refundKpayQr,
    this.refundWaveQr,
    this.contactPhone = '',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'email': email,
    'password': password,
    'city': city,
    'address': address,
    'refundKpay': refundKpay,
    'refundWave': refundWave,
    'refundKpayQr': refundKpayQr,
    'refundWaveQr': refundWaveQr,
    'contactPhone': contactPhone,
  };
  factory Buyer.fromJson(Map<String, dynamic> j) => Buyer(
    id: j['id'],
    name: j['name'],
    phone: j['phone'] ?? '',
    email: j['email'] ?? '',
    password: j['password'] ?? '',
    city: j['city'] ?? 'Yangon',
    address: j['address'] ?? '',
    refundKpay: j['refundKpay'] ?? '',
    refundWave: j['refundWave'] ?? '',
    refundKpayQr: j['refundKpayQr'],
    refundWaveQr: j['refundWaveQr'],
    contactPhone: j['contactPhone'] ?? '',
  );
}

class Report {
  String id;
  bool aboutProduct; // else about a seller
  String target;
  String reason;
  String note;
  String by;
  String date;
  String status; // open, product hidden, seller suspended, dismissed
  Report({
    required this.id,
    required this.aboutProduct,
    required this.target,
    required this.reason,
    required this.note,
    required this.by,
    required this.date,
    this.status = 'open',
  });
  Map<String, dynamic> toJson() => {
    'id': id,
    'aboutProduct': aboutProduct,
    'target': target,
    'reason': reason,
    'note': note,
    'by': by,
    'date': date,
    'status': status,
  };
  factory Report.fromJson(Map<String, dynamic> j) => Report(
    id: j['id'],
    aboutProduct: j['aboutProduct'],
    target: j['target'],
    reason: j['reason'],
    note: j['note'],
    by: j['by'],
    date: j['date'],
    status: j['status'],
  );
}

class Invoice {
  String sellerId;
  String month; // yyyy-MM
  int count;
  bool paid;
  String paidOn;
  Invoice({required this.sellerId, required this.month, required this.count, this.paid = false, this.paidOn = ''});
  int get amount => count * 100;
  Map<String, dynamic> toJson() => {'sellerId': sellerId, 'month': month, 'count': count, 'paid': paid, 'paidOn': paidOn};
  factory Invoice.fromJson(Map<String, dynamic> j) =>
      Invoice(sellerId: j['sellerId'], month: j['month'], count: j['count'], paid: j['paid'] ?? false, paidOn: j['paidOn'] ?? '');
}
