import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/catalog.dart';
import 'data/cloud.dart';
import 'data/models.dart';
import 'data/seed.dart';
import 'l10n.dart';

/// A message in both languages (returned by actions that can fail).
class Msg {
  final String mm, en;
  const Msg(this.mm, this.en);
}

enum Role { buyer, seller, admin }

class Quote {
  final bool local;
  final int base, extra, cod;
  final String days;
  final bool free; // free-delivery rule applied
  final bool gate;
  const Quote({required this.local, required this.base, required this.extra, required this.cod, this.days = '', this.free = false, this.gate = false});
  int get ship => base + extra;
  int get total => base + extra + cod;
  static const free0 = Quote(local: true, base: 0, extra: 0, cod: 0);
}

/// The demo OTP / email code. Real SMS comes with the backend.
const demoCode = '123456';

class AppState extends ChangeNotifier {
  static const _key = 'shwezay-state-v1';
  static const version = 7;

  String lang = 'mm';
  bool langChosen = false;
  Role? role;
  String? buyerId;
  String? sellerId;
  bool adminIn = false;
  final Set<String> guideSeen = {};

  /// Terms version each account accepted, keyed `buyer:id` / `seller:id`.
  final Map<String, int> termsOk = {};

  /// Bump when the terms change: everyone is asked to accept again.
  static const termsVersion = 2;
  static const termsUpdated = '2026-12-20';

  List<Buyer> buyers = [];
  List<Seller> sellers = [];
  List<Product> products = [];
  List<Order> orders = [];
  List<CartLine> cart = [];
  List<Report> reports = [];
  List<Invoice> invoices = [];
  String supportPhone = ''; // Zaeelink help phone/Viber, set by admin
  bool feesOn = false; // listing fee; off = selling is free (admin turns it on later)
  List<String> closedMonths = [];
  List<String> extraCities = []; // cities sellers typed that are not in the built-in list

  /// Built-in cities plus any a seller added.
  List<String> get allCities => [...cities, ...extraCities];

