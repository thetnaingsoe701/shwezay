import 'package:material_ui/material_ui.dart';

import '../../app_state.dart';
import '../../data/models.dart';
import '../../l10n.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../common/legal.dart';
import 'seller_shell.dart';

/// Sends a seller to verification, waiting, blocked, or the shop.
class SellerGate extends StatelessWidget {
  const SellerGate({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).myShop!;
    return switch (s.status) {
      SellerStatus.draft => const ApplyPage(),
      SellerStatus.pending || SellerStatus.rejected => const ReviewPage(),
      SellerStatus.approved => const SellerShell(),
      _ => const _Blocked(),
    };
  }
}

class ApplyPage extends StatefulWidget {
  const ApplyPage({super.key});
  @override
  State<ApplyPage> createState() => _ApplyPageState();
}

class _ApplyPageState extends State<ApplyPage> {
  late String city;
  final phone = TextEditingController();
  final kpay = TextEditingController();
  final kpayName = TextEditingController();
  final wave = TextEditingController();
  final waveName = TextEditingController();
  String? kpayQr;
  bool cod = true;
  bool agree = false;
  final docs = <String, String?>{};

  @override
  void initState() {
    super.initState();
    final s = AppScope.read(context).myShop!;
    city = AppScope.read(context).allCities.contains(s.city) ? s.city : 'Yangon';
    phone.text = s.phone;
    kpayName.text = s.owner;
    waveName.text = s.owner;
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final s = st.myShop!;
    Widget doc(String k, String label) => Expanded(
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: InkWell(
              onTap: () async {
                final x = await pickPhoto(context);
                if (x != null) setState(() => docs[k] = x);
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Brand.line),
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.white,
                ),
                clipBehavior: Clip.antiAlias,
                child: docs[k] != null
                    ? Img64(docs[k]!)
                    : Icon(k == 'selfie' ? Icons.face_retouching_natural : Icons.badge_outlined, color: Brand.muted, size: 32),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(context.t('ရောင်းသူ စစ်ဆေးမှု', 'Seller verification')),
        actions: [
          TextButton(onPressed: st.logOut, child: Text(context.t('ထွက်မည်', 'Log out'))),
          const LangButton(),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Banner2(
            context.t(
              'ဝယ်သူများ ယုံကြည်စေရန် ရောင်းသူတိုင်းကို စစ်ဆေးပါသည်။ အတည်ပြုပြီးမှ ပစ္စည်းတင်နိုင်ပါမည်။',
              'Every seller is checked so buyers can trust them. You can list products after approval.',
            ),
          ),
          Text(s.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          Text([s.phone, s.email].where((x) => x.isNotEmpty).join(' · '), style: const TextStyle(color: Brand.muted)),
          StepTitle(1, context.t('ဆိုင် အချက်အလက်', 'Shop details')),
          DropdownButtonFormField<String>(
            initialValue: city,
            decoration: InputDecoration(labelText: context.t('ဆိုင်ရှိရာမြို့', 'Shop city')),
            items: [for (final c in AppScope.of(context).allCities) DropdownMenuItem(value: c, child: Text(context.city(c)))],
            onChanged: (v) => setState(() => city = v!),
          ),
          const SizedBox(height: 12),
          Field(context.t('ဆက်သွယ်ရန် ဖုန်း (ဝယ်သူများ မြင်ရမည်)', 'Contact phone (buyers see this)'), phone, keyboard: TextInputType.phone, hint: '09 ...'),
          StepTitle(2, context.t('မှတ်ပုံတင် နှင့် selfie', 'NRC and selfie')),
          Row(
            children: [
              doc('nrcf', context.t('မှတ်ပုံတင် အရှေ့', 'NRC front')),
              const SizedBox(width: 8),
              doc('nrcb', context.t('မှတ်ပုံတင် အနောက်', 'NRC back')),
              const SizedBox(width: 8),
              doc('selfie', context.t('မှတ်ပုံတင်ကိုင် selfie', 'Selfie with NRC')),
            ],
          ),
          StepTitle(3, context.t('ငွေလက်ခံမည့် wallet', 'Where buyers pay you')),
          Section(
            title: 'KBZPay',
            children: [
              Field(context.t('KPay ဖုန်းနံပါတ်', 'KPay phone number'), kpay, keyboard: TextInputType.phone, hint: '09 ...'),
              Field(context.t('အကောင့်အမည်', 'Account name'), kpayName),
              OutlinedButton.icon(
                onPressed: () async {
                  final x = await pickPhoto(context);
                  if (x != null) setState(() => kpayQr = x);
                },
                icon: Icon(kpayQr == null ? Icons.qr_code_2_rounded : Icons.check_circle, color: kpayQr == null ? null : Brand.green),
                label: Text(kpayQr == null ? context.t('KPay QR ပုံ (မထည့်လည်းရ)', 'KPay QR image (optional)') : context.t('QR ပြောင်းရန်', 'Change QR')),
              ),
            ],
          ),
          Section(
            title: 'WavePay',
            children: [
              Field(context.t('WavePay ဖုန်းနံပါတ်', 'WavePay phone number'), wave, keyboard: TextInputType.phone, hint: '09 ...'),
              Field(context.t('အကောင့်အမည်', 'Account name'), waveName),
            ],
          ),
          Text(
            context.t('AYA Pay နှင့် CB Pay ကို နောက်မှ ဆိုင် > Wallet များ တွင် ထည့်နိုင်သည်။', 'You can add AYA Pay and CB Pay later in Shop > Wallets.'),
            style: const TextStyle(color: Brand.muted, fontSize: 12),
          ),
          const SizedBox(height: 8),
          Tick(cod, (v) => setState(() => cod = v), context.t('COD (ပစ္စည်းရောက်ငွေချေ) လက်ခံသည်', 'Accept cash on delivery')),
          Tick(
            agree,
            (v) => setState(() => agree = v),
            context.t(
              'ရောင်းသူ စည်းကမ်းချက်များကို သဘောတူသည် (ပစ္စည်းတစ်ခု 100 ကျပ် လကုန် ငွေတောင်းခံလွှာ၊ တားမြစ်ပစ္စည်း မရောင်း၊ ပြန်အမ်းငွေ စည်းကမ်း၊ ဝယ်သူ အချက်အလက် ကာကွယ်ရန်)။',
              'I agree to the Seller terms (100 MMK per listed product by monthly invoice, no banned items, refund rules, protecting buyer data).',
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TermsPage(tab: 2))),
              child: Text(context.t('ရောင်းသူ စည်းကမ်းချက်များ ဖတ်ရန်', 'Read the Seller terms')),
            ),
          ),
          const SizedBox(height: 4),
          Text(context.t('Demo: ပုံမတင်လည်း ပို့နိုင်သည်။', 'Demo: you can send without photos.'), style: const TextStyle(color: Brand.muted, fontSize: 13)),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () {
              final m = st.submitApplication(
                city: city,
                contactPhone: phone.text,
                kpay: kpay.text.trim(),
                kpayName: kpayName.text.trim(),
                kpayQr: kpayQr,
                wave: wave.text.trim(),
                waveName: waveName.text.trim(),
                cod: cod,
                agreed: agree,
                docs: docs,
              );
              if (okOr(context, m)) toast(context, context.t('ပို့ပြီး။ အက်ဒမင် က စစ်ဆေးပါမည်။', 'Sent. Admin will review it.'));
            },
            child: Text(context.t('စစ်ဆေးရန် ပို့မည်', 'Send for review')),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class ReviewPage extends StatelessWidget {
  const ReviewPage({super.key});
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final s = st.myShop!;
    final rejected = s.status == SellerStatus.rejected;
    return Scaffold(
      appBar: AppBar(title: Text(s.name), actions: const [LangButton()]),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 20),
          Icon(rejected ? Icons.error_outline_rounded : Icons.hourglass_top_rounded, size: 72, color: rejected ? Brand.red : const Color(0xFFB07A00)),
          const SizedBox(height: 16),
          Text(
            rejected ? context.t('အတည်မပြုနိုင်ပါ', 'Not approved') : context.t('စစ်ဆေးဆဲ', 'Under review'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Text(
            rejected
                ? (s.rejectReason ?? '')
                : context.t(
                    'အက်ဒမင် က မှတ်ပုံတင်၊ selfie နှင့် wallet အမည်ကို စစ်ပြီး ၁–၂ ရက်အတွင်း ဖုန်းဆက်ပါမည်။',
                    'Admin will check your NRC, selfie and wallet name, and call you within 1 to 2 days.',
                  ),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Brand.muted, height: 1.5),
          ),
          const SizedBox(height: 24),
          if (rejected) FilledButton(onPressed: st.reapply, child: Text(context.t('ပြင်ပြီး ပြန်ပို့မည်', 'Fix and send again'))),
          if (!rejected)
            Banner2(context.t('Demo: Welcome → အက်ဒမင် (demo) တွင် အတည်ပြုကြည့်ပါ။', 'Demo: approve it from Welcome → Admin (demo).'), tone: Tone.warn),
          TextButton(onPressed: () => st.chooseRole(null), child: Text(context.t('ပင်မ စာမျက်နှာ', 'Back to start'))),
          TextButton(onPressed: st.logOut, child: Text(context.t('ထွက်မည်', 'Log out'))),
        ],
      ),
    );
  }
}

class _Blocked extends StatelessWidget {
  const _Blocked();
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Zaeelink'), actions: const [LangButton()]),
      body: EmptyState(
        Icons.block_rounded,
        context.t('ဤရောင်းသူအကောင့်ကို ခေတ္တပိတ်ထားသည်။ Zaeelink ကို ဆက်သွယ်ပါ။', 'This seller account is suspended. Please contact Zaeelink.'),
        action: FilledButton(onPressed: st.logOut, child: Text(context.t('ထွက်မည်', 'Log out'))),
      ),
    );
  }
}
