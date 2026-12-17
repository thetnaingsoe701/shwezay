import 'package:material_ui/material_ui.dart';

import '../../app_state.dart';
import '../../l10n.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class _Doc extends StatelessWidget {
  final String title;
  final List<(String, List<String>)> parts;
  const _Doc(this.title, this.parts);
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: pageBar(context, title),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Banner2(context.t('Draft – ထုတ်ဝေမီ ပြန်စစ်ရန်', 'Draft – review before launch'), tone: Tone.warn),
          for (final (h, lines) in parts)
            Section(title: h, children: [
              for (final l in lines)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('•  ', style: TextStyle(color: Brand.green, fontWeight: FontWeight.w800)),
                    Expanded(child: Text(l, style: const TextStyle(height: 1.45))),
                  ]),
                ),
            ]),
        ]),
      );
}

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});
  @override
  Widget build(BuildContext context) => _Doc(context.t('ကိုယ်ရေးအချက်အလက် မူဝါဒ', 'Privacy policy'), [
        (context.t('ကောက်ယူသော အချက်အလက်', 'What we collect'), [
          context.t('အမည်၊ ဖုန်းနံပါတ် သို့မဟုတ် email၊ ပို့ရမည့်လိပ်စာ', 'Name, phone number or email, delivery address'),
          context.t('ရောင်းသူများ: မှတ်ပုံတင် ဓာတ်ပုံ၊ selfie၊ ငွေလက်ခံ wallet နံပါတ် နှင့် QR', 'Sellers: NRC photos, selfie, payment wallet numbers and QR'),
          context.t('Order များ နှင့် ငွေလွှဲ screenshot', 'Orders and payment screenshots'),
        ]),
        (context.t('အသုံးပြုပုံ', 'How we use it'), [
          context.t('ဝယ်သူ၏ အမည်၊ ဖုန်း၊ လိပ်စာကို ထို order ၏ ရောင်းသူထံသာ ပြသည်။', 'Your name, phone and address are shown only to the seller of your order, for delivery.'),
          context.t('ရောင်းသူ စစ်ဆေးရန် နှင့် လိမ်လည်မှု ကာကွယ်ရန်', 'To verify sellers and prevent fraud'),
        ]),
        (context.t('ငွေကြေး', 'Money'), [
          context.t('Zaeelink သည် ကတ်နံပါတ် သို့မဟုတ် wallet PIN ကို မတောင်းပါ။ ငွေကို မကိုင်ပါ။', 'Zaeelink never asks for card numbers or wallet PINs, and never holds money.'),
        ]),
        (context.t('ဖျက်ခြင်း', 'Deleting your data'), [
          context.t('Me > အကောင့်ဖျက်မည် ဖြင့် အချိန်မရွေး ဖျက်နိုင်သည်။ ပြီးဆုံးသော order မှတ်တမ်းကို ငြင်းခုံမှုအတွက် ၁ နှစ် သိမ်းထားပါမည် (sample rule)။',
              'Delete anytime from Me > Delete my account. Completed order records are kept 1 year for disputes (sample rule).'),
        ]),
        (context.t('ဆက်သွယ်ရန်', 'Contact'), ['support@shwezay.example · 09 000 000 000 (sample)']),
      ]);
}

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});
  @override
  Widget build(BuildContext context) => _Doc(context.t('စည်းကမ်းချက်များ', 'Terms of use'), [
        (context.t('Zaeelink ဆိုသည်မှာ', 'What Zaeelink is'), [
          context.t('Zaeelink သည် ရောင်းသူနှင့် ဝယ်သူကို ချိတ်ဆက်ပေးသော platform သာဖြစ်သည်။ ပစ္စည်းကို ရောင်းသူက ပိုင်ဆိုင်ပြီး ပို့ဆောင်သည်။', 'Zaeelink is a marketplace that connects sellers and buyers. Sellers own and deliver their goods.'),
        ]),
        (context.t('ငွေပေးချေခြင်း', 'Payments'), [
          context.t('ဝယ်သူသည် ရောင်းသူ၏ wallet သို့ တိုက်ရိုက်ပေးချေသည်။ Zaeelink သည် ငွေမကိုင်၊ ပြန်မအမ်းပေးပါ။ ငွေပြန်အမ်းခြင်းကို ရောင်းသူက ဆောင်ရွက်သည်။', 'Buyers pay the seller\'s wallet directly. Zaeelink holds no money and gives no refunds; refunds are between buyer and seller.'),
        ]),
        (context.t('ရောင်းသူ fee', 'Seller fees'), [
          context.t('ပစ္စည်းတစ်ခုတင်တိုင်း 100 ကျပ်၊ လကုန် invoice ဖြင့် app အပြင်ဘက်တွင် ပေးချေသည်။ ၇ ရက်အတွင်း မပေးပါက ပစ္စည်းအသစ်တင်ခွင့် ခေတ္တပိတ်မည် (sample rule)။',
              'Sellers pay 100 MMK per product listed, by monthly invoice paid outside the app. If unpaid after 7 days, new listings are paused (sample rule).'),
        ]),
        (context.t('တားမြစ်ပစ္စည်း', 'Banned items'), [
          context.t('ဆေးဝါး၊ အရက်၊ ဆေးလိပ်/vape၊ လက်နက်၊ လောင်းကစား၊ အတု/ခိုးယူထားသော ပစ္စည်း။', 'Medicines, alcohol, tobacco/vapes, weapons, gambling, fake or stolen goods.'),
          context.t('လိမ်လည်မှု သို့မဟုတ် တိုင်ကြားချက်များ ရှိပါက admin က ပစ္စည်းဖျောက်ခြင်း၊ အကောင့်ပိတ်ခြင်း ပြုလုပ်နိုင်သည်။', 'Admin may hide products or suspend accounts after fraud or reports.'),
        ]),
      ]);
}

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: pageBar(context, context.t('အကူအညီ', 'Help')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Section(title: context.t('ငွေပေးပြီး ပစ္စည်းမရလျှင်', 'Paid but nothing arrived?'), children: [
            Text(context.t('၁) Order ထဲမှ ရောင်းသူဖုန်းကို ဆက်ပါ။ ၂) Order ထဲရှိ "ပြဿနာ တိုင်ကြားရန်" နှိပ်ပါ။ ၃) Admin က ၂၄ နာရီအတွင်း စစ်ပြီး လိုအပ်ပါက ရောင်းသူကို ပိတ်ပါမည်။',
                '1) Call the seller from the order. 2) Tap "Report a problem" in the order. 3) Admin checks within 24 hours and suspends the seller if needed.')),
          ]),
          Section(title: context.t('Zaeelink ကို ဆက်သွယ်ရန်', 'Contact Zaeelink'), children: [Text('Viber / ${context.t('ဖုန်း', 'Phone')}: 09 000 000 000 (sample)')]),
          Section(title: context.t('Zaeelink က ဘယ်တော့မှ မတောင်းသည်များ', 'Zaeelink will never ask for'), children: [
            Text(context.t('Wallet PIN၊ OTP ကုဒ်၊ Zaeelink အမည်ဖြင့် ငွေလွှဲခိုင်းခြင်း။', 'Your wallet PIN, OTP codes, or money sent to "Zaeelink" for an order.')),
          ]),
        ]),
      );
}

