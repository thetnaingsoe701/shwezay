import 'package:material_ui/material_ui.dart';

import '../../app_state.dart';
import '../../l10n.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../common/legal.dart';
import '../common/password.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final name = TextEditingController();
  late final address = TextEditingController();
  late final kpay = TextEditingController();
  late final wave = TextEditingController();
  String city = 'Yangon';

  @override
  void initState() {
    super.initState();
    final b = AppScope.read(context).me!;
    name.text = b.name;
    address.text = b.address;
    kpay.text = b.refundKpay;
    wave.text = b.refundWave;
    city = AppScope.read(context).allCities.contains(b.city) ? b.city : 'Yangon';
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final b = s.me;
    if (b == null) return const SizedBox.shrink();
    Widget qrRow(bool isKpay, String? img, String label) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          if (img != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Img64(img, width: 60, height: 60, fit: BoxFit.contain),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () async {
                final x = await pickPhoto(context);
                if (x != null) {
                  s.setRefundQr(isKpay, x);
                  if (context.mounted) toast(context, context.t('QR တင်ပြီး', 'QR uploaded'));
                }
              },
              icon: const Icon(Icons.qr_code_2_rounded),
              label: Text(img == null ? context.t('$label QR ပုံ တင်ရန်', 'Upload $label QR') : context.t('$label QR ပြောင်းရန်', 'Change $label QR')),
            ),
          ),
        ],
      ),
    );
    Widget link(IconData i, String t, VoidCallback f, {Color? c}) => ListTile(
      leading: Icon(i, color: c),
      title: Text(t, style: TextStyle(color: c)),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: f,
    );
    return Scaffold(
      appBar: AppBar(title: Text(context.t('ကျွန်ုပ်', 'Me')), actions: const [LangButton()]),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(14),
              leading: CircleAvatar(
                radius: 26,
                backgroundColor: Brand.green,
                child: Text(
                  b.name.isEmpty ? '?' : b.name[0],
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                ),
              ),
              title: Text(b.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              subtitle: Text([b.phone, b.email].where((x) => x.isNotEmpty).join(' · ')),
            ),
          ),
          Section(
            title: context.t('ကိုယ်ရေးအချက်အလက်', 'My details'),
            children: [
              Field(context.t('အမည်', 'Name'), name),
              DropdownButtonFormField<String>(
                initialValue: city,
                decoration: InputDecoration(labelText: context.t('မြို့', 'City')),
                items: [for (final c in AppScope.of(context).allCities) DropdownMenuItem(value: c, child: Text(context.city(c)))],
                onChanged: (v) => setState(() => city = v!),
              ),
              const SizedBox(height: 12),
              Field(context.t('ပို့ရမည့်လိပ်စာ', 'Delivery address'), address, maxLines: 2),
              FilledButton(
                onPressed: () {
                  if (name.text.trim().isEmpty) return toast(context, context.t('အမည် ထည့်ပါ', 'Enter your name'));
                  s.saveBuyerProfile(name: name.text.trim(), address: address.text.trim(), city: city);
                  toast(context, context.t('သိမ်းပြီး', 'Saved'));
                },
                child: Text(context.t('သိမ်းမည်', 'Save')),
              ),
            ],
          ),
          Section(
            title: context.t('ငွေပြန်အမ်းရန် ကျွန်ုပ်၏ wallet', 'My wallet for refunds'),
            children: [
              Text(
                context.t(
                  'အော်ဒါ ပယ်ဖျက်ပါက ရောင်းသူက ဒီနံပါတ် သို့မဟုတ် QR သို့ ငွေပြန်လွှဲနိုင်ရန် (မထည့်လည်းရ)။',
                  'So a seller can send money back to this number or QR if an order is cancelled (optional).',
                ),
                style: const TextStyle(color: Brand.muted),
              ),
              const SizedBox(height: 12),
              Field(context.t('KPay ဖုန်းနံပါတ်', 'KPay number'), kpay, keyboard: TextInputType.phone, hint: '09 ...'),
              qrRow(true, b.refundKpayQr, 'KPay'),
              Field(context.t('WavePay ဖုန်းနံပါတ်', 'WavePay number'), wave, keyboard: TextInputType.phone, hint: '09 ...'),
              qrRow(false, b.refundWaveQr, 'WavePay'),
              FilledButton(
                onPressed: () {
                  if (okOr(context, s.saveRefundWallets(kpay.text.trim(), wave.text.trim()))) toast(context, context.t('သိမ်းပြီး', 'Saved'));
                },
                child: Text(context.t('Wallet နံပါတ် သိမ်းမည်', 'Save wallet numbers')),
              ),
            ],
          ),
          Card(
            color: Brand.goldLight,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(context.t('Zaeelink တွင် ရောင်းချမည်', 'Sell on Zaeelink'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text(
                    context.t(
                      'ရောင်းသူအကောင့်ကို သီးခြားဖွင့်ရပြီး မှတ်ပုံတင် စစ်ဆေးပါသည်။ လက်ရှိတွင် ရောင်းချခြင်း အခမဲ့။',
                      'Seller accounts are separate and need an NRC check. Selling is free for now.',
                    ),
                  ),
                  const SizedBox(height: 10),
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: Brand.gold, foregroundColor: Brand.ink),
                    onPressed: () => s.chooseRole(Role.seller),
                    child: Text(context.t('ရောင်းသူ အကောင့်သို့', 'Go to seller account')),
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: Column(
              children: [
                link(Icons.menu_book_outlined, context.t('အသုံးပြုနည်း', 'How to use'), () => showGuide(context, Role.buyer)),
                link(
                  Icons.help_outline_rounded,
                  context.t('အကူအညီ', 'Help'),
                  () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpPage())),
                ),
                link(
                  Icons.privacy_tip_outlined,
                  context.t('ကိုယ်ရေးအချက်အလက် မူဝါဒ', 'Privacy policy'),
                  () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyPage())),
                ),
                link(
                  Icons.gavel_outlined,
                  context.t('စည်းကမ်းချက်များ', 'Terms and conditions'),
                  () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TermsPage())),
                ),
                link(Icons.swap_horiz_rounded, context.t('ဝယ်သူ/ရောင်းသူ ပြောင်းရန်', 'Switch buyer / seller'), () => s.chooseRole(null)),
                link(
                  Icons.lock_outline_rounded,
                  context.t('စကားဝှက် ပြောင်းရန်', 'Change password'),
                  () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChangePasswordPage())),
                ),
                link(Icons.logout_rounded, context.t('ထွက်မည်', 'Log out'), s.logOut),
                link(Icons.delete_forever_outlined, context.t('အကောင့်ဖျက်မည်', 'Delete my account'), () async {
                  if (await confirm(
                    context,
                    title: context.t('အကောင့်ဖျက်မည်လား', 'Delete your account?'),
                    body: context.t(
                      'အမည်၊ ဖုန်း၊ လိပ်စာ ဖျက်ပါမည်။ မပြီးသေးသော အော်ဒါများ ပယ်ဖျက်ပါမည်။ ပြီးဆုံးသော အော်ဒါ မှတ်တမ်းကို ၁ နှစ် သိမ်းထားပါမည် (နမူနာ စည်းကမ်း)။',
                      'Your name, phone and address are deleted. Open orders are cancelled. Completed order records are kept 1 year (sample rule).',
                    ),
                    ok: context.t('ဖျက်မည်', 'Delete'),
                    danger: true,
                  )) {
                    s.deleteBuyerAccount();
                  }
                }, c: Brand.red),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
