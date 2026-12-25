import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shwezay/app_state.dart';
import 'package:shwezay/l10n.dart';
import 'package:shwezay/data/models.dart';
import 'package:shwezay/main.dart';

Future<AppState> fresh() async {
  SharedPreferences.setMockInitialValues({});
  return AppState.load();
}

void main() {
  test('seller ships with courier and tracking', () async {
    final s = await fresh();
    final o = s.orders.firstWhere((o) => o.status == OrderStatus.confirmed && !o.pickup);
    s.ship(o, courier: 'royal', tracking: ' RX123 ');
    expect(o.status, OrderStatus.shipped);
    expect(o.courier, 'royal');
    expect(o.tracking, 'RX123');
  });

  test('browse by department, sub-category and quick filters', () async {
    final s = await fresh();
    s.browse(dept: 'women');
    expect(s.browseList('').map((p) => p.id), containsAll(['p1', 'p2', 'p3']));
    expect(s.browseList('').map((p) => p.id), isNot(contains('p5')));
    s.browse(sub: 'p-phone');
    expect(s.homeDept, 'phones');
    expect(s.browseList('').map((p) => p.id).toSet(), {'p5', 'p7'});
    s.browse(quick: 'order');
    expect(s.browseList('').map((p) => p.id), ['p14']);
    s.browse(dept: 'kids');
    expect(s.browseList(''), isEmpty);
  });

  test('terms: asked once, again after a version change', () async {
    final s = await fresh();
    s.chooseRole(Role.buyer);
    s.logIn(asSeller: false, byPhone: true, id: '09450123456', password: 'demo123');
    expect(s.needsTerms, isTrue); // demo account never accepted
    s.acceptTerms();
    expect(s.needsTerms, isFalse);
    s.chooseRole(Role.seller);
    expect(s.signUp(asSeller: true, byPhone: true, id: '09888000111', name: 'New Shop', code: '123456'), isNull);
    expect(s.needsTerms, isFalse); // accepted at sign-up
  });

  test('delivery, COD and self-collection prices', () async {
    final s = await fresh();
    final hla = s.seller('s1')!;
    final ygn = s.quote(hla, 'Yangon', qty: 2, m: PayMethod.cod, goods: 24000)!;
    expect(ygn.ship, 2500); // one fee per order
    expect(ygn.cod, 1000);
    expect(s.payMethods(hla, 'Mandalay', pickup: false), isNot(contains(PayMethod.cod)));
    expect(s.payMethods(hla, 'Yangon', pickup: true), contains(PayMethod.shop));
    final bago = s.seller('s3')!;
    expect(s.quote(bago, 'Bago', qty: 1, m: PayMethod.cod, goods: 30000)!.cod, 1000); // fixed COD fee
  });

  test('own cities, chosen other cities, free delivery, added city', () async {
    final s = await fresh();
    final hla = s.seller('s1')!;
    final mdy = s.quote(hla, 'Mandalay', qty: 1, m: PayMethod.kpay, goods: 20000)!;
    expect(mdy.base, 4000); // own row
    expect(mdy.days, '2-4');
    final kz = s.seller('s2')!; // rows for Yangon and Nay Pyi Taw only
    expect(s.quote(kz, 'Yangon', qty: 1, m: PayMethod.kpay, goods: 20000)!.base, 5000); // own row
    expect(s.quote(kz, 'Bago', qty: 1, m: PayMethod.kpay, goods: 20000), isNull);
    expect(s.payMethods(hla, 'Yangon', pickup: false), containsAll([PayMethod.kpay, PayMethod.wave, PayMethod.aya]));
    expect(s.quote(hla, 'Thanlyin', qty: 3, m: PayMethod.kpay, goods: 20000)!.ship, 2500); // same price as Yangon
    expect(s.payMethods(hla, 'Thanlyin', pickup: false), contains(PayMethod.cod)); // counts as my city
    expect(s.quote(hla, 'Taunggyi', qty: 1, m: PayMethod.kpay, goods: 20000)!.base, 4500); // other cities
    expect(s.quote(hla, 'Yangon', qty: 3, m: PayMethod.kpay, goods: 70000)!.ship, 0); // free over 60,000
    expect(s.quote(hla, 'Thanlyin', qty: 3, m: PayMethod.kpay, goods: 70000)!.ship, 0);
    expect(s.quote(hla, 'Mandalay', qty: 3, m: PayMethod.kpay, goods: 70000)!.ship, 4000); // not free there
    expect(s.freeGap(hla, 'Yangon', 50000), 10000);
    expect(s.addCity(' hmawbi '), 'Hmawbi');
    expect(s.addCity('Hmawbi'), 'Hmawbi'); // no duplicate
    expect(s.addCity('ရန်ကုန်'), 'Yangon');
    expect(s.allCities, contains('Hmawbi'));
  });

  test('price per option and category choices', () async {
    final s = await fresh();
    final redmi = s.product('p5')!;
    expect(redmi.priceFor('128GB'), 460000);
    expect(redmi.priceFor('256GB'), 520000);
    expect(redmi.minPrice, 460000);
    expect(s.addToCart(redmi, 1, '', 'Black')!.en, 'Please choose storage');
    expect(s.logIn(asSeller: false, byPhone: true, id: '09450123456', password: 'demo123'), isNull);
    s.cart.clear();
    expect(s.addToCart(redmi, 1, '128GB', 'Black'), isNull);
    final (o, err) = s.placeOrder(
      s: s.seller('s2')!,
      pickup: false,
      city: 'Mandalay',
      address: 'x',
      phone: '09450123456',
      method: PayMethod.kpay,
      proof: 'sample',
      txn: '123456',
    );
    expect(err, isNull);
    expect(o!.items.first.price, 460000);
    expect(o.total, 460000 + 4000);
  });

  test('buyer places a pickup order and seller hands over with the code', () async {
    final s = await fresh();
    expect(s.logIn(asSeller: false, byPhone: true, id: '၀၉ ၄၅၀ ၁၂၃ ၄၅၆', password: 'demo123'), isNull);
    final (o, err) = s.placeOrder(s: s.seller('s1')!, pickup: true, city: 'Yangon', address: '', phone: '09450123456', method: PayMethod.shop);
    expect(err, isNull);
    expect(o!.total, 12000);
    expect(o.status, OrderStatus.confirmed);
    s.setStatus(o, OrderStatus.shipped);
    expect(s.handOver(o, '0000'), isNotNull);
    expect(s.handOver(o, o.pickupCode), isNull);
    expect(o.paid, isTrue);
  });

  test('wallet orders need proof; buyer can fix proof later', () async {
    final s = await fresh();
    s.logIn(asSeller: false, byPhone: false, id: 'aung@example.com', password: 'demo123');
    final sel = s.seller('s1')!;
    final (_, err) = s.placeOrder(s: sel, pickup: false, city: 'Yangon', address: 'x', phone: '09450123456', method: PayMethod.kpay);
    expect(err, isNotNull);
    final o = s.order('SZ-1041')!;
    expect(s.updateProof(o, 'sample', '123999'), isNull);
    expect(o.txn, '123999');
  });

  test('selling is free until admin turns the fee on', () async {
    final s = await fresh();
    expect(s.feesOn, isFalse);
    final n = s.invoices.length;
    s.closeMonth();
    expect(s.invoices.length, n); // no new invoices while free
    s.setFeesOn(true);
    s.closeMonth();
    expect(s.feesOn, isTrue);
    s.setFeesOn(false);
    expect(s.sellers.any((x) => x.listingsPaused), isFalse);
  });

  test('banned items are blocked', () async {
    final s = await fresh();
    s.logIn(asSeller: true, byPhone: true, id: '09777111222', password: 'demo123');
    final p = Product(id: 'x', sellerId: 's1', nameMm: 'Beer', nameEn: 'Beer can', price: 1000, stock: 1, category: 'food', listed: s.today);
    expect(s.saveProduct(null, p), isNotNull);
  });

  testWidgets('app opens on the language picker, then the welcome screen', (tester) async {
    final s = await fresh();
    await tester.pumpWidget(ZaeelinkApp(state: s));
    expect(find.text('English'), findsOneWidget);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Shop'), findsOneWidget);
    expect(find.text('Sell on Zaeelink'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1)); // let the save timer finish
  });

  test('admin resets a password; user logs in with it and changes it', () async {
    final s = await fresh();
    final (pw, err) = await s.adminResetPassword('09 777 111 222');
    expect(err, isNull);
    expect(pw, hasLength(6));
    s.chooseRole(Role.seller);
    expect(s.logIn(asSeller: true, byPhone: true, id: '09777111222', password: 'demo123'), isNotNull);
    expect(s.logIn(asSeller: true, byPhone: true, id: '09777111222', password: pw!), isNull);
    expect(await s.changePassword('wrong1', 'newpass1'), isNotNull);
    expect(await s.changePassword(pw, 'newpass1'), isNull);
    expect(s.logIn(asSeller: true, byPhone: true, id: '09777111222', password: 'newpass1'), isNull);
    final (byId, idErr) = await s.adminResetPassword('', uid: s.sellers.first.id);
    expect(idErr, isNull);
    expect(byId, hasLength(6));
    final (_, none) = await s.adminResetPassword('nobody@example.com');
    expect(none, isNotNull);
  });

  test('orders need a contact phone', () async {
    final s = await fresh();
    s.logIn(asSeller: false, byPhone: true, id: '09450123456', password: 'demo123');
    final (_, err) = s.placeOrder(s: s.seller('s1')!, pickup: true, city: 'Yangon', address: '', method: PayMethod.shop);
    expect(err, isNotNull);
    final (o, ok) = s.placeOrder(s: s.seller('s1')!, pickup: true, city: 'Yangon', address: '', phone: '09 260 111 222', method: PayMethod.shop);
    expect(ok, isNull);
    expect(o!.buyerPhone, '09 260 111 222');
  });

  test('Myanmar mobile numbers must match an operator range', () {
    for (final ok in [
      '09450123456',
      '09 777 111 222',
      '09250444818',
      '092012345',
      '09791234567',
      '09961234567',
      '09691234567',
      '0973123456',
      '+959450123456',
      '+6591234567',
    ]) {
      expect(validPhone(ok), isTrue, reason: ok);
    }
    for (final bad in ['09111111111', '0912345678', '09777777777', '0961234567', '0945012', '09501234567', '09931234567', '+0123']) {
      expect(validPhone(bad), isFalse, reason: bad);
    }
    expect(looksLikePhone('0912345678'), isTrue);
  });
}
