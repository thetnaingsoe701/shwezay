import 'package:material_ui/material_ui.dart';

import '../../app_state.dart';
import '../../data/models.dart';
import '../../l10n.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../common/legal.dart';
import 'delivery_settings.dart';
import '../common/password.dart';

class ShopSettings extends StatelessWidget {
  const ShopSettings({super.key});
  @override
  Widget build(BuildContext context) {
    final fees = AppScope.of(context).feesOn;
    return DefaultTabController(
      length: fees ? 5 : 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.t('ဆိုင်', 'My shop')),
          actions: const [LangButton()],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: context.t('ဆိုင်', 'Shop info')),
              Tab(text: context.t('ပို့ခ', 'Delivery')),
              Tab(text: context.t('ငွေလက်ခံ', 'Wallets')),
              const Tab(text: 'Viber / FB'),
              if (fees) Tab(text: context.t('ကြေး စာရင်း', 'Fees')),
            ],
          ),
        ),
        body: TabBarView(children: [const _InfoTab(), const DeliveryTab(), const _WalletsTab(), const _ContactTab(), if (fees) const _FeesTab()]),
      ),
    );
  }
}

class _InfoTab extends StatefulWidget {
  const _InfoTab();
  @override
  State<_InfoTab> createState() => _InfoTabState();
}

class _InfoTabState extends State<_InfoTab> {
  late final Seller s = AppScope.read(context).myShop!;
  late final name = TextEditingController(text: s.name);
  late final nameMm = TextEditingController(text: s.nameMm);
  late bool pickup = s.pickup;
  late final pAddr = TextEditingController(text: s.pickupAddress);
  late final pHours = TextEditingController(text: s.pickupHours);
  late final pNote = TextEditingController(text: s.pickupNote);

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    Widget link(IconData i, String t, VoidCallback f, {Color? c}) => ListTile(
      leading: Icon(i, color: c),
      title: Text(t, style: TextStyle(color: c)),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: f,
    );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Section(
          title: context.t('ဆိုင်အမည်', 'Shop name'),
          children: [
            Field('English', name),
            Field('မြန်မာ', nameMm),
            FilledButton(
              onPressed: () {
                if (name.text.trim().isEmpty) return toast(context, context.t('ဆိုင်အမည် ထည့်ပါ', 'Enter your shop name'));
                st.saveShopInfo(name: name.text.trim(), nameMm: nameMm.text.trim());
                toast(context, context.t('သိမ်းပြီး', 'Saved'));
              },
              child: Text(context.t('သိမ်းမည်', 'Save')),
            ),
          ],
        ),
        Section(
          title: context.t('ကိုယ်တိုင်လာယူခြင်း', 'Self-collection'),
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: pickup,
              onChanged: (v) => setState(() => pickup = v),
              title: Text(context.t('ဝယ်သူများ ဆိုင်တွင် ကိုယ်တိုင်လာယူခွင့်ပြုသည် (ပို့ခ မရှိ)', 'Let buyers collect from my shop (no delivery fee)')),
            ),
            if (pickup) ...[
              Field(context.t('လာယူရမည့်လိပ်စာ', 'Pickup address'), pAddr, maxLines: 2),
              Field(context.t('ဖွင့်ချိန်', 'Opening hours'), pHours, hint: 'Mon–Sat 9:00–18:00'),
              Field(context.t('မှတ်ချက် (မထည့်လည်းရ)', 'Note (optional)'), pNote),
            ],
            FilledButton(
              onPressed: () {
                if (okOr(context, st.savePickup(on: pickup, address: pAddr.text, hours: pHours.text, note: pNote.text)))
                  toast(context, context.t('သိမ်းပြီး', 'Saved'));
              },
              child: Text(context.t('သိမ်းမည်', 'Save')),
            ),
          ],
        ),
        Card(
          child: Column(
            children: [
              link(Icons.menu_book_outlined, context.t('အသုံးပြုနည်း', 'How to use'), () => showGuide(context, Role.seller)),
              link(Icons.help_outline_rounded, context.t('အကူအညီ', 'Help'), () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpPage()))),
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
              link(Icons.swap_horiz_rounded, context.t('ဝယ်သူ/ရောင်းသူ ပြောင်းရန်', 'Switch buyer / seller'), () => st.chooseRole(null)),
              link(
                Icons.lock_outline_rounded,
                context.t('စကားဝှက် ပြောင်းရန်', 'Change password'),
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChangePasswordPage())),
              ),
              link(Icons.logout_rounded, context.t('ထွက်မည်', 'Log out'), st.logOut),
              link(Icons.delete_forever_outlined, context.t('ရောင်းသူအကောင့် ဖျက်မည်', 'Delete seller account'), () async {
                if (await confirm(
                  context,
                  title: context.t('ရောင်းသူအကောင့် ဖျက်မည်လား', 'Delete seller account?'),
                  body: context.t(
                    'ပစ္စည်းအားလုံး ဖယ်ရှားမည်။ မပေးရသေးသော ငွေတောင်းခံလွှာ ကို ဆက်ပေးရမည်။',
                    'All your products are removed. Unpaid invoices still need to be paid.',
                  ),
                  ok: context.t('ဖျက်မည်', 'Delete'),
                  danger: true,
                )) {
                  st.deleteSellerAccount();
                }
              }, c: Brand.red),
            ],
          ),
        ),
      ],
    );
  }
}

