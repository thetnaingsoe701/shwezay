import 'package:material_ui/material_ui.dart';

import '../../app_state.dart';
import '../../l10n.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import 'checkout.dart';
import 'product.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final bySeller = <String, List<int>>{};
    for (var i = 0; i < s.cart.length; i++) {
      final p = s.product(s.cart[i].productId);
      if (s.visible(p)) (bySeller[p!.sellerId] ??= []).add(i);
    }
    return Scaffold(
      appBar: AppBar(title: Text(context.t('ဈေးခြင်း', 'Cart')), actions: const [LangButton()]),
      body: bySeller.isEmpty
          ? EmptyState(
              Icons.shopping_cart_outlined,
              context.t('ဈေးခြင်း ဗလာဖြစ်နေသည်။', 'Your cart is empty.'),
              action: FilledButton(onPressed: () => HomeTab.of(context)?.call(), child: Text(context.t('ဈေးဝယ်ရန်', 'Start shopping'))),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Banner2(context.t('ရောင်းသူ တစ်ဦးချင်းစီကို သီးခြား ပေးချေရပါမည်။', 'Each seller is paid separately, straight to their own wallet.')),
                for (final e in bySeller.entries)
                  Builder(
                    builder: (context) {
                      final sel = s.seller(e.key)!;
                      final sub = e.value.fold(0, (a, i) => a + s.unitPrice(s.cart[i]) * s.cart[i].qty);
                      return Section(
                        title: sellerName(context, sel),
                        trailing: verifiedIcon,
                        children: [
                          for (final i in e.value)
                            Builder(
                              builder: (context) {
                                final c = s.cart[i];
                                final p = s.product(c.productId)!;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Row(
                                    children: [
                                      SizedBox(width: 64, height: 64, child: ProductImage(p)),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              productName(context, p),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontWeight: FontWeight.w600),
                                            ),
                                            if (c.variant.isNotEmpty) Text(c.variant, style: const TextStyle(color: Brand.muted, fontSize: 13)),
                                            Text(
                                              ks(context, s.unitPrice(c)),
                                              style: const TextStyle(color: Brand.green, fontWeight: FontWeight.w700),
                                            ),
                                          ],
                                        ),
                                      ),
                                      QtyStepper(qty: c.qty, onChanged: (v) => s.changeCartQty(c, v - c.qty)),
                                    ],
                                  ),
                                );
                              },
                            ),
                          const Divider(),
                          KV(context.t('ပစ္စည်းဖိုး', 'Subtotal'), ks(context, sub), bold: true),
                          const SizedBox(height: 8),
                          FilledButton(
                            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CheckoutPage(sel.id))),
                            child: Text(context.t('ဒီရောင်းသူနှင့် ငွေချေမည်', 'Check out with this seller')),
                          ),
                        ],
                      );
                    },
                  ),
              ],
            ),
    );
  }
}