  /// Adds a typed city name so buyers can choose it too. Returns the name as stored.
  String addCity(String name) {
    final n = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    final n2 = n.split(' ').map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1)).join(' ');
    final known = allCities.where((c) => c.toLowerCase() == n.toLowerCase() || cityMm[c] == n).firstOrNull;
    if (known != null) return known;
    extraCities.add(n2);
    changed();
    return n2;
  }

  Map<String, int> deletedThisMonth = {};
  Map<String, Map<String, bool>> adminChecks = {};

  DateTime get now => DateTime.now();
  String get today => ymd(now);
  String get month => ym(now);
  String get prevMonth => ym(DateTime(now.year, now.month - 1, 1));

  // ---------- lookups ----------
  Buyer? get me => buyers.where((b) => b.id == buyerId).firstOrNull;
  Seller? get myShop => sellers.where((s) => s.id == sellerId).firstOrNull;

  /// True after an admin password reset, until the user chooses their own password (real app only).
  bool mustChangePw = false;
  Seller? seller(String id) => sellers.where((s) => s.id == id).firstOrNull;
  Product? product(String id) => products.where((p) => p.id == id).firstOrNull;
  Order? order(String id) => orders.where((o) => o.id == id).firstOrNull;

  bool visible(Product? p) => p != null && !p.hidden && (seller(p.sellerId)?.live ?? false);

  // ---------- buyer browsing (Home filters; not saved) ----------
  String homeDept = 'all'; // 'all' or a department id
  String homeSub = ''; // sub-category id
  String homeQuick = ''; // new | free | order | used | best

  void browse({String dept = 'all', String sub = '', String quick = ''}) {
    homeDept = sub.isNotEmpty ? deptOfSub(sub).id : dept;
    homeSub = sub;
    homeQuick = quick;
    notifyListeners();
  }

  bool inDept(Product p, Dept d) => p.sub.isNotEmpty ? d.subs.any((x) => x.id == p.sub) : d.fallback.contains(p.category);

  /// Units sold (paid orders) per product, for "Best sellers".
  int soldQty(String productId) =>
      orders.where((o) => o.paid).fold(0, (a, o) => a + o.items.where((x) => x.productId == productId).fold(0, (b, x) => b + x.qty));

  /// Products for the current Home filters and search text.
  List<Product> browseList(String query) {
    final q = query.trim().toLowerCase();
    var list = products.where((p) {
      if (!visible(p)) return false;
      if (homeSub.isNotEmpty && p.sub != homeSub) return false;
      if (homeSub.isEmpty && homeDept != 'all' && !inDept(p, deptOf(homeDept))) return false;
      switch (homeQuick) {
        case 'free':
          if ((seller(p.sellerId)?.freeOver ?? 0) <= 0) return false;
        case 'order':
          if (p.readyDays <= 0) return false;
        case 'used':
          if (!p.used) return false;
        case 'best':
          if (soldQty(p.id) <= 0) return false;
      }
      if (q.isEmpty) return true;
      final sel = seller(p.sellerId)!;
      final sub = subOf(p.sub);
      return '${p.nameMm} ${p.nameEn} ${p.brand} ${sel.name} ${sel.nameMm} ${sub?.en ?? ''} ${sub?.mm ?? ''}'.toLowerCase().contains(q);
    }).toList();
    if (homeQuick == 'new') list.sort((a, b) => b.listed.compareTo(a.listed));
    if (homeQuick == 'best') list.sort((a, b) => soldQty(b.id).compareTo(soldQty(a.id)));
    return list;
  }

  int get cartCount => cart.where((c) => visible(product(c.productId))).fold(0, (a, c) => a + c.qty);

  List<Order> get myOrders => orders.where((o) => o.buyerId == buyerId).toList();
  List<Order> shopOrders(String sid) => orders.where((o) => o.sellerId == sid).toList();

  int listedIn(String sid, String m) => products.where((p) => p.sellerId == sid && p.listed.startsWith(m)).length + (deletedThisMonth['$sid$m'] ?? 0);

  // ---------- persistence ----------
  static Future<AppState> load() async {
    final s = AppState();
    if (Cloud.enabled) {
      await s._loadLive();
      return s;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw != null) {
        s._fromJson(jsonDecode(raw));
        return s;
      }
    } catch (_) {
      // corrupt or old data: start fresh
    }
    s._seed();
    return s;
  }

  void _seed() {
    final d = Seed(now);
    buyers = d.buyers();
    sellers = d.sellers();
    products = d.products();
    orders = d.orders();
    reports = d.reports();
    invoices = d.invoices();
    cart = d.cart();
    closedMonths = [];
    extraCities = [];
    deletedThisMonth = {};
    adminChecks = {};
  }

  Timer? _saveTimer;
  void changed() {
    notifyListeners();
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 300), _save);
    if (live) _push();
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(live ? _liveKey : _key, jsonEncode(live ? _localJson() : _toJson()));
    } catch (_) {
      // storage full (large photos): keep working in memory
    }
  }

  Map<String, dynamic> _toJson() => {
    'v': version,
    'lang': lang,
    'langChosen': langChosen,
    'role': role?.name,
    'buyerId': buyerId,
    'sellerId': sellerId,
    'adminIn': adminIn,
    'guideSeen': guideSeen.toList(),
    'termsOk': termsOk,
    'buyers': buyers.map((e) => e.toJson()).toList(),
    'sellers': sellers.map((e) => e.toJson()).toList(),
    'products': products.map((e) => e.toJson()).toList(),
    'orders': orders.map((e) => e.toJson()).toList(),
    'cart': cart.map((e) => e.toJson()).toList(),
    'reports': reports.map((e) => e.toJson()).toList(),
    'invoices': invoices.map((e) => e.toJson()).toList(),
    'feesOn': feesOn,
    'supportPhone': supportPhone,
    'closedMonths': closedMonths,
    'extraCities': extraCities,
    'deletedThisMonth': deletedThisMonth,
    'adminChecks': adminChecks,
  };

  void _fromJson(Map<String, dynamic> j) {
    if (j['v'] != version) throw const FormatException('old data');
    List<T> list<T>(String k, T Function(Map<String, dynamic>) f) => (j[k] as List).map((e) => f(Map<String, dynamic>.from(e))).toList();
    lang = j['lang'] ?? 'mm';
    langChosen = j['langChosen'] ?? false;
    role = j['role'] == null ? null : Role.values.byName(j['role']);
    buyerId = j['buyerId'];
    sellerId = j['sellerId'];
    adminIn = j['adminIn'] ?? false;
    guideSeen.addAll(List<String>.from(j['guideSeen'] ?? []));
    termsOk.addAll(Map<String, int>.from(j['termsOk'] ?? {}));
    buyers = list('buyers', Buyer.fromJson);
    sellers = list('sellers', Seller.fromJson);
    products = list('products', Product.fromJson);
    orders = list('orders', Order.fromJson);
    cart = list('cart', CartLine.fromJson);
    reports = list('reports', Report.fromJson);
    invoices = list('invoices', Invoice.fromJson);
    feesOn = j['feesOn'] ?? false;
    supportPhone = j['supportPhone'] ?? '';
    closedMonths = List<String>.from(j['closedMonths'] ?? []);
    extraCities = List<String>.from(j['extraCities'] ?? []);
    deletedThisMonth = Map<String, int>.from(j['deletedThisMonth'] ?? {});
    adminChecks = (j['adminChecks'] as Map? ?? {}).map((k, v) => MapEntry(k as String, Map<String, bool>.from(v as Map)));
  }

  void resetDemo() {
    final l = lang;
    _seed();
    lang = l;
    role = null;
    buyerId = null;
    sellerId = null;
    adminIn = false;
    guideSeen.clear();
    changed();
  }

  // ---------- settings ----------
  void setLang(String l) {
    lang = l;
    langChosen = true;
    changed();
  }

  void chooseRole(Role? r) {
    role = r;
    changed();
  }

  String? get _termsKey => switch (role) {
    Role.buyer when buyerId != null => 'buyer:$buyerId',
    Role.seller when sellerId != null => 'seller:$sellerId',
    _ => null,
  };

  /// True when the signed-in buyer/seller has not accepted the current terms.
  bool get needsTerms {
    final k = _termsKey;
    return k != null && (termsOk[k] ?? 0) < termsVersion;
  }

  void acceptTerms() {
    final k = _termsKey;
    if (k == null) return;
    termsOk[k] = termsVersion;
    changed();
  }

  bool takeGuide(String key) {
    if (guideSeen.contains(key)) return false;
    guideSeen.add(key);
    changed();
    return true;
  }

  // ---------- accounts ----------
  static const _noAccount = Msg('အကောင့်မရှိပါ။ "အကောင့်သစ်ဖွင့်ရန်" ကို နှိပ်ပါ။', 'No account found. Tap "Sign up".');
  static const _badPw = Msg('စကားဝှက် မှားနေသည်', 'Wrong password');
  static const _badCode = Msg('ကုဒ် မှားနေသည်', 'Wrong code');

  bool _matches(String phone, String email, {required bool byPhone, required String value}) =>
      byPhone ? phone.isNotEmpty && normPhone(phone) == normPhone(value) : email.isNotEmpty && email.toLowerCase() == value.trim().toLowerCase();

  /// Log in with phone + SMS code, or email + password.
  Msg? logIn({required bool asSeller, required bool byPhone, required String id, String password = '', String code = ''}) {
    if (asSeller) {
      final s = sellers.where((x) => x.status != SellerStatus.deleted && _matches(x.phone, x.email, byPhone: byPhone, value: id)).firstOrNull;
      if (s == null) return _noAccount;
      if (s.password != password) return _badPw;
      sellerId = s.id;
    } else {
      final b = buyers.where((x) => _matches(x.phone, x.email, byPhone: byPhone, value: id)).firstOrNull;
      if (b == null) return _noAccount;
      if (b.password != password) return _badPw;
      buyerId = b.id;
    }
    changed();
    return null;
  }

  Msg? signUp({
    required bool asSeller,
    required bool byPhone,
    required String id,
    required String name,
    String owner = '',
    String password = '',
    String code = '',
  }) {
    if (!byPhone && asciiDigits(code.trim()) != demoCode) return _badCode;
    final dup = Msg(
      'ဤ${byPhone ? 'ဖုန်း' : ' email '}ဖြင့် အကောင့်ရှိပြီး။ "ဝင်ရန်" ကို နှိပ်ပါ။',
      'This ${byPhone ? 'phone' : 'email'} already has an account. Tap "Log in".',
    );
    final phone = byPhone ? prettyPhone(id) : '';
    final email = byPhone ? '' : id.trim().toLowerCase();
    if (asSeller) {
      if (sellers.any((x) => x.status != SellerStatus.deleted && _matches(x.phone, x.email, byPhone: byPhone, value: id))) {
        return dup;
      }
      final s = Seller(
        id: 's${DateTime.now().microsecondsSinceEpoch}',
        name: name.trim(),
        owner: owner.trim().isEmpty ? name.trim() : owner.trim(),
        phone: phone,
        email: email,
        password: password,
        joined: month,
        applied: today,
        colour: 0xFF0E7A43,
      );
      sellers.add(s);
      sellerId = s.id;
      termsOk['seller:${s.id}'] = termsVersion;
    } else {
      if (buyers.any((x) => _matches(x.phone, x.email, byPhone: byPhone, value: id))) return dup;
      final b = Buyer(id: 'b${DateTime.now().microsecondsSinceEpoch}', name: name.trim(), phone: phone, email: email, password: password);
      buyers.add(b);
      buyerId = b.id;
      termsOk['buyer:${b.id}'] = termsVersion;
    }
    changed();
    return null;
  }

  void logOut() {
    if (live) {
      _liveLeave();
      return;
    }
    if (role == Role.seller) {
      sellerId = null;
    } else if (role == Role.admin) {
      adminIn = false;
    } else {
      buyerId = null;
    }
    changed();
  }

  void adminLogIn() {
    if (live) return; // real admin signs in with adminSignIn()
    adminIn = true;
    changed();
  }

  void deleteBuyerAccount() {
    final b = me;
    if (b == null) return;
    for (final o in orders.where((o) => o.buyerId == b.id)) {
      if ([OrderStatus.checking, OrderStatus.notFound, OrderStatus.confirmed].contains(o.status)) {
        o.status = OrderStatus.cancelled;
        o.log.add(LogEntry(today, 'Cancelled: buyer deleted account'));
        _restock(o);
      }
      o.buyerName = 'Deleted user';
      o.buyerPhone = '—';
      o.address = '—';
      o.buyerRefund = '';
      o.buyerKpayQr = null;
      o.buyerWaveQr = null;
    }
    buyers.remove(b);
    cart.clear();
    if (live) {
      changed();
      _liveLeave(deleteUser: true);
      return;
    }
    buyerId = null;
    changed();
  }

  void deleteSellerAccount() {
    final s = myShop;
    if (s == null) return;
    s.status = SellerStatus.deleted;
    for (final p in products.where((p) => p.sellerId == s.id)) {
      p.hidden = true;
    }
    if (live) {
      changed();
      _liveLeave();
      return;
    }
    sellerId = null;
    changed();
  }

  void saveBuyerProfile({required String name, required String address, required String city}) {
    final b = me!;
    b.name = name;
    b.address = address;
    b.city = city;
    changed();
  }

  Msg? saveRefundWallets(String kpay, String wave) {
    if ((kpay.isNotEmpty && !validPhone(kpay)) || (wave.isNotEmpty && !validPhone(wave))) {
      return const Msg('ဖုန်းနံပါတ်ကို 09 ဖြင့် စပါ', 'Numbers must start with 09');
    }
    me!
      ..refundKpay = kpay.isEmpty ? '' : prettyPhone(kpay)
      ..refundWave = wave.isEmpty ? '' : prettyPhone(wave);
    changed();
    return null;
  }

  void setRefundQr(bool kpay, String? img) {
    if (kpay) {
      me!.refundKpayQr = img;
    } else {
      me!.refundWaveQr = img;
    }
    changed();
  }

  // ---------- cart and checkout ----------
  Msg? addToCart(Product p, int qty, String size, String colour) {
    final cat = categoryOf(p.category);
    if (p.sizes.isNotEmpty && size.isEmpty) return Msg('${cat.opt1Mm} ရွေးပါ', 'Please choose ${cat.opt1En.toLowerCase()}');
    if (p.colours.isNotEmpty && colour.isEmpty) {
      return Msg('${cat.hasOpt2 ? cat.opt2Mm : 'အရောင်'} ရွေးပါ', 'Please choose ${(cat.hasOpt2 ? cat.opt2En : 'colour').toLowerCase()}');
    }
    final c = cart.where((x) => x.productId == p.id && x.size == size && x.colour == colour).firstOrNull;
    if (c != null) {
      c.qty = min(p.stock, c.qty + qty);
    } else {
      cart.add(CartLine(productId: p.id, qty: qty, size: size, colour: colour));
    }
    changed();
    return null;
  }

  void changeCartQty(CartLine c, int d) {
    c.qty += d;
    final p = product(c.productId);
    if (c.qty < 1 || p == null) {
      cart.remove(c);
    } else {
      c.qty = min(c.qty, p.stock);
    }
    changed();
  }

  /// Price of one unit in a cart line (depends on the chosen option).
  int unitPrice(CartLine c) => product(c.productId)!.priceFor(c.size);

  List<CartLine> cartFor(String sid) => cart.where((c) => visible(product(c.productId)) && product(c.productId)!.sellerId == sid).toList();

  /// Delivery and COD charges. Null when the seller does not deliver there that way.
  /// [kg] is the total weight; [gate] means send by bus / car gate.
  Quote? quote(Seller s, String city, {required int qty, double kg = 0, required PayMethod m, required int goods, bool gate = false}) {
    final local = s.isLocal(city);
    int base, extra = 0;
    String days;
    if (gate) {
      if (!s.gate || local) return null;
      base = s.gateFee;
      days = s.gateDays;
    } else {
      if (local) {
        base = s.delivery;
        days = s.daysLocal;
      } else if (s.noOtherCities) {
        return null;
      } else if (s.rates.any((r) => r.city == city)) {
        final r = s.rates.firstWhere((r) => r.city == city);
        base = r.fee;
        days = r.days;
      } else if (!s.otherAll) {
        return null;
      } else {
        base = s.deliveryOther;
        days = s.daysOther;
      }
      extra = switch (s.extraMode) {
        ExtraMode.none => 0,
        ExtraMode.item => max(0, qty - 1) * s.deliveryPerItem,
        ExtraMode.weight => (kg - s.kgIncluded - 1e-9).ceil().clamp(0, 1000) * s.perKg,
      };
    }
    final free = !gate && s.freeOver > 0 && goods >= s.freeOver && (!s.freeLocalOnly || local);
    if (free) {
      base = 0;
      extra = 0;
    }
    final cod = m == PayMethod.cod ? s.codFee : 0;
    return Quote(local: local, base: base, extra: extra, cod: cod, days: days, free: free, gate: gate);
  }

  /// Cities a seller delivers to, for the buyer's dropdown hint.
  bool delivers(Seller s, String city) => s.isLocal(city) || (!s.noOtherCities && (s.otherAll || s.rates.any((r) => r.city == city)));

  /// What a buyer still needs to add for free delivery, or null.
  int? freeGap(Seller s, String city, int goods) {
    if (s.freeOver <= 0 || goods >= s.freeOver || (s.freeLocalOnly && !s.isLocal(city))) return null;
    return s.freeOver - goods;
  }

  List<PayMethod> payMethods(Seller s, String city, {required bool pickup, bool gate = false}) {
    final w = [for (final k in s.walletsOn) PayMethod.values.byName(k)];
    if (pickup) return [...w, PayMethod.shop];
    if (gate) return w;
    return [...w, if (s.cod && (!s.codLocalOnly || s.isLocal(city))) PayMethod.cod];
  }

  String _nextOrderId() {
    if (live) return 'ZL-${DateTime.now().millisecondsSinceEpoch.toRadixString(36).toUpperCase()}';
    final n = orders.map((o) => int.tryParse(o.id.substring(3)) ?? 0).fold(1041, max) + 1;
    return 'SZ-$n';
  }

  /// Places one order with one seller. Returns the order, or a message.
  (Order?, Msg?) placeOrder({
    required Seller s,
    required bool pickup,
    required String city,
    required String address,
    required PayMethod method,
    String phone = '',
    String? proof,
    String txn = '',
    bool gate = false,
  }) {
    final lines = cartFor(s.id);
    if (lines.isEmpty) return (null, const Msg('ပစ္စည်းမရှိပါ', 'Nothing to pay for'));
    if (!validPhone(phone)) return (null, const Msg('ဆက်သွယ်ရန် ဖုန်းနံပါတ် မှန်ကန်စွာ ထည့်ပါ', 'Please enter a valid contact phone number'));
    if (!pickup && address.trim().isEmpty) return (null, const Msg('လိပ်စာ ထည့်ပါ', 'Please enter your address'));
    final cash = method == PayMethod.cod || method == PayMethod.shop;
    if (!cash && proof == null) {
      return (null, const Msg('ငွေလွှဲ screenshot တင်ပါ', 'Please upload the payment screenshot'));
    }
    if (!cash && !RegExp(r'^\d{4,6}$').hasMatch(asciiDigits(txn.trim()))) {
      return (null, const Msg('ငွေလွှဲ အမှတ် ၄–၆ လုံး ထည့်ပါ', 'Enter 4 to 6 digits of the transaction number'));
    }
    for (final c in lines) {
      if (product(c.productId)!.stock < c.qty) {
        return (null, const Msg('လက်ကျန် မလုံလောက်ပါ', 'Not enough stock for an item in your cart'));
      }
    }
    final items = lines.map((c) {
      final p = product(c.productId)!;
      p.stock -= c.qty;
      return OrderItem(productId: p.id, nameMm: p.nameMm, nameEn: p.nameEn, qty: c.qty, price: p.priceFor(c.size), size: c.size, colour: c.colour);
    }).toList();
    final goods = items.fold(0, (a, x) => a + x.amount);
    final kg = lines.fold(0.0, (a, c) => a + product(c.productId)!.weight * c.qty);
    final q = pickup ? Quote.free0 : quote(s, city, qty: items.fold(0, (a, x) => a + x.qty), kg: kg, m: method, goods: goods, gate: gate);
    if (q == null || (gate && method == PayMethod.cod)) {
      for (final c in lines) {
        product(c.productId)!.stock += c.qty;
      }
      return (null, const Msg('ဤရောင်းသူသည် ဤမြို့သို့ ဤနည်းဖြင့် မပို့ပါ', 'This seller does not deliver to this city this way'));
    }
    final b = me!;
    b.contactPhone = prettyPhone(phone);
    final o = Order(
      id: _nextOrderId(),
      buyerId: b.id,
      buyerName: b.name,
      buyerPhone: prettyPhone(phone),
      buyerRefund: [if (b.refundKpay.isNotEmpty) 'KBZPay ${b.refundKpay}', if (b.refundWave.isNotEmpty) 'WavePay ${b.refundWave}'].join(' · '),
      buyerKpayQr: b.refundKpayQr,
      buyerWaveQr: b.refundWaveQr,
      sellerId: s.id,
      items: items,
      delivery: q.ship,
      codFee: q.cod,
      total: goods + q.total,
      method: method,
      proof: cash ? null : proof,
      txn: cash ? '' : asciiDigits(txn.trim()),
      status: cash ? OrderStatus.confirmed : OrderStatus.checking,
      pickup: pickup,
      gate: !pickup && gate,
      shipNote: pickup ? '' : [if (q.free) 'Free delivery', if (q.days.isNotEmpty) '${q.days} days'].join(' · '),
      pickupCode: pickup ? (1000 + Random().nextInt(9000)).toString() : '',
      city: pickup ? s.city : city,
      address: pickup ? 'Self-collection: ${s.pickupAddress}' : address.trim(),
      created: today,
      log: [
        LogEntry(today, switch (method) {
          PayMethod.shop => 'Order placed (self-collection, pay at shop)',
          PayMethod.cod => 'Order placed (cash on delivery)',
          PayMethod.kpay => 'Order placed, KBZPay screenshot sent',
          PayMethod.wave => 'Order placed, WavePay screenshot sent',
          PayMethod.aya => 'Order placed, AYA Pay screenshot sent',
          PayMethod.cb => 'Order placed, CB Pay screenshot sent',
        }),
      ],
    );
    orders.insert(0, o);
    cart.removeWhere(lines.contains);
    if (!pickup) {
      b.address = address.trim();
      b.city = city;
    }
    changed();
    return (o, null);
  }

  void _restock(Order o) {
    for (final x in o.items) {
      final p = product(x.productId);
      if (p != null) p.stock += x.qty;
    }
  }

  void setStatus(Order o, OrderStatus st) {
    o.status = st;
    o.log.add(
      LogEntry(today, switch (st) {
        OrderStatus.confirmed => 'Seller confirmed payment',
        OrderStatus.notFound => 'Seller could not find the payment',
        OrderStatus.shipped => o.pickup ? 'Ready for collection' : 'Shipped',
        OrderStatus.delivered => o.method == PayMethod.cod ? 'Delivered, cash received' : (o.pickup ? 'Collected' : 'Delivered'),
        OrderStatus.cancelled => 'Cancelled',
        OrderStatus.checking => 'Checking payment',
      }),
    );
    if (st == OrderStatus.cancelled) _restock(o);
    changed();
  }

  /// Seller marks a delivery order as sent, saying how (optional) and a tracking number or rider phone.
  void ship(Order o, {String courier = '', String tracking = ''}) {
    o.courier = courier;
    o.tracking = tracking.trim();
    setStatus(o, OrderStatus.shipped);
  }

  /// Buyer sends or changes payment proof while the seller has not confirmed yet.
  Msg? updateProof(Order o, String? newProof, String txn) {
    final t = asciiDigits(txn.trim());
    if (!RegExp(r'^\d{4,6}$').hasMatch(t)) return const Msg('ငွေလွှဲ အမှတ် ၄–၆ လုံး ထည့်ပါ', 'Enter 4 to 6 digits');
    if (newProof != null) o.proof = newProof;
    if (o.proof == null) return const Msg('ငွေလွှဲ screenshot တင်ပါ', 'Please upload the payment screenshot');
    final was = o.status;
    o.txn = t;
    o.status = OrderStatus.checking;
    o.log.add(LogEntry(today, was == OrderStatus.checking ? 'Buyer updated payment proof' : 'Buyer sent payment details again'));
    changed();
    return null;
  }

  Msg? handOver(Order o, String code) {
    if (asciiDigits(code.trim()) != o.pickupCode) {
      return const Msg('Code မကိုက်ပါ။ ဝယ်သူ၏ app ထဲမှ code ကို ကြည့်ပါ။', 'Code does not match. Ask for the code in the buyer\'s app.');
    }
    o.status = OrderStatus.delivered;
    o.log.add(LogEntry(today, o.method == PayMethod.shop ? 'Collected, cash received at shop' : 'Collected at shop'));
    changed();
    return null;
  }

  void notCollected(Order o) {
    o.status = OrderStatus.cancelled;
    o.log.add(LogEntry(today, 'Cancelled: not collected in 3 days'));
    _restock(o);
    changed();
  }

  void review(Order o, int stars, String text) {
    o.review = Review(stars, text);
    final s = seller(o.sellerId);
    if (s != null) {
      s.rating = ((s.rating * s.reviews) + stars) / (s.reviews + 1);
      s.rating = (s.rating * 10).round() / 10;
      s.reviews += 1;
    }
    changed();
  }

  void report({required bool aboutProduct, required String target, required String reason, required String note}) {
    reports.insert(
      0,
      Report(
        id: live ? 'R-${DateTime.now().millisecondsSinceEpoch.toRadixString(36).toUpperCase()}' : 'R-${(8 + reports.length).toString().padLeft(2, '0')}',
        aboutProduct: aboutProduct,
        target: target,
        reason: reason,
        note: note.trim().isEmpty ? '—' : note.trim(),
        by: me?.name ?? 'Buyer',
        date: today,
      ),
    );
    changed();
  }

  // ---------- seller ----------
  Msg? submitApplication({
    required String city,
    required String contactPhone,
    required String kpay,
    required String kpayName,
    String? kpayQr,
    required String wave,
    required String waveName,
    required bool cod,
    required bool agreed,
    required Map<String, String?> docs,
  }) {
    final s = myShop!;
    if (!validPhone(contactPhone)) return const Msg('ဆက်သွယ်ရန် ဖုန်းနံပါတ် ထည့်ပါ', 'Enter a contact phone number');
    if ((kpay.isNotEmpty && !validPhone(kpay)) || (wave.isNotEmpty && !validPhone(wave))) {
      return const Msg('Wallet နံပါတ်ကို 09 ဖြင့် စပါ', 'Wallet numbers must start with 09');
    }
    if (kpay.isEmpty && wave.isEmpty && !cod) {
      return const Msg('ငွေလက်ခံမည့်နည်း တစ်ခု အနည်းဆုံး ထည့်ပါ', 'Add at least one way to get paid');
    }
    if (live && (docs['nrcf'] == null || docs['nrcb'] == null)) {
      return const Msg('မှတ်ပုံတင် အရှေ့ နှင့် အနောက် ဓာတ်ပုံ ထည့်ပါ', 'Add photos of the front and back of your NRC');
    }
    if (!agreed) return const Msg('ရောင်းသူ စည်းကမ်းချက်များကို သဘောတူပါ', 'Please agree to the Seller terms');
    s
      ..city = city
      ..phone = prettyPhone(contactPhone)
      ..cod = cod
      ..kpay = kpay.isEmpty ? null : Wallet(name: kpayName.isEmpty ? s.owner : kpayName, phone: prettyPhone(kpay), qr: kpayQr)
      ..wave = wave.isEmpty ? null : Wallet(name: waveName.isEmpty ? s.owner : waveName, phone: prettyPhone(wave))
      ..docs = docs
      ..status = SellerStatus.pending
      ..applied = today;
    changed();
    return null;
  }

  void reapply() {
    myShop!.status = SellerStatus.draft;
    changed();
  }

  Msg? saveWallet(String kind, String phone, String name) {
    if (!validPhone(phone)) return const Msg('Wallet ဖုန်းနံပါတ် မှန်ကန်စွာ ထည့်ပါ', 'Enter a correct wallet phone number');
    if (name.trim().isEmpty) return const Msg('အကောင့်အမည် ထည့်ပါ', 'Enter the account name');
    final s = myShop!;
    final old = s.wallet(kind);
    s.setWallet(kind, Wallet(name: name.trim(), phone: prettyPhone(phone), qr: old?.qr, sample: old?.sample ?? false));
    changed();
    return null;
  }

  void setWalletQr(String kind, String img) {
    final s = myShop!;
    final w = s.wallet(kind) ?? Wallet(name: s.owner, phone: s.phone);
    w.qr = img;
    s.setWallet(kind, w);
    changed();
  }

  Msg? turnOffWallet(String kind) {
    final s = myShop!;
    if (s.walletsOn.where((k) => k != kind).isEmpty && !s.cod) {
      return const Msg('ငွေလက်ခံမည့်နည်း တစ်ခု ကျန်ရမည်', 'Keep at least one way to get paid');
    }
    s.setWallet(kind, null);
    changed();
    return null;
  }

  /// Saves all delivery settings from an edited copy of the shop.
  Msg? saveDeliverySettings(Seller d) {
    final s = myShop!;
    s
      ..city = d.city
      ..delivery = d.delivery
      ..daysLocal = d.daysLocal.trim()
      ..localCities = [...d.localCities.where((c) => c != d.city)]
      ..rates = [
        for (final r in d.rates)
          if (!d.isLocal(r.city)) CityRate(r.city, r.fee, r.days.trim()),
      ]
      ..otherAll = d.otherAll || d.rates.isEmpty
      ..deliveryOther = d.deliveryOther
      ..daysOther = d.daysOther.trim()
      ..noOtherCities = d.noOtherCities
      ..extraMode = ExtraMode.none
      ..deliveryPerItem = d.deliveryPerItem
      ..kgIncluded = d.kgIncluded
      ..perKg = d.perKg
      ..freeOver = d.freeOver
      ..freeLocalOnly = d.freeLocalOnly
      ..gate = false
      ..gateFee = d.gateFee
      ..gateDays = d.gateDays.trim()
      ..gateNote = d.gateNote.trim()
      ..cod = d.cod || s.walletsOn.isEmpty
      ..codPercent = false
      ..codFee = d.codFee
      ..codPct = d.codPct
      ..codLocalOnly = d.codLocalOnly;
    changed();
    return null;
  }

  Msg? savePickup({required bool on, required String address, required String hours, required String note}) {
    if (on && address.trim().isEmpty) return const Msg('လာယူရမည့်လိပ်စာ ထည့်ပါ', 'Enter the pickup address');
    myShop!
      ..pickup = on
      ..pickupAddress = address.trim()
      ..pickupHours = hours.trim()
      ..pickupNote = note.trim();
    changed();
    return null;
  }

  Msg? saveContact({required String viber, required bool showViber, required String fb, required bool showFb}) {
    if (viber.isNotEmpty && !validPhone(viber)) return const Msg('Viber ဖုန်းနံပါတ် မှန်ကန်စွာ ထည့်ပါ', 'Enter a correct Viber phone number');
    if ((showViber && viber.isEmpty) || (showFb && fb.trim().isEmpty)) {
      return const Msg('ပြမည်ဆိုလျှင် နံပါတ်/link ထည့်ပါ', 'Add the number or link before showing it');
    }
    myShop!
      ..viber = viber.isEmpty ? '' : prettyPhone(viber)
      ..facebook = fb.trim()
      ..showViber = showViber
      ..showFacebook = showFb;
    changed();
    return null;
  }

  void saveShopInfo({required String name, required String nameMm}) {
    myShop!
      ..name = name
      ..nameMm = nameMm.isEmpty ? name : nameMm;
    changed();
  }

  /// Creates or updates a product. Blocks banned items.
  Msg? saveProduct(Product? existing, Product draft) {
    final text = '${draft.nameMm} ${draft.nameEn} ${draft.description} ${draft.brand} ${draft.details}'.toLowerCase();
    final bad = bannedWords.where((b) => text.contains(b)).firstOrNull;
    if (bad != null) {
      return Msg('"$bad" သည် တားမြစ်ပစ္စည်း ဖြစ်၍ တင်၍မရပါ', '"$bad" is a banned item and can\'t be listed');
    }
    if (existing == null) {
      if (feesOn && myShop!.listingsPaused) {
        return const Msg('ငွေတောင်းခံလွှာ မပေးရသေး၍ ပစ္စည်းအသစ်တင်ခွင့် ခေတ္တပိတ်ထားသည်', 'New listings are paused until your invoice is paid');
      }
      products.insert(0, draft);
    } else {
      existing
        ..nameMm = draft.nameMm
        ..nameEn = draft.nameEn
        ..price = draft.price
        ..stock = draft.stock
        ..category = draft.category
        ..sub = draft.sub
        ..description = draft.description
        ..sizes = draft.sizes
        ..colours = draft.colours
        ..brand = draft.brand
        ..material = draft.material
        ..used = draft.used
        ..weight = draft.weight
        ..specs = draft.specs
        ..optionPrices = draft.optionPrices
        ..readyDays = draft.readyDays
        ..details = draft.details
        ..photos = draft.photos
        ..hidden = draft.hidden || existing.hiddenByAdmin;
    }
    changed();
    return null;
  }

  void deleteProduct(Product p) {
    if (p.listed.startsWith(month)) {
      deletedThisMonth['${p.sellerId}$month'] = (deletedThisMonth['${p.sellerId}$month'] ?? 0) + 1;
    }
    products.remove(p);
    cart.removeWhere((c) => c.productId == p.id);
    changed();
  }

  // ---------- admin ----------
  void setCheck(String sid, String k, bool v) {
    (adminChecks[sid] ??= {})[k] = v;
    changed();
  }

  void approve(Seller s) {
    s.status = SellerStatus.approved;
    changed();
  }

  void reject(Seller s, String reason) {
    s
      ..status = SellerStatus.rejected
      ..rejectReason = reason;
    changed();
  }

  void suspend(Seller s, bool on) {
    s.status = on ? SellerStatus.suspended : SellerStatus.approved;
    changed();
  }

  void resolveReport(Report r, String action) {
    if (action == 'hide') {
      final p = product(r.target);
      if (p != null) {
        p.hidden = true;
        p.hiddenByAdmin = true;
      }
      r.status = 'product hidden';
    } else if (action == 'suspend') {
      final sid = r.aboutProduct ? product(r.target)?.sellerId : r.target;
      if (sid != null) seller(sid)?.status = SellerStatus.suspended;
      r.status = 'seller suspended';
    } else {
      r.status = 'dismissed';
    }
    changed();
  }

  /// Admin: the help number shown on "Forgot password" and in Help. Empty hides it.
  Msg? setSupportPhone(String v) {
    if (v.trim().isNotEmpty && !looksLikePhone(v)) return const Msg('ဖုန်းနံပါတ် မှန်ကန်စွာ ထည့်ပါ', 'Enter a correct phone number');
    supportPhone = v.trim().isEmpty ? '' : prettyPhone(v);
    changed();
    return null;
  }

  void setFeesOn(bool on) {
    feesOn = on;
    if (!on) {
      for (final s in sellers) {
        s.listingsPaused = false;
      }
    }
    changed();
  }

  void closeMonth() {
    if (!feesOn) return;
    for (final s in sellers.where((s) => [SellerStatus.approved, SellerStatus.suspended].contains(s.status))) {
      final n = listedIn(s.id, month);
      if (n > 0) invoices.add(Invoice(sellerId: s.id, month: month, count: n));
    }
    closedMonths.add(month);
    changed();
  }

  void markPaid(Invoice i) {
    i
      ..paid = true
      ..paidOn = today;
    seller(i.sellerId)?.listingsPaused = false;
    changed();
  }

  void pauseListings(Seller s, bool on) {
    s.listingsPaused = on;
    changed();
  }

  // ---------- real accounts and shared data (Firebase) ----------
  static const _liveKey = 'zaeelink-live-v1';

  /// True in the real Android app; false in the web preview and tests (demo data).
  bool get live => Cloud.enabled;

  Sync? _sync;
  Map<String, Map<String, String?>> _privDocs = {}; // seller id -> NRC/selfie photos (owner + admin only)

  Map<String, dynamic> _localJson() => {
    'lang': lang,
    'langChosen': langChosen,
    'role': role?.name,
    'buyerId': buyerId,
    'sellerId': sellerId,
    'adminIn': adminIn,
    'guideSeen': guideSeen.toList(),
    'termsOk': termsOk,
    'cart': cart.map((e) => e.toJson()).toList(),
  };

  Future<void> _loadLive() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_liveKey);
      if (raw != null) {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        lang = j['lang'] ?? 'mm';
        langChosen = j['langChosen'] ?? false;
        role = j['role'] == null ? null : Role.values.byName(j['role']);
        buyerId = j['buyerId'];
        sellerId = j['sellerId'];
        adminIn = j['adminIn'] ?? false;
        guideSeen.addAll(List<String>.from(j['guideSeen'] ?? []));
        termsOk.addAll(Map<String, int>.from(j['termsOk'] ?? {}));
        cart = [for (final e in (j['cart'] as List? ?? [])) CartLine.fromJson(Map<String, dynamic>.from(e))];
      }
    } catch (_) {}
    User? u;
    try {
      u = await Cloud.auth.authStateChanges().first.timeout(const Duration(seconds: 5));
    } catch (_) {
      u = Cloud.auth.currentUser;
    }
    // Saved sign-in must match the Firebase user, else start signed out.
    if (u == null || buyerId != u.uid) buyerId = null;
    if (u == null || sellerId != u.uid) sellerId = null;
    if (u == null || !_isAdmin(u)) adminIn = false;
    if (buyerId != null) {
      try {
        final d = await Cloud.db.collection('buyers').doc(buyerId).get();
        if (d.exists) buyers = [Buyer.fromJson(d.data()!)];
      } catch (_) {}
    }
    if (buyerId != null || sellerId != null) await _checkPwReset();
    _subscribe();
  }

  /// Reads the flag that the adminResetPassword function sets after giving a temporary password.
  Future<void> _checkPwReset() async {
    final u = Cloud.user;
    if (u == null) {
      mustChangePw = false;
      return;
    }
    try {
      mustChangePw = (await Cloud.db.collection('pwReset').doc(u.uid).get()).exists;
    } catch (_) {}
  }

  bool _isAdmin(User u) => u.email?.toLowerCase() == adminEmail && u.emailVerified;

  /// Listens to what this user may read. Public: shops, products, app settings.
  void _subscribe() {
    _sync?.stop();
    final sync = _sync = Sync(_onData);
    final db = Cloud.db;
    sync.listen('sellers', db.collection('sellers'));
    sync.listen('products', db.collection('products'));
    sync.listenDoc('settings', 'app');
    final uid = Cloud.user?.uid;
    if (uid == null) return;
    if (adminIn) {
      sync.listen('orders', db.collection('orders'));
      sync.listen('reports', db.collection('reports'));
      sync.listen('invoices', db.collection('invoices'));
      sync.listen('sellerPrivate', db.collection('sellerPrivate'));
      sync.listen('buyers', db.collection('buyers'));
      sync.listenDoc('settings', 'admin');
    } else if (role == Role.seller && sellerId == uid) {
      sync.listen('orders', db.collection('orders').where('sellerId', isEqualTo: uid));
      sync.listen('invoices', db.collection('invoices').where('sellerId', isEqualTo: uid));
      sync.listenDoc('sellerPrivate', uid);
    } else if (role == Role.buyer && buyerId == uid) {
      sync.listen('orders', db.collection('orders').where('buyerId', isEqualTo: uid));
      sync.listenDoc('buyers', uid);
    }
  }

  List<T> _parse<T>(Map<String, Map<String, dynamic>> docs, T Function(Map<String, dynamic>) f) {
    final out = <T>[];
    for (final d in docs.values) {
      try {
        out.add(f(d));
      } catch (e) {
        debugPrint('bad doc: $e');
      }
    }
    return out;
  }

  void _applyPrivDocs() {
    for (final s in sellers) {
      s.docs = Map<String, String?>.from(_privDocs[s.id] ?? {});
    }
  }

  void _onData(String coll, Map<String, Map<String, dynamic>> docs) {
    switch (coll) {
      case 'sellers':
        sellers = _parse(docs, Seller.fromJson);
        _applyPrivDocs();
      case 'sellerPrivate':
        if (adminIn) _privDocs = {};
        for (final e in docs.entries) {
          _privDocs[e.key] = Map<String, String?>.from(e.value['docs'] ?? {});
        }
        _applyPrivDocs();
      case 'products':
        products = _parse(docs, Product.fromJson)..sort((a, b) => b.listed.compareTo(a.listed));
      case 'orders':
        orders = _parse(docs, Order.fromJson)..sort((a, b) => b.created.compareTo(a.created));
      case 'reports':
        reports = _parse(docs, Report.fromJson)..sort((a, b) => b.date.compareTo(a.date));
      case 'invoices':
        invoices = _parse(docs, Invoice.fromJson);
      case 'buyers':
        if (adminIn) {
          buyers = _parse(docs, Buyer.fromJson);
        } else if (docs.isNotEmpty) {
          buyers = _parse(docs, Buyer.fromJson);
        }
      case 'settings':
        final a = docs['app'];
        if (a != null) {
          feesOn = a['feesOn'] ?? false;
          supportPhone = a['supportPhone'] ?? '';
          extraCities = List<String>.from(a['extraCities'] ?? []);
        }
        final m = docs['admin'];
        if (m != null) {
          closedMonths = List<String>.from(m['closedMonths'] ?? []);
          deletedThisMonth = Map<String, int>.from(m['deletedThisMonth'] ?? {});
          adminChecks = (m['adminChecks'] as Map? ?? {}).map((k, v) => MapEntry(k as String, Map<String, bool>.from(v as Map)));
        }
    }
    notifyListeners();
    _push(); // sets the baseline; writes nothing unless this device changed something
  }

  Map<String, dynamic> _pubSeller(Seller s) => s.toJson()
    ..remove('password')
    ..remove('docs');

  /// Everything this device holds, by collection. Firestore rules decide what may really be written.
  void _push() {
    final sync = _sync;
    final uid = Cloud.user?.uid;
    if (sync == null || uid == null) return;
    sync.push({
      'sellers': {for (final s in sellers) s.id: _pubSeller(s)},
      'sellerPrivate': {
        for (final s in sellers)
          if ((adminIn || s.id == uid) && s.docs.isNotEmpty) s.id: {'docs': s.docs},
      },
      'products': {for (final p in products) p.id: p.toJson()},
      'orders': {for (final o in orders) o.id: o.toJson()},
      'buyers': {for (final b in buyers) b.id: b.toJson()..remove('password')},
      'reports': {for (final r in reports) r.id: r.toJson()},
      'invoices': {for (final i in invoices) '${i.sellerId}_${i.month}': i.toJson()},
      'settings': {
        'app': {'feesOn': feesOn, 'extraCities': extraCities, if (adminIn || supportPhone.isNotEmpty) 'supportPhone': supportPhone},
        if (adminIn) 'admin': {'closedMonths': closedMonths, 'deletedThisMonth': deletedThisMonth, 'adminChecks': adminChecks},
      },
    });
  }

  static Msg _authMsg(Object e) {
    final code = e is FirebaseAuthException ? e.code : '';
    return switch (code) {
      'invalid-credential' || 'wrong-password' || 'invalid-login-credentials' => _badPw,
      'user-not-found' => _noAccount,
      'invalid-verification-code' || 'invalid-verification-id' || 'session-expired' => _badCode,
      'email-already-in-use' => const Msg('ဤ email ဖြင့် အကောင့်ရှိပြီး။ "ဝင်ရန်" ကို နှိပ်ပါ။', 'This email already has an account. Tap "Log in".'),
      'weak-password' => const Msg('စကားဝှက် ပိုခိုင်မာအောင် ထားပါ', 'Please use a stronger password'),
      'invalid-email' => const Msg('Email မှန်ကန်စွာ ထည့်ပါ', 'Enter a valid email'),
      'invalid-phone-number' => const Msg('ဖုန်းနံပါတ် မှားနေသည်', 'That phone number is not valid'),
      'too-many-requests' => const Msg('ကြိုးစားမှု များလွန်း၍ ခဏစောင့်ပြီး ပြန်စမ်းပါ', 'Too many tries. Please wait a while and try again.'),
      'network-request-failed' => const Msg('အင်တာနက် မရပါ', 'No internet connection'),
      'quota-exceeded' => const Msg('ယနေ့ SMS အရေအတွက် ပြည့်သွားပြီ', 'SMS limit reached for today. Try email instead.'),
      _ => Msg('မအောင်မြင်ပါ ($code)', 'Something went wrong (${code.isEmpty ? e : code})'),
    };
  }

  /// Sends a real SMS code (Firebase phone sign-in).
  /// Real log in / sign up with a password. A phone number is turned into a hidden login name (see [Cloud.phoneLogin]).
  Future<Msg?> liveAuth({
    required bool asSeller,
    required bool signUp,
    required bool byPhone,
    required String id,
    String name = '',
    String owner = '',
    String password = '',
    String code = '',
  }) async {
    try {
      UserCredential uc;
      {
        // Phone + password: the phone number becomes a hidden login name (no SMS needed).
        final email = byPhone ? Cloud.phoneLogin(normPhone(id)) : id.trim().toLowerCase();
        if (signUp) {
          try {
            uc = await Cloud.auth.createUserWithEmailAndPassword(email: email, password: password);
          } on FirebaseAuthException catch (e) {
            // Same person opening their second account type (buyer + seller) with one email.
            if (e.code != 'email-already-in-use') rethrow;
            uc = await Cloud.auth.signInWithEmailAndPassword(email: email, password: password);
          }
        } else {
          uc = await Cloud.auth.signInWithEmailAndPassword(email: email, password: password);
        }
      }
      final uid = uc.user!.uid;
      final ref = Cloud.db.collection(asSeller ? 'sellers' : 'buyers').doc(uid);
      final snap = await ref.get();
      final phone = byPhone ? prettyPhone(id) : '';
      final email = byPhone ? '' : id.trim().toLowerCase();
      if (asSeller) {
        Seller? s = snap.exists ? Seller.fromJson(snap.data()!) : null;
        if (s == null || s.status == SellerStatus.deleted) {
          if (!signUp) {
            await Cloud.auth.signOut();
            return _noAccount;
          }
          s = Seller(
            id: uid,
            name: name.trim(),
            owner: owner.trim().isEmpty ? name.trim() : owner.trim(),
            phone: phone,
            email: email,
            joined: month,
            applied: today,
            colour: 0xFF0E7A43,
          );
          await ref.set(_pubSeller(s));
          termsOk['seller:$uid'] = termsVersion;
        }
        sellers = [...sellers.where((x) => x.id != uid), s];
        sellerId = uid;
        role = Role.seller;
      } else {
        Buyer? b = snap.exists ? Buyer.fromJson(snap.data()!) : null;
        if (b == null) {
          if (!signUp) {
            await Cloud.auth.signOut();
            return _noAccount;
          }
          b = Buyer(id: uid, name: name.trim(), phone: phone, email: email);
          await ref.set(b.toJson()..remove('password'));
          termsOk['buyer:$uid'] = termsVersion;
        }
        buyers = [b];
        buyerId = uid;
        role = Role.buyer;
      }
      adminIn = false;
      await _checkPwReset();
      _subscribe();
      notifyListeners();
      _save();
      return null;
    } catch (e) {
      return _authMsg(e);
    }
  }

  /// Changes the signed-in user's password. [current] is the old (or temporary) password.
  Future<Msg?> changePassword(String current, String next) async {
    if (!live) {
      final acc = role == Role.seller ? myShop : null;
      final b = role == Role.seller ? null : me;
      if (acc == null && b == null) return _noAccount;
      if ((acc?.password ?? b!.password) != current) return _badPw;
      if (acc != null) acc.password = next;
      if (b != null) b.password = next;
      mustChangePw = false;
      changed();
      return null;
    }
    final u = Cloud.auth.currentUser;
    if (u == null || u.email == null) return _noAccount;
    try {
      await u.reauthenticateWithCredential(EmailAuthProvider.credential(email: u.email!, password: current));
      await u.updatePassword(next);
      if (mustChangePw) {
        try {
          await Cloud.db.collection('pwReset').doc(u.uid).delete();
        } catch (_) {}
      }
      mustChangePw = false;
      notifyListeners();
      return null;
    } catch (e) {
      return _authMsg(e);
    }
  }

  static String _tempPw() {
    const chars = 'abcdefghjkmnpqrstuvwxyz23456789';
    final r = Random.secure();
    return List.generate(6, (_) => chars[r.nextInt(chars.length)]).join();
  }

  /// Admin: gives a user a new temporary password. [login] is their phone number or email.
  /// Returns the password to send them; they choose their own after logging in.
  Future<(String?, Msg?)> adminResetPassword(String login, {String? uid}) async {
    final v = login.trim();
    final isEmail = v.contains('@');
    if (!live) {
      final pw = _tempPw();
      var found = false;
      for (final s in sellers.where((x) => uid != null ? x.id == uid : _matches(x.phone, x.email, byPhone: !isEmail, value: v))) {
        s.password = pw;
        found = true;
      }
      for (final b in buyers.where((x) => uid == null && _matches(x.phone, x.email, byPhone: !isEmail, value: v))) {
        b.password = pw;
        found = true;
      }
      if (!found) return (null, const Msg('ဤ ဖုန်း/email ဖြင့် အကောင့် မတွေ့ပါ', 'No account with this phone or email'));
      changed();
      return (pw, null);
    }
    try {
      final r = await FirebaseFunctions.instanceFor(
        region: 'asia-southeast1',
      ).httpsCallable('adminResetPassword').call(uid != null ? {'uid': uid} : {'login': isEmail ? v.toLowerCase() : Cloud.phoneLogin(normPhone(v))});
      return ((r.data as Map)['password'] as String, null);
    } on FirebaseFunctionsException catch (e) {
      return (
        null,
        switch (e.code) {
          'not-found' when e.message == 'No account' => const Msg('ဤ ဖုန်း/email ဖြင့် အကောင့် မတွေ့ပါ', 'No account with this phone or email'),
          'not-found' => const Msg('Server function မတပ်ဆင်ရသေးပါ', 'The server function is not set up yet'),
          'permission-denied' => const Msg('အက်ဒမင်သာ လုပ်နိုင်သည်', 'Only the admin can do this'),
          'failed-precondition' => const Msg('အက်ဒမင်အကောင့်အတွက် မရပါ', 'Not for the admin account'),
          _ => Msg('မအောင်မြင်ပါ (${e.code})', 'Something went wrong (${e.code})'),
        },
      );
    } catch (e) {
      return (null, _authMsg(e));
    }
  }

  Future<Msg?> resetPassword(String email) async {
    try {
      await Cloud.auth.sendPasswordResetEmail(email: email.trim().toLowerCase());
      return null;
    } catch (e) {
      return _authMsg(e);
    }
  }

  /// Admin: only the verified [adminEmail]. [create] makes the account the first time.
  Future<Msg?> adminSignIn(String email, String password, {bool create = false}) async {
    if (email.trim().toLowerCase() != adminEmail) {
      return const Msg('ဤ email သည် အက်ဒမင် မဟုတ်ပါ', 'This email is not the admin');
    }
    try {
      final e = email.trim().toLowerCase();
      final uc = create
          ? await Cloud.auth.createUserWithEmailAndPassword(email: e, password: password)
          : await Cloud.auth.signInWithEmailAndPassword(email: e, password: password);
      await uc.user!.reload();
      final u = Cloud.auth.currentUser!;
      if (!u.emailVerified) {
        await u.sendEmailVerification();
        await Cloud.auth.signOut();
        return const Msg(
          'အတည်ပြု link ကို email သို့ ပို့ပြီး။ Link ကိုဖွင့်ပြီး ပြန်ဝင်ပါ။',
          'We sent a verification link to your email. Open it, then log in again.',
        );
      }
      adminIn = true;
      role = Role.admin;
      _subscribe();
      notifyListeners();
      _save();
      return null;
    } catch (e) {
      return _authMsg(e);
    }
  }

  /// Signs out after pending writes reach the server. Buyer account deletion also removes the login,
  /// unless the same login still has a seller shop.
  Future<void> _liveLeave({bool deleteUser = false}) async {
    try {
      await Cloud.db.waitForPendingWrites().timeout(const Duration(seconds: 10));
    } catch (_) {}
    final u = Cloud.auth.currentUser;
    if (deleteUser && u != null) {
      try {
        final shop = await Cloud.db.collection('sellers').doc(u.uid).get();
        final keep = shop.exists && shop.data()?['status'] != 'deleted';
        if (!keep) await u.delete();
      } catch (e) {
        debugPrint('delete user: $e');
      }
    }
    _sync?.stop();
    _sync = null;
    try {
      await Cloud.auth.signOut();
    } catch (_) {}
    buyerId = null;
    sellerId = null;
    adminIn = false;
    mustChangePw = false;
    orders = [];
    buyers = [];
    reports = [];
    invoices = [];
    _privDocs = {};
    _applyPrivDocs();
    _subscribe();
    notifyListeners();
    _save();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);
  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
  static AppState read(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
