import 'package:material_ui/material_ui.dart';

import '../../app_state.dart';
import '../../l10n.dart';
import '../common/legal.dart';
import '../../widgets/common.dart';
import 'cart.dart';
import 'category_page.dart';
import 'home.dart';
import 'orders.dart';
import 'profile.dart';

class BuyerShell extends StatefulWidget {
  const BuyerShell({super.key});
  @override
  State<BuyerShell> createState() => _BuyerShellState();
}

class _BuyerShellState extends State<BuyerShell> {
  int tab = 0;

  @override
  void initState() {
    super.initState();
    guideOnce(context, Role.buyer);
  }

  void go(int i) => setState(() => tab = i);

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final cart = s.cartCount;
    return HomeTab(
      goHome: () => go(0),
      child: Scaffold(
        body: IndexedStack(
          index: tab,
          children: [
            BuyerHome(openCart: () => go(2)),
            CategoryPage(openHome: () => go(0)),
            const CartPage(),
            const MyOrdersPage(),
            const ProfilePage(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: go,
          destinations: [
            NavigationDestination(icon: const Icon(Icons.storefront_outlined), selectedIcon: const Icon(Icons.storefront), label: context.t('ပင်မ', 'Home')),
            NavigationDestination(
              icon: const Icon(Icons.grid_view_outlined),
              selectedIcon: const Icon(Icons.grid_view_rounded),
              label: context.t('အမျိုးအစား', 'Category'),
            ),
            NavigationDestination(
              icon: Badge(isLabelVisible: cart > 0, label: Text('$cart'), child: const Icon(Icons.shopping_cart_outlined)),
              selectedIcon: Badge(isLabelVisible: cart > 0, label: Text('$cart'), child: const Icon(Icons.shopping_cart)),
              label: context.t('ခြင်း', 'Cart'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.receipt_long_outlined),
              selectedIcon: const Icon(Icons.receipt_long),
              label: context.t('အော်ဒါ', 'Orders'),
            ),
            NavigationDestination(icon: const Icon(Icons.person_outline), selectedIcon: const Icon(Icons.person), label: context.t('ကျွန်ုပ်', 'Me')),
          ],
        ),
      ),
    );
  }
}
