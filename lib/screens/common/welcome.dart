import 'package:material_ui/material_ui.dart';

import '../../app_state.dart';
import '../../l10n.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../../widgets/logo.dart';

class LanguagePicker extends StatelessWidget {
  const LanguagePicker({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return Scaffold(
      backgroundColor: Brand.green,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const Center(child: Logo(size: 84)),
              const SizedBox(height: 16),
              const Text(
                'Zaeelink',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800),
              ),
              const Text(
                'ယုံကြည်ရသော အွန်လိုင်းဈေး · Trusted online market',
                textAlign: TextAlign.center,
                style: TextStyle(color: Brand.gold, fontSize: 20),
              ),
              const Spacer(),
              const Text(
                'ဘာသာစကား ရွေးပါ · Choose language',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 14),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: Brand.gold, foregroundColor: Brand.ink),
                onPressed: () => s.setLang('mm'),
                child: const Text('မြန်မာ'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white70),
                ),
                onPressed: () => s.setLang('en'),
                child: const Text('English'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class Welcome extends StatefulWidget {
  const Welcome({super.key});
  @override
  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> {
  int logoTaps = 0; // real app: the Admin link shows after 5 taps on the logo

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    Widget choice(IconData icon, String title, String sub, Role r, Color c) => Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => s.chooseRole(r),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: c.withValues(alpha: .14),
                child: Icon(icon, color: c, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(sub, style: const TextStyle(color: Brand.muted)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                GestureDetector(onTap: () => setState(() => logoTaps++), child: const Logo(size: 48)),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Zaeelink',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Brand.green),
                  ),
                ),
                const LangButton(),
              ],
            ),
            const SizedBox(height: 24),
            Text(context.t('မြန်မာ့ online ဈေး', 'Myanmar\'s online market'), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, height: 1.25)),
            const SizedBox(height: 8),
            Text(
              context.t(
                'ယုံကြည်ရသော ရောင်းသူများထံမှ ဝယ်ပါ။ ငွေကို ရောင်းသူထံ KBZPay / WavePay ဖြင့် တိုက်ရိုက်ပေးပါ။',
                'Buy from verified sellers. Pay them directly with KBZPay or WavePay.',
              ),
              style: const TextStyle(color: Brand.muted, fontSize: 15, height: 1.4),
            ),
            const SizedBox(height: 24),
            choice(
              Icons.shopping_bag_outlined,
              context.t('ဈေးဝယ်မည်', 'Shop'),
              context.t('ပစ္စည်းရှာ၊ ဝယ်၊ အော်ဒါ စောင့်ကြည့်', 'Browse, buy and track orders'),
              Role.buyer,
              Brand.green,
            ),
            choice(
              Icons.storefront_outlined,
              context.t('Zaeelink တွင် ရောင်းမည်', 'Sell on Zaeelink'),
              context.t('ဆိုင်ဖွင့်၊ ပစ္စည်းတင်၊ ငွေကို ကိုယ့် wallet ထဲ တိုက်ရိုက်ရ', 'Open a shop, list products, get paid into your own wallet'),
              Role.seller,
              const Color(0xFFB07A00),
            ),
            const SizedBox(height: 8),
            Banner2(
              context.t(
                'Zaeelink သည် ငွေကို မကိုင်ပါ။ ဝယ်သူက ရောင်းသူထံ တိုက်ရိုက် ပေးချေပါသည်။',
                'Zaeelink never holds your money. Buyers pay sellers directly.',
              ),
              tone: Tone.ok,
            ),
            const SizedBox(height: 16),
            if (!s.live || logoTaps >= 5)
              Center(
                child: TextButton.icon(
                  onPressed: () => s.chooseRole(Role.admin),
                  icon: const Icon(Icons.admin_panel_settings_outlined, size: 18),
                  label: Text(s.live ? context.t('အက်ဒမင်', 'Admin') : context.t('အက်ဒမင် (demo)', 'Admin (demo)')),
                ),
              ),
            if (!s.live)
              Center(
                child: TextButton(
                  onPressed: () async {
                    if (await confirm(
                      context,
                      title: context.t('Demo ကို အစမှ ပြန်စမည်လား', 'Reset the demo?'),
                      body: context.t('စမ်းထားသည်များ ပျက်ပြီး sample data ပြန်ထည့်ပါမည်။', 'Your test changes are cleared and the sample data comes back.'),
                      ok: context.t('ပြန်စမည်', 'Reset'),
                    )) {
                      s.resetDemo();
                    }
                  },
                  child: Text(context.t('Demo ပြန်စရန်', 'Reset demo'), style: const TextStyle(color: Brand.muted)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