class _WalletsTab extends StatelessWidget {
  const _WalletsTab();
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Banner2(
        context.t(
          'ဝယ်သူများ ဒီ wallet များသို့ တိုက်ရိုက်ပေးပါမည်။ နံပါတ် နှင့် အမည် မှန်ကန်ပါစေ။',
          'Buyers pay straight into these wallets. Make sure the number and name are correct.',
        ),
      ),
      for (final k in walletKinds) _WalletCard(k, walletNames[k]!),
    ],
  );
}

class _WalletCard extends StatefulWidget {
  final String kind, label;
  const _WalletCard(this.kind, this.label);
  @override
  State<_WalletCard> createState() => _WalletCardState();
}

class _WalletCardState extends State<_WalletCard> {
  final phone = TextEditingController();
  final name = TextEditingController();

  @override
  void initState() {
    super.initState();
    final s = AppScope.read(context).myShop!;
    final w = s.wallet(widget.kind);
    phone.text = w?.phone ?? '';
    name.text = w?.name ?? s.owner;
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final s = st.myShop!;
    final w = s.wallet(widget.kind);
    return Section(
      title: widget.label,
      trailing: Tag(w != null ? context.t('ဖွင့်ထား', 'On') : context.t('ပိတ်ထား', 'Off'), colour: w != null ? Brand.green : Brand.muted),
      children: [
        Field(context.t('Wallet ဖုန်းနံပါတ်', 'Wallet phone number'), phone, keyboard: TextInputType.phone, hint: '09 ...'),
        Field(context.t('အကောင့်အမည် (wallet တွင် ပေါ်သည့်အတိုင်း)', 'Account name (as shown in the wallet)'), name),
        Row(
          children: [
            if (w?.qr != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Img64(w!.qr!, width: 72, height: 72, fit: BoxFit.contain),
              )
            else if (w?.sample ?? false)
              SampleQr(s.id + widget.kind, size: 56)
            else
              Text(context.t('QR မရှိ', 'No QR'), style: const TextStyle(color: Brand.muted)),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () async {
                  final x = await pickPhoto(context);
                  if (x != null) {
                    st.setWalletQr(widget.kind, x);
                    if (context.mounted) toast(context, context.t('QR တင်ပြီး', 'QR uploaded'));
                  }
                },
                icon: const Icon(Icons.qr_code_2_rounded),
                label: Text(context.t('QR ပုံ တင်ရန်', 'Upload QR')),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          context.t('QR ကို ${widget.label} app ထဲက "Receive / My QR" မှ screenshot ယူပါ။', 'Get the QR from "Receive / My QR" in your ${widget.label} app.'),
          style: const TextStyle(color: Brand.muted, fontSize: 12),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: () {
                  if (okOr(context, st.saveWallet(widget.kind, phone.text, name.text))) toast(context, context.t('Wallet သိမ်းပြီး', 'Wallet saved'));
                },
                child: Text(context.t('သိမ်းမည်', 'Save')),
              ),
            ),
            if (w != null) ...[
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    if (okOr(context, st.turnOffWallet(widget.kind))) toast(context, context.t('ပိတ်ပြီး', 'Turned off'));
                  },
                  child: Text(context.t('ပိတ်မည်', 'Turn off')),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _ContactTab extends StatefulWidget {
  const _ContactTab();
  @override
  State<_ContactTab> createState() => _ContactTabState();
}

class _ContactTabState extends State<_ContactTab> {
  late final Seller s = AppScope.read(context).myShop!;
  late final viber = TextEditingController(text: s.viber);
  late final fb = TextEditingController(text: s.facebook);
  late bool showV = s.showViber;
  late bool showF = s.showFacebook;

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Section(
          title: context.t('Viber နှင့် Facebook', 'Viber and Facebook'),
          children: [
            Text(
              context.t(
                'ဝယ်သူများ မေးမြန်းနိုင်ရန် ဆိုင်စာမျက်နှာ နှင့် ပစ္စည်းစာမျက်နှာတွင် ပြပါမည်။',
                'Shown on your shop and product pages so buyers can ask questions.',
              ),
              style: const TextStyle(color: Brand.muted),
            ),
            const SizedBox(height: 12),
            Field(context.t('Viber ဖုန်းနံပါတ်', 'Viber number'), viber, keyboard: TextInputType.phone, hint: '09 ...'),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: showV,
              onChanged: (v) => setState(() => showV = v),
              title: Text(context.t('ဝယ်သူများကို ပြမည်', 'Show to buyers')),
            ),
            Field(context.t('Facebook page / profile link', 'Facebook page or profile link'), fb, hint: 'facebook.com/yourshop'),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: showF,
              onChanged: (v) => setState(() => showF = v),
              title: Text(context.t('ဝယ်သူများကို ပြမည်', 'Show to buyers')),
            ),
            Banner2(
              context.t(
                'ဝယ်သူများကို app ထဲတွင်သာ အော်ဒါ တင်ခိုင်းပါ (ဘောက်ချာ နှင့် တိုင်ကြားခွင့် ရရန်)။',
                'Ask buyers to order in the app, so they get a voucher and can report problems.',
              ),
              tone: Tone.warn,
            ),
            FilledButton(
              onPressed: () {
                if (okOr(context, st.saveContact(viber: viber.text.trim(), showViber: showV, fb: fb.text, showFb: showF)))
                  toast(context, context.t('သိမ်းပြီး', 'Saved'));
              },
              child: Text(context.t('သိမ်းမည်', 'Save')),
            ),
          ],
        ),
      ],
    );
  }
}