/// "How to use" sheet. Shown once after the first login, and from the menu.
Future<void> showGuide(BuildContext context, Role role) {
  final steps = switch (role) {
    Role.buyer => [
        (Icons.search_rounded, context.t('ပစ္စည်းရှာပါ', 'Find a product'), context.t('အမျိုးအစား သို့မဟုတ် ရှာဖွေရန်ဖြင့် ရှာပါ။ အရွယ်/အရောင် ရွေးပါ။', 'Browse categories or search. Pick size and colour.')),
        (Icons.qr_code_2_rounded, context.t('ရောင်းသူထံ တိုက်ရိုက်ပေးပါ', 'Pay the seller directly'), context.t('KBZPay/WavePay နံပါတ် သို့မဟုတ် QR ဖြင့် ပေးပြီး screenshot တင်ပါ။ COD သို့မဟုတ် ကိုယ်တိုင်လာယူလည်း ရသည်။', 'Pay to their KBZPay/WavePay number or QR and upload the screenshot. COD or self-collection also works.')),
        (Icons.local_shipping_outlined, context.t('Order ကို စောင့်ကြည့်ပါ', 'Track your order'), context.t('Orders တွင် အခြေအနေ၊ ဘောက်ချာ ကြည့်ပါ။ ပစ္စည်းရရင် "ပစ္စည်းရပြီ" နှိပ်ပါ။', 'See status and voucher in Orders. Tap "I received it" when it arrives.')),
        (Icons.flag_outlined, context.t('ပြဿနာရှိလျှင် တိုင်ကြားပါ', 'Report problems'), context.t('ပစ္စည်း၊ ဆိုင်၊ order စာမျက်နှာတိုင်းတွင် တိုင်ကြားရန် ခလုတ်ရှိသည်။', 'Every product, shop and order page has a report button.')),
      ],
    Role.seller => [
        (Icons.account_balance_wallet_outlined, context.t('ငွေလက်ခံ wallet ထည့်ပါ', 'Add your wallets'), context.t('Shop → Wallets တွင် KPay/WavePay နံပါတ်၊ အမည်၊ QR ထည့်ပါ။', 'Shop → Wallets: add your KPay/WavePay number, name and QR.')),
        (Icons.add_box_outlined, context.t('ပစ္စည်းတင်ပါ', 'List products'), context.t('Products → ပစ္စည်းအသစ်။ ဓာတ်ပုံ၊ ဈေး၊ size၊ အရောင် ထည့်ပါ။ တစ်ခု 100 ကျပ် (လကုန် invoice)။', 'Products → Add: photos, price, sizes, colours. 100 MMK each (monthly invoice).')),
        (Icons.fact_check_outlined, context.t('ငွေစစ်ပြီး ပို့ပါ', 'Check payment, then ship'), context.t('Orders → ကိုယ့် wallet app တွင် ငွေဝင်/မဝင် စစ်ပြီး "ငွေရပြီ" → "ပို့ပြီး" နှိပ်ပါ။', 'Orders → check your wallet app, tap "Payment received", then "Mark shipped".')),
        (Icons.bar_chart_rounded, context.t('အရောင်းစာရင်း ကြည့်ပါ', 'See your sales'), context.t('Dashboard → အရောင်းစာရင်း တွင် ပစ္စည်းအလိုက် စုစုပေါင်း ကြည့်ပါ။', 'Dashboard → Sales report shows totals per product.')),
      ],
    Role.admin => [
        (Icons.verified_user_outlined, context.t('ရောင်းသူ စစ်ပါ', 'Check sellers'), context.t('မှတ်ပုံတင်၊ selfie၊ wallet အမည် စစ်ပြီး ✓ ၃ ခု ပြည့်မှ အတည်ပြုပါ။', 'Check NRC, selfie and wallet name. Approve after all 3 ticks.')),
        (Icons.flag_outlined, context.t('တိုင်ကြားချက်', 'Reports'), context.t('ပစ္စည်းဖျောက်၊ ရောင်းသူပိတ် သို့မဟုတ် ပိတ်သိမ်းပါ။', 'Hide the product, suspend the seller, or dismiss.')),
        (Icons.receipt_long_outlined, 'Fees', context.t('လပိတ်ပြီး invoice ထုတ်၊ Viber ဖြင့် ပို့၊ ပေးပြီး မှတ်ပါ။ App ထဲတွင် ငွေမယူပါ။', 'Close the month, send invoices by Viber, mark paid. No payment inside the app.')),
      ],
  };
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(context.t('အသုံးပြုနည်း', 'How to use Zaeelink'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          for (final (i, (icon, h, b)) in steps.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                CircleAvatar(backgroundColor: Brand.greenLight, child: Icon(icon, color: Brand.green)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${i + 1}. $h', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    Text(b, style: const TextStyle(color: Brand.muted, height: 1.4)),
                  ]),
                ),
              ]),
            ),
          FilledButton(onPressed: () => Navigator.pop(c), child: Text(context.t('စတင်မည်', 'Got it'))),
        ]),
      ),
    ),
  );
}

