import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shwezay/app_state.dart';
import 'package:shwezay/data/models.dart';
import 'package:shwezay/main.dart';

Future<AppState> fresh() async {
  SharedPreferences.setMockInitialValues({});
  return AppState.load();
}

void main() {
  test('delivery, COD and self-collection prices', () async {
    final s = await fresh();
    final hla = s.seller('s1')!;
    final ygn = s.quote(hla, 'Yangon', 2, PayMethod.cod, 24000)!;
    expect(ygn.ship, 3000); // 2,500 + 500 extra item
    expect(ygn.cod, 1000);
    expect(s.payMethods(hla, 'Mandalay', pickup: false), isNot(contains(PayMethod.cod)));
    expect(s.payMethods(hla, 'Yangon', pickup: true), contains(PayMethod.shop));
    final bago = s.seller('s3')!;
    expect(s.quote(bago, 'Bago', 1, PayMethod.cod, 30000)!.cod, 600); // 2% rounded up to 50
  });

  test('buyer places a pickup order and seller hands over with the code', () async {
    final s = await fresh();
    expect(s.logIn(asSeller: false, byPhone: true, id: '၀၉ ၄၅၀ ၁၂၃ ၄၅၆', code: '123456'), isNull);
    final (o, err) = s.placeOrder(s: s.seller('s1')!, pickup: true, city: 'Yangon', address: '', method: PayMethod.shop);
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
    final (_, err) = s.placeOrder(s: sel, pickup: false, city: 'Yangon', address: 'x', method: PayMethod.kpay);
    expect(err, isNotNull);
    final o = s.order('SZ-1041')!;
    expect(s.updateProof(o, 'sample', '123999'), isNull);
    expect(o.txn, '123999');
  });

  test('banned items are blocked', () async {
    final s = await fresh();
    s.logIn(asSeller: true, byPhone: true, id: '09777111222', code: '123456');
    final p = Product(id: 'x', sellerId: 's1', nameMm: 'Beer', nameEn: 'Beer can', price: 1000, stock: 1, category: 'food', listed: s.today);
    expect(s.saveProduct(null, p), isNotNull);
  });

  testWidgets('app opens on the language picker, then the welcome screen', (tester) async {
    final s = await fresh();
    await tester.pumpWidget(ShweZayApp(state: s));
    expect(find.text('English'), findsOneWidget);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Shop'), findsOneWidget);
    expect(find.text('Sell on ShweZay'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1)); // let the save timer finish
  });
}