class _FeesTab extends StatelessWidget {
  const _FeesTab();
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final s = st.myShop!;
    final n = st.listedIn(s.id, st.month);
    final inv = st.invoices.where((i) => i.sellerId == s.id).toList().reversed.toList();
    Widget row(String month, int count, Widget status) => ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(monthName(month, context.mm), style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(context.t('ပစ္စည်း $count ခု × 100', '$count listings × 100')),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(ks(context, count * 100), style: const TextStyle(fontWeight: FontWeight.w800)),
          status,
        ],
      ),
    );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Banner2(
          context.t(
            'ကြေးကို app ထဲတွင် မပေးရပါ။ လကုန်တွင် Zaeelink က Viber/SMS ဖြင့် ငွေတောင်းခံလွှာ ပို့ပါမည်။',
            'Fees are never paid in the app. At month end Zaeelink sends your invoice by Viber or SMS.',
          ),
        ),
        Section(
          title: context.t('Listing ကြေး စာရင်း', 'Listing fee statement'),
          children: [
            if (!st.closedMonths.contains(st.month)) row(st.month, n, Tag(context.t('ရေတွက်ဆဲ', 'Running'), colour: Brand.blue)),
            for (final i in inv)
              row(i.month, i.count, Tag(i.paid ? context.t('ပေးပြီး', 'Paid') : context.t('မပေးရသေး', 'Unpaid'), colour: i.paid ? Brand.green : Brand.red)),
          ],
        ),
      ],
    );
  }
}
