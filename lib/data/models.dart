// Data models for ShweZay. All money is in MMK (whole kyat).

class Wallet {
  String name;
  String phone;
  String? qr; // base64 image the seller uploaded
  bool sample; // demo only: show a sample QR

  Wallet({required this.name, required this.phone, this.qr, this.sample = false});

  Map<String, dynamic> toJson() => {'name': name, 'phone': phone, 'qr': qr, 'sample': sample};
  factory Wallet.fromJson(Map<String, dynamic> j) =>
      Wallet(name: j['name'] ?? '', phone: j['phone'] ?? '', qr: j['qr'], sample: j['sample'] ?? false);
}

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
  // delivery
  int delivery; // same city
  int deliveryOther; // other cities
  int deliveryPerItem;
  bool noOtherCities;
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
    this.delivery = 2500,
    int? deliveryOther,
    this.deliveryPerItem = 0,
    this.noOtherCities = false,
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
  })  : nameMm = nameMm ?? name,
        deliveryOther = deliveryOther ?? delivery,
        docs = docs ?? {};

  bool get live => status == SellerStatus.approved;

  Map<String, dynamic> toJson() => {
        'id': id, 'name': name, 'nameMm': nameMm, 'owner': owner, 'email': email, 'password': password,
        'phone': phone, 'city': city, 'status': status.name, 'rejectReason': rejectReason, 'rating': rating,
        'reviews': reviews, 'joined': joined, 'applied': applied, 'colour': colour,
        'kpay': kpay?.toJson(), 'wave': wave?.toJson(),
        'delivery': delivery, 'deliveryOther': deliveryOther, 'deliveryPerItem': deliveryPerItem,
        'noOtherCities': noOtherCities, 'cod': cod, 'codPercent': codPercent, 'codFee': codFee, 'codPct': codPct,
        'codLocalOnly': codLocalOnly, 'pickup': pickup, 'pickupAddress': pickupAddress,
        'pickupHours': pickupHours, 'pickupNote': pickupNote, 'viber': viber, 'facebook': facebook,
        'showViber': showViber, 'showFacebook': showFacebook, 'docs': docs, 'listingsPaused': listingsPaused,
      };

  factory Seller.fromJson(Map<String, dynamic> j) => Seller(
        id: j['id'], name: j['name'], nameMm: j['nameMm'], owner: j['owner'] ?? '', email: j['email'] ?? '',
        password: j['password'] ?? '', phone: j['phone'] ?? '', city: j['city'] ?? 'Yangon',
        status: SellerStatus.values.byName(j['status'] ?? 'draft'), rejectReason: j['rejectReason'],
        rating: (j['rating'] ?? 0).toDouble(), reviews: j['reviews'] ?? 0, joined: j['joined'] ?? '',
        applied: j['applied'] ?? '', colour: j['colour'] ?? 0xFF0B5A34,
        kpay: j['kpay'] == null ? null : Wallet.fromJson(Map<String, dynamic>.from(j['kpay'])),
        wave: j['wave'] == null ? null : Wallet.fromJson(Map<String, dynamic>.from(j['wave'])),
        delivery: j['delivery'] ?? 0, deliveryOther: j['deliveryOther'], deliveryPerItem: j['deliveryPerItem'] ?? 0,
        noOtherCities: j['noOtherCities'] ?? false, cod: j['cod'] ?? false, codPercent: j['codPercent'] ?? false,
        codFee: j['codFee'] ?? 0, codPct: (j['codPct'] ?? 0).toDouble(), codLocalOnly: j['codLocalOnly'] ?? false,
        pickup: j['pickup'] ?? false, pickupAddress: j['pickupAddress'] ?? '', pickupHours: j['pickupHours'] ?? '',
        pickupNote: j['pickupNote'] ?? '', viber: j['viber'] ?? '', facebook: j['facebook'] ?? '',
        showViber: j['showViber'] ?? false, showFacebook: j['showFacebook'] ?? false,
        docs: Map<String, String?>.from(j['docs'] ?? {}), listingsPaused: j['listingsPaused'] ?? false,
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
  String listed; // yyyy-MM-dd
  String description;
  List<String> sizes;
  List<String> colours;
  String brand;
  String material;
  bool used;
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
    required this.listed,
    this.description = '',
    List<String>? sizes,
    List<String>? colours,
    this.brand = '',
    this.material = '',
    this.used = false,
    this.details = '',
    List<String>? photos,
    this.hidden = false,
    this.hiddenByAdmin = false,
  })  : sizes = sizes ?? [],
        colours = colours ?? [],
        photos = photos ?? [];

  Map<String, dynamic> toJson() => {
        'id': id, 'sellerId': sellerId, 'nameMm': nameMm, 'nameEn': nameEn, 'price': price, 'stock': stock,
        'category': category, 'listed': listed, 'description': description, 'sizes': sizes, 'colours': colours,
        'brand': brand, 'material': material, 'used': used, 'details': details, 'photos': photos,
        'hidden': hidden, 'hiddenByAdmin': hiddenByAdmin,
      };

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: j['id'], sellerId: j['sellerId'], nameMm: j['nameMm'], nameEn: j['nameEn'], price: j['price'],
        stock: j['stock'], category: j['category'], listed: j['listed'], description: j['description'] ?? '',
        sizes: List<String>.from(j['sizes'] ?? []), colours: List<String>.from(j['colours'] ?? []),
        brand: j['brand'] ?? '', material: j['material'] ?? '', used: j['used'] ?? false, details: j['details'] ?? '',
        photos: List<String>.from(j['photos'] ?? []), hidden: j['hidden'] ?? false,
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
  factory CartLine.fromJson(Map<String, dynamic> j) =>
      CartLine(productId: j['productId'], qty: j['qty'], size: j['size'] ?? '', colour: j['colour'] ?? '');
}