/// Shows the guide once per role after login.
void guideOnce(BuildContext context, Role role) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted) return;
    if (AppScope.read(context).takeGuide(role.name)) showGuide(context, role);
  });
}

/// Report a product or a seller.
Future<void> showReport(BuildContext context, {required bool aboutProduct, required String target}) async {
  final reasons = aboutProduct ? ['scam', 'banned', 'wrong', 'other'] : ['scam', 'late', 'wrong', 'other'];
  String? reason;
  final note = TextEditingController();
  String label(String r) => switch (r) {
        'scam' => context.t('လိမ်လည်မှု သံသယ', 'Possible scam'),
        'banned' => context.t('တားမြစ်ပစ္စည်း', 'Banned item'),
        'late' => context.t('မပို့/နောက်ကျ', 'Not delivered or late'),
        'wrong' => context.t('ပစ္စည်းမမှန်/ဈေးမမှန်', 'Wrong item or price'),
        _ => context.t('အခြား', 'Other'),
      };
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (c) => StatefulBuilder(
      builder: (c, set) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(c).viewInsets.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(aboutProduct ? context.t('ပစ္စည်း တိုင်ကြားရန်', 'Report product') : context.t('ရောင်းသူ တိုင်ကြားရန်', 'Report seller'),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          RadioGroup<String>(
            groupValue: reason,
            onChanged: (v) => set(() => reason = v),
            child: Column(children: [for (final r in reasons) RadioListTile<String>(value: r, title: Text(label(r)), contentPadding: EdgeInsets.zero)]),
          ),
          Field(context.t('အသေးစိတ်', 'Details'), note, maxLines: 3),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Brand.red),
            onPressed: () {
              if (reason == null) {
                toast(context, context.t('အကြောင်းရင်း ရွေးပါ', 'Choose a reason'));
                return;
              }
              AppScope.read(context).report(aboutProduct: aboutProduct, target: target, reason: reason!, note: note.text);
              Navigator.pop(c);
              toast(context, context.t('တိုင်ကြားပြီး။ Admin က ၂၄ နာရီအတွင်း စစ်ပါမည်။', 'Report sent. Admin will check within 24 hours.'));
            },
            child: Text(context.t('ပို့မည်', 'Send report')),
          ),
        ]),
      ),
    ),
  );
}
