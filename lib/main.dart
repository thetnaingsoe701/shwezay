import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'app_state.dart';
import 'data/cloud.dart';
import 'data/models.dart';
import 'screens/admin/admin_shell.dart';
import 'screens/buyer/buyer_shell.dart';
import 'screens/common/auth.dart';
import 'screens/common/welcome.dart';
import 'screens/seller/seller_gate.dart';
import 'theme.dart';
import 'screens/common/password.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase reads android/app/google-services.json. The web preview stays in demo mode.
  if (!kIsWeb) {
    try {
      await Firebase.initializeApp();
      Cloud.enabled = true;
    } catch (e) {
      debugPrint('Firebase not ready: $e');
    }
  }
  final state = await AppState.load();
  runApp(ZaeelinkApp(state: state));
}

class ZaeelinkApp extends StatelessWidget {
  final AppState state;
  const ZaeelinkApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) => AppScope(
    state: state,
    child: MaterialApp(
      title: 'Zaeelink',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      // Myanmar script needs a little more size than Latin to read clearly.
      builder: (context, child) {
        if (AppScope.of(context).lang != 'mm') return child!;
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(textScaler: TextScaler.linear(mq.textScaler.scale(1) * 1.12)),
          child: child!,
        );
      },
      home: const Root(),
    ),
  );
}

/// Picks the first screen from who is using the app and whether they are signed in.
class Root extends StatelessWidget {
  const Root({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    if (!s.langChosen) return const LanguagePicker();
    final signedIn = (s.role == Role.buyer && s.me != null) || (s.role == Role.seller && s.myShop != null);
    if (s.mustChangePw && signedIn) return const ChangePasswordPage(forced: true);
    return switch (s.role) {
      null => const Welcome(),
      Role.buyer => s.me == null ? const AuthScreen(asSeller: false) : const BuyerShell(),
      Role.seller => s.myShop == null || s.myShop!.status == SellerStatus.deleted ? const AuthScreen(asSeller: true) : const SellerGate(),
      Role.admin => s.adminIn ? const AdminShell() : const AdminLogin(),
    };
  }
}