class OrderItem {
  String productId;
  String nameMm;
  String nameEn;
  int qty;
  int price;
  String size;
  String colour;
  OrderItem({required this.productId, required this.nameMm, required this.nameEn, required this.qty,
      required this.price, this.size = '', this.colour = ''});
  int get amount => qty * price;
  String get variant => [size, colour].where((x) => x.isNotEmpty).join(' · ');
  Map<String, dynamic> toJson() => {'productId': productId, 'nameMm': nameMm, 'nameEn': nameEn, 'qty': qty,
        'price': price, 'size': size, 'colour': colour};
  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(productId: j['productId'], nameMm: j['nameMm'],
      nameEn: j['nameEn'], qty: j['qty'], price: j['price'], size: j['size'] ?? '', colour: j['colour'] ?? '');
}

/// How the buyer pays.
enum PayMethod { kpay, wave, cod, shop }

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
  bool get paid => cash
      ? status == OrderStatus.delivered
      : [OrderStatus.confirmed, OrderStatus.shipped, OrderStatus.delivered].contains(status);

  Map<String, dynamic> toJson() => {
        'id': id, 'buyerId': buyerId, 'buyerName': buyerName, 'buyerPhone': buyerPhone, 'buyerRefund': buyerRefund,
        'buyerKpayQr': buyerKpayQr, 'buyerWaveQr': buyerWaveQr, 'sellerId': sellerId,
        'items': items.map((e) => e.toJson()).toList(), 'delivery': delivery, 'codFee': codFee, 'total': total,
        'method': method.name, 'proof': proof, 'txn': txn, 'status': status.name, 'pickup': pickup,
        'pickupCode': pickupCode, 'city': city, 'address': address, 'created': created,
        'review': review?.toJson(), 'log': log.map((e) => e.toJson()).toList(),
      };

  factory Order.fromJson(Map<String, dynamic> j) => Order(
        id: j['id'], buyerId: j['buyerId'] ?? '', buyerName: j['buyerName'], buyerPhone: j['buyerPhone'] ?? '',
        buyerRefund: j['buyerRefund'] ?? '', buyerKpayQr: j['buyerKpayQr'], buyerWaveQr: j['buyerWaveQr'],
        sellerId: j['sellerId'],
        items: (j['items'] as List).map((e) => OrderItem.fromJson(Map<String, dynamic>.from(e))).toList(),
        delivery: j['delivery'] ?? 0, codFee: j['codFee'] ?? 0, total: j['total'],
        method: PayMethod.values.byName(j['method']), proof: j['proof'], txn: j['txn'] ?? '',
        status: OrderStatus.values.byName(j['status']), pickup: j['pickup'] ?? false,
        pickupCode: j['pickupCode'] ?? '', city: j['city'] ?? '', address: j['address'] ?? '', created: j['created'],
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

  Buyer({required this.id, required this.name, this.phone = '', this.email = '', this.password = '',
      this.city = 'Yangon', this.address = '', this.refundKpay = '', this.refundWave = '', this.refundKpayQr,
      this.refundWaveQr});

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'phone': phone, 'email': email, 'password': password,
        'city': city, 'address': address, 'refundKpay': refundKpay, 'refundWave': refundWave,
        'refundKpayQr': refundKpayQr, 'refundWaveQr': refundWaveQr};
  factory Buyer.fromJson(Map<String, dynamic> j) => Buyer(id: j['id'], name: j['name'], phone: j['phone'] ?? '',
      email: j['email'] ?? '', password: j['password'] ?? '', city: j['city'] ?? 'Yangon', address: j['address'] ?? '',
      refundKpay: j['refundKpay'] ?? '', refundWave: j['refundWave'] ?? '', refundKpayQr: j['refundKpayQr'],
      refundWaveQr: j['refundWaveQr']);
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
  Report({required this.id, required this.aboutProduct, required this.target, required this.reason,
      required this.note, required this.by, required this.date, this.status = 'open'});
  Map<String, dynamic> toJson() => {'id': id, 'aboutProduct': aboutProduct, 'target': target, 'reason': reason,
        'note': note, 'by': by, 'date': date, 'status': status};
  factory Report.fromJson(Map<String, dynamic> j) => Report(id: j['id'], aboutProduct: j['aboutProduct'],
      target: j['target'], reason: j['reason'], note: j['note'], by: j['by'], date: j['date'], status: j['status']);
}

class Invoice {
  String sellerId;
  String month; // yyyy-MM
  int count;
  bool paid;
  String paidOn;
  Invoice({required this.sellerId, required this.month, required this.count, this.paid = false, this.paidOn = ''});
  int get amount => count * 100;
  Map<String, dynamic> toJson() =>
      {'sellerId': sellerId, 'month': month, 'count': count, 'paid': paid, 'paidOn': paidOn};
  factory Invoice.fromJson(Map<String, dynamic> j) => Invoice(sellerId: j['sellerId'], month: j['month'],
      count: j['count'], paid: j['paid'] ?? false, paidOn: j['paidOn'] ?? '');
}
