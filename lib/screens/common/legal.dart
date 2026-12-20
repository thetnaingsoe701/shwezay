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
  Widget build(BuildContext context) => Scaffold(appBar: pageBar(context, title), body: _DocBody(parts));
}

class _DocBody extends StatelessWidget {
  final List<(String, List<String>)> parts;
  final String? intro;
  const _DocBody(this.parts, {this.intro});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Text(
        context.t(
          'နောက်ဆုံးပြင်ဆင်သည့်နေ့ ${AppState.termsUpdated} · ဗားရှင်း ${AppState.termsVersion}',
          'Last updated ${AppState.termsUpdated} · Version ${AppState.termsVersion}',
        ),
        style: const TextStyle(color: Brand.muted, fontSize: 13),
      ),
      if (intro != null) ...[const SizedBox(height: 8), Banner2(intro!, tone: Tone.info)],
      const SizedBox(height: 8),
      for (final (i, (h, lines)) in parts.indexed)
        Section(
          title: '${i + 1}. $h',
          children: [
            for (final l in lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '•  ',
                      style: TextStyle(color: Brand.green, fontWeight: FontWeight.w800),
                    ),
                    Expanded(child: Text(l, style: const TextStyle(height: 1.45))),
                  ],
                ),
              ),
          ],
        ),
    ],
  );
}

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});
  @override
  Widget build(BuildContext context) => _Doc(context.t('ကိုယ်ရေးအချက်အလက် မူဝါဒ', 'Privacy policy'), [
    (
      context.t('ကောက်ယူသော အချက်အလက်', 'What we collect'),
      [
        context.t('အမည်၊ ဖုန်းနံပါတ် သို့မဟုတ် email၊ ပို့ရမည့်လိပ်စာ', 'Name, phone number or email, delivery address'),
        context.t('ရောင်းသူများ: မှတ်ပုံတင် ဓာတ်ပုံ၊ selfie၊ ငွေလက်ခံ wallet နံပါတ် နှင့် QR', 'Sellers: NRC photos, selfie, payment wallet numbers and QR'),
        context.t('အော်ဒါများ နှင့် ငွေလွှဲ screenshot', 'Orders and payment screenshots'),
      ],
    ),
    (
      context.t('အသုံးပြုပုံ', 'How we use it'),
      [
        context.t(
          'ဝယ်သူ၏ အမည်၊ ဖုန်း၊ လိပ်စာကို ထို အော်ဒါ၏ ရောင်းသူထံသာ ပြသည်။',
          'Your name, phone and address are shown only to the seller of your order, for delivery.',
        ),
        context.t('ရောင်းသူ စစ်ဆေးရန် နှင့် လိမ်လည်မှု ကာကွယ်ရန်', 'To verify sellers and prevent fraud'),
      ],
    ),
    (
      context.t('ငွေကြေး', 'Money'),
      [
        context.t(
          'Zaeelink သည် ကတ်နံပါတ် သို့မဟုတ် wallet PIN ကို မတောင်းပါ။ ငွေကို မကိုင်ပါ။',
          'Zaeelink never asks for card numbers or wallet PINs, and never holds money.',
        ),
      ],
    ),
    (
      context.t('ဖျက်ခြင်း', 'Deleting your data'),
      [
        context.t(
          'Me > အကောင့်ဖျက်မည် ဖြင့် အချိန်မရွေး ဖျက်နိုင်သည်။ ပြီးဆုံးသော အော်ဒါ မှတ်တမ်းကို ငြင်းခုံမှုအတွက် ၁ နှစ် သိမ်းထားပါမည် (နမူနာ စည်းကမ်း)။',
          'Delete anytime from Me > Delete my account. Completed order records are kept 1 year for disputes (sample rule).',
        ),
      ],
    ),
    (context.t('ဆက်သွယ်ရန်', 'Contact'), ['support@shwezay.example · 09 000 000 000 (sample)']),
  ]);
}

/// Terms and conditions: General, Buyers, Sellers.
class TermsPage extends StatelessWidget {
  final int tab;
  const TermsPage({super.key, this.tab = 0});
  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 3,
    initialIndex: tab,
    child: Scaffold(
      appBar: pageBar(
        context,
        context.t('စည်းကမ်းချက်များ', 'Terms and conditions'),
        bottom: TabBar(
          tabs: [
            Tab(text: context.t('အထွေထွေ', 'General')),
            Tab(text: context.t('ဝယ်သူ', 'Buyers')),
            Tab(text: context.t('ရောင်းသူ', 'Sellers')),
          ],
        ),
      ),
      body: TabBarView(
        children: [
          _DocBody(
            generalTerms(context),
            intro: context.t(
              'Zaeelink ကို အသုံးပြုခြင်းဖြင့် ဤစည်းကမ်းများကို သဘောတူရာ ရောက်ပါသည်။ ဝယ်သူများ အထွေထွေ + ဝယ်သူ စည်းကမ်း၊ ရောင်းသူများ အထွေထွေ + ရောင်းသူ စည်းကမ်းကို လိုက်နာရပါမည်။',
              'By using Zaeelink you agree to these terms. Buyers follow General + Buyer terms; sellers follow General + Seller terms.',
            ),
          ),
          _DocBody(buyerTerms(context)),
          _DocBody(sellerTerms(context)),
        ],
      ),
    ),
  );
}

List<(String, List<String>)> generalTerms(BuildContext context) => [
  (
    context.t('Zaeelink ဆိုသည်မှာ', 'What Zaeelink is'),
    [
      context.t(
        'Zaeelink သည် မြန်မာနိုင်ငံရှိ ရောင်းသူများနှင့် ဝယ်သူများကို ချိတ်ဆက်ပေးသော အွန်လိုင်းဈေး platform ဖြစ်သည်။',
        'Zaeelink is an online marketplace that connects sellers and buyers in Myanmar.',
      ),
      context.t(
        'အရောင်းအဝယ် စာချုပ်သည် ဝယ်သူနှင့် ရောင်းသူ ကြားတွင်သာ ဖြစ်သည်။ Zaeelink သည် ရောင်းသူ၊ ဝယ်သူ၊ ပို့ဆောင်သူ သို့မဟုတ် ငွေကိုယ်စားလှယ် မဟုတ်ပါ။',
        'Each sale is a contract between the buyer and the seller only. Zaeelink is not the seller, buyer, courier or a payment agent.',
      ),
      context.t(
        'Zaeelink သည် ငွေကို လက်ခံ၊ ထိန်းသိမ်း သို့မဟုတ် ပြန်အမ်းခြင်း မပြုပါ။ ဝယ်သူက ရောင်းသူ၏ wallet သို့ တိုက်ရိုက် ပေးချေသည်။',
        'Zaeelink never receives, holds or refunds money. Buyers pay the seller\'s wallet directly.',
      ),
    ],
  ),
  (
    context.t('အကောင့်', 'Your account'),
    [
      context.t(
        'အသက် ၁၈ နှစ်နှင့်အထက် ဖြစ်ရမည်။ သို့မဟုတ် မိဘ/အုပ်ထိန်းသူ၏ ခွင့်ပြုချက် ရှိရမည်။',
        'You must be 18 or older, or use Zaeelink with a parent\'s or guardian\'s permission.',
      ),
      context.t(
        'အမည်၊ ဖုန်း၊ email ကို မှန်ကန်စွာ ပေးရမည်။ တစ်ဦးလျှင် ဝယ်သူအကောင့် တစ်ခုနှင့် ရောင်းသူအကောင့် တစ်ခုသာ။',
        'Give your true name, phone and email. One buyer account and one seller account per person.',
      ),
      context.t(
        'OTP ကုဒ်၊ စကားဝှက်ကို မည်သူ့ကိုမျှ မပေးပါနှင့်။ သင့်အကောင့်မှ ပြုလုပ်သမျှ သင့်တာဝန် ဖြစ်သည်။',
        'Never share your OTP code or password. You are responsible for everything done from your account.',
      ),
      context.t(
        'Me > အကောင့်ဖျက်မည် ဖြင့် အချိန်မရွေး ဖျက်နိုင်သည်။ မပြီးသေးသော အော်ဒါများကို အရင် ပြီးအောင် ဆောင်ရွက်ရမည်။',
        'You can delete your account anytime from Me > Delete my account. Finish or cancel open orders first.',
      ),
    ],
  ),
  (
    context.t('တားမြစ်သော အပြုအမူ', 'Not allowed'),
    [
      context.t(
        'လိမ်လည်ခြင်း၊ အတု ငွေလွှဲ screenshot တင်ခြင်း၊ အခြားသူ အယောင်ဆောင်ခြင်း။',
        'Fraud, fake payment screenshots, or pretending to be someone else.',
      ),
      context.t('ခြိမ်းခြောက်ခြင်း၊ စော်ကားခြင်း၊ အမုန်းစကား၊ spam။', 'Threats, abuse, hate speech or spam.'),
      context.t(
        'အော်ဒါ ကို app အပြင်သို့ ဆွဲထုတ်ပြီး ကြေး ရှောင်ခြင်း၊ အခြားသူ၏ ကိုယ်ရေးအချက်အလက်ကို အလွဲသုံးခြင်း။',
        'Moving orders outside the app to avoid fees, or misusing other people\'s personal data.',
      ),
      context.t('App ကို hack ခြင်း၊ ဒေတာ အလိုအလျောက် ကူးယူခြင်း။', 'Hacking the app or scraping its data.'),
    ],
  ),
  (
    context.t('တိုင်ကြားခြင်း နှင့် ငြင်းခုံမှု', 'Reports and disputes'),
    [
      context.t(
        'ပစ္စည်း၊ ဆိုင်၊ အော်ဒါ တိုင်းတွင် "တိုင်ကြားရန်" ခလုတ် ရှိသည်။ အက်ဒမင် က ၂၄ နာရီအတွင်း စစ်ဆေးပါမည်။',
        'Every product, shop and order has a Report button. Admin checks reports within 24 hours.',
      ),
      context.t(
        'ငြင်းခုံမှုတွင် Zaeelink က အော်ဒါ မှတ်တမ်း၊ screenshot များကို ကြည့်ပြီး ညှိနှိုင်းပေးနိုင်သည်။ သို့သော် ငွေပြန်အမ်းရန် တာဝန်မှာ ရောင်းသူ၌ ရှိသည်။',
        'In a dispute Zaeelink may review the order record and screenshots and help both sides, but refunds are the seller\'s responsibility.',
      ),
      context.t(
        'စည်းကမ်းဖောက်ဖျက်ပါက Zaeelink က ပစ္စည်းဖျောက်ခြင်း၊ အကောင့် ခေတ္တ/အပြီးပိတ်ခြင်း ပြုလုပ်နိုင်ပြီး အကြောင်းပြချက်ကို အကောင့်ပိုင်ရှင်အား ပြပါမည်။',
        'If these terms are broken, Zaeelink may hide listings or suspend or close accounts, and will show the owner the reason.',
      ),
      context.t(
        'လိမ်လည်မှု ကြီးမားပါက ရဲစခန်းသို့ တိုင်ကြားနိုင်ပြီး ဥပဒေအရ တောင်းဆိုပါက Zaeelink က မှတ်တမ်းများကို ပေးနိုင်သည်။',
        'Serious fraud can be reported to the police, and Zaeelink may share records when the law requires it.',
      ),
    ],
  ),
  (
    context.t('တာဝန်ကန့်သတ်ချက်', 'Limits of responsibility'),
    [
      context.t(
        'ပစ္စည်း၏ အရည်အသွေး၊ ဘေးကင်းမှု၊ တရားဝင်မှု၊ ပို့ဆောင်မှုအတွက် ရောင်းသူ တာဝန်ရှိသည်။',
        'Sellers are responsible for the quality, safety, legality and delivery of their goods.',
      ),
      context.t(
        'ရောင်းသူကို ဖုန်း OTP၊ မှတ်ပုံတင်၊ selfie ဖြင့် စစ်ဆေးသော်လည်း ရောင်းသူ၏ အပြုအမူအားလုံးကို Zaeelink က အာမမခံနိုင်ပါ။',
        'Zaeelink checks sellers\' phone, NRC and selfie, but cannot guarantee how every seller behaves.',
      ),
      context.t(
        'ဥပဒေက ခွင့်ပြုသလောက် Zaeelink သည် ဝယ်သူနှင့် ရောင်းသူကြား အရောင်းအဝယ်မှ ဖြစ်သော ဆုံးရှုံးမှုအတွက် တာဝန်မရှိပါ။',
        'As far as the law allows, Zaeelink is not liable for losses from sales between buyers and sellers.',
      ),
      context.t(
        'App ပြုပြင်ထိန်းသိမ်းမှု သို့မဟုတ် အင်တာနက်ပြဿနာကြောင့် ခေတ္တ ရပ်နားနိုင်သည်။',
        'The app may be unavailable at times for maintenance or network problems.',
      ),
    ],
  ),
  (
    context.t('ကိုယ်ရေးအချက်အလက်', 'Privacy'),
    [
      context.t(
        'သင့်အချက်အလက်ကို ကိုယ်ရေးအချက်အလက် မူဝါဒ အတိုင်း ကိုင်တွယ်သည်။ ကြော်ငြာကုမ္ပဏီများထံ မရောင်းပါ။',
        'We handle your data as described in the Privacy policy, and we never sell it to advertisers.',
      ),
    ],
  ),
  (
    context.t('ပြောင်းလဲမှု နှင့် ဥပဒေ', 'Changes and law'),
    [
      context.t(
        'စည်းကမ်းများ ပြောင်းလဲပါက app ထဲတွင် အသိပေးပြီး ဆက်သုံးရန် ထပ်မံ သဘောတူရပါမည်။',
        'If these terms change, the app tells you and asks you to accept again before you continue.',
      ),
      context.t(
        'မြန်မာနိုင်ငံ ဥပဒေများ သက်ရောက်သည်။ ငြင်းခုံမှုကို ဦးစွာ ညှိနှိုင်းဖြေရှင်းပါမည်။',
        'Myanmar law applies. Disputes are first settled by talking it through.',
      ),
      context.t('ဆက်သွယ်ရန်: Me > အကူအညီ။', 'Contact: Me > Help.'),
    ],
  ),
];

List<(String, List<String>)> buyerTerms(BuildContext context) => [
  (
    context.t('မှာယူခြင်း', 'Ordering'),
    [
      context.t(
        '"အော်ဒါ တင်မည်" နှိပ်လိုက်သည်နှင့် ဈေးနှုန်း၊ ပို့ခ၊ COD ကြေး စုစုပေါင်းဖြင့် ဝယ်ယူရန် သဘောတူပြီး ဖြစ်သည်။',
        'Tapping "Place order" means you agree to buy at the total shown, including delivery and COD fees.',
      ),
      context.t(
        'Size၊ အရောင်၊ လိပ်စာ၊ ဖုန်းကို မှန်ကန်စွာ ရွေး/ဖြည့်ပါ။ အမှားကြောင့် ပြန်ပို့ရသော ကုန်ကျစရိတ်ကို ဝယ်သူ ကျခံရနိုင်သည်။',
        'Choose size and colour and enter your address and phone correctly. You may pay the extra cost if a mistake causes a re-delivery.',
      ),
    ],
  ),
  (
    context.t('ငွေပေးချေခြင်း', 'Paying'),
    [
      context.t(
        'ဆိုင်တွင် ပြထားသော ရောင်းသူ၏ KBZPay/WavePay နံပါတ် သို့မဟုတ် QR သို့သာ ပေးပါ။ "Zaeelink" အမည်ဖြင့် ငွေမလွှဲပါနှင့်။',
        'Pay only to the seller\'s KBZPay/WavePay number or QR shown in the app. Never send money to anyone claiming to be "Zaeelink".',
      ),
      context.t(
        'ငွေလွှဲပြီးလျှင် screenshot နှင့် ငွေလွှဲ အမှတ် ID ကို ၂၄ နာရီအတွင်း တင်ပါ။ မတင်ပါက ရောင်းသူက အော်ဒါ ကို ပယ်ဖျက်နိုင်သည်။',
        'Upload the payment screenshot and transaction ID within 24 hours, or the seller may cancel the order.',
      ),
      context.t(
        'အတု screenshot တင်ပါက အကောင့်ကို ချက်ချင်း ပိတ်ပြီး ရဲစခန်းသို့ တိုင်ကြားနိုင်သည်။',
        'Fake screenshots lead to immediate suspension and may be reported to the police.',
      ),
      context.t(
        'COD ရွေးပါက ပစ္စည်းရောက်ချိန်တွင် ငွေချေရမည်။ အကြောင်းမရှိဘဲ ထပ်ခါထပ်ခါ လက်မခံပါက COD ပိတ်ခံရနိုင်သည်။',
        'With COD, pay when the goods arrive. Refusing COD parcels repeatedly without reason may block COD for you.',
      ),
    ],
  ),
  (
    context.t('ပို့ဆောင်ခြင်း နှင့် ကိုယ်တိုင်လာယူခြင်း', 'Delivery and pickup'),
    [
      context.t(
        'ပို့ရက်မှာ ရောင်းသူ၏ ခန့်မှန်းချက် ဖြစ်သည်။ ပစ္စည်းရောက်လျှင် "ပစ္စည်းရပြီ" ကို နှိပ်ပါ။',
        'Delivery days are the seller\'s estimate. Tap "I received it" when the goods arrive.',
      ),
      context.t(
        'ကိုယ်တိုင်လာယူပါက လာယူရန် ကုဒ် ကို ပြပါ။ ၃ ရက်အတွင်း မလာယူပါက အော်ဒါ ပယ်ဖျက်နိုင်သည်။',
        'For pickup, show your pickup code. Orders not collected within 3 days may be cancelled.',
      ),
    ],
  ),
  (
    context.t('ပြန်ပေးခြင်း နှင့် ငွေပြန်အမ်းခြင်း', 'Returns and refunds'),
    [
      context.t(
        'ပစ္စည်းမှား၊ ပျက်စီး၊ မပြည့်စုံ၊ ဖော်ပြချက်နှင့် မကိုက်ပါက ရရှိပြီး ၃ ရက်အတွင်း ဓာတ်ပုံဖြင့် "ပြဿနာ တိုင်ကြားရန်" မှ အကြောင်းကြားပါ။',
        'If an item is wrong, damaged, missing parts or not as described, report it with photos from the order within 3 days of receiving it.',
      ),
      context.t(
        'ထိုအခါ ရောင်းသူက ၇ ရက်အတွင်း အသစ်လဲပေးခြင်း သို့မဟုတ် ငွေပြန်အမ်းခြင်း ပြုရမည်။ ငွေကို သင့် ငွေပြန်အမ်းမည့် wallet သို့ ပြန်အမ်းပါမည်။',
        'The seller must then replace it or refund you within 7 days, to your refund wallet.',
      ),
      context.t(
        'စိတ်ပြောင်း၍ ပြန်ပေးခြင်းသည် ရောင်းသူ၏ ကိုယ်ပိုင်မူဝါဒ အတိုင်း ဖြစ်သည်။ အစားအသောက်၊ အလှကုန် ဖွင့်ပြီးသား၊ အထူးမှာ ပစ္စည်းကို ပြန်မပေးနိုင်ပါ။',
        'Change-of-mind returns follow each seller\'s own policy. Opened food, opened beauty items and made-to-order goods cannot be returned.',
      ),
      context.t(
        'ပစ္စည်းမရောက်ပါက ပို့ရက်ကျော်လွန်ပြီး ၇ ရက်အတွင်း တိုင်ကြားပါ။',
        'If goods never arrive, report it within 7 days after the promised delivery time.',
      ),
    ],
  ),
  (
    context.t('ဝယ်သူ၏ တာဝန်', 'Your duties as a buyer'),
    [
      context.t('ရောင်းသူကို ယဉ်ကျေးစွာ ဆက်ဆံပါ။ သုံးသပ်ချက် ကို မှန်ကန်စွာ ရေးပါ။', 'Treat sellers politely and write honest reviews.'),
      context.t(
        'ရောင်းသူ၏ Viber/Facebook သည် မေးမြန်းရန်သာ ဖြစ်သည်။ အော်ဒါ ကို app ထဲတွင်သာ တင်ပါ။ App အပြင်ဘက် အရောင်းအဝယ်ကို Zaeelink က မကူညီနိုင်ပါ။',
        'Seller Viber/Facebook is for questions only. Order inside the app: Zaeelink cannot help with deals made outside it.',
      ),
    ],
  ),
];

List<(String, List<String>)> sellerTerms(BuildContext context) => [
  (
    context.t('ရောင်းသူ စစ်ဆေးခြင်း', 'Seller verification'),
    [
      context.t(
        'ဖုန်း OTP၊ မှတ်ပုံတင် အရှေ့/အနောက် ဓာတ်ပုံ နှင့် selfie ကို မှန်ကန်စွာ ပေးရမည်။ အက်ဒမင် အတည်ပြုမှ ရောင်းနိုင်သည်။',
        'Give a real phone (OTP), both sides of your NRC and a selfie. You can sell only after admin approves.',
      ),
      context.t(
        'Wallet အကောင့်အမည်သည် မှတ်ပုံတင်ပါ အမည် သို့မဟုတ် ဆိုင်အမည်နှင့် ကိုက်ညီရမည်။',
        'Your wallet account name must match your NRC name or shop name.',
      ),
      context.t('အချက်အလက် အတု ပေးပါက အကောင့်ကို အပြီးပိတ်ပါမည်။', 'False information means the account is closed permanently.'),
    ],
  ),
  (
    context.t('ပစ္စည်းတင်ခြင်း', 'Listing products'),
    [
      context.t(
        'ကိုယ်ပိုင် သို့မဟုတ် ရောင်းခွင့်ရှိသော ပစ္စည်းကိုသာ တင်ပါ။ ဓာတ်ပုံ၊ ဈေး၊ size၊ အခြေအနေ (အသစ်/အဟောင်း)၊ stock ကို မှန်ကန်စွာ ပြပါ။',
        'List only goods you own or may sell. Show true photos, price, sizes, condition (new or used) and stock.',
      ),
      context.t(
        'အတု/တုပ ပစ္စည်းကို စစ်မှန်သည်ဟု မရောင်းရ။ အခြားသူ၏ ဓာတ်ပုံကို ခွင့်ပြုချက်မရှိဘဲ မသုံးရ။',
        'Do not sell copies as genuine, or use other people\'s photos without permission.',
      ),
      context.t(
        'အစားအသောက်၊ အလှကုန်တွင် သက်တမ်းကုန်ရက် ပြရမည်။ သက်တမ်းကုန်ပစ္စည်း မရောင်းရ။',
        'Food and beauty items must show the expiry date. Expired goods are not allowed.',
      ),
    ],
  ),
  (
    context.t('တားမြစ်ပစ္စည်း', 'Banned items'),
    [
      context.t(
        'ဆေးဝါး (ဆရာဝန်ညွှန်ကြားချက်လိုသော ဆေး)၊ မူးယစ်ဆေး၊ အရက်၊ ဆေးလိပ်/vape၊ လက်နက်/ပေါက်ကွဲစေတတ်သော ပစ္စည်း၊ လောင်းကစား၊ ခိုးယူထားသော/အတု ပစ္စည်း၊ တောရိုင်းတိရစ္ဆာန်၊ အရွယ်ရောက်သူ ပစ္စည်း၊ ဥပဒေအရ တားမြစ်သမျှ။',
        'Medicines (including prescription drugs), illegal drugs, alcohol, tobacco/vapes, weapons and explosives, gambling, stolen or fake goods, wild animals, adult items, and anything illegal in Myanmar.',
      ),
      context.t(
        'တားမြစ်ပစ္စည်း တင်ပါက ချက်ချင်း ဖျောက်ပြီး အကောင့်ပိတ်နိုင်သည်။ ထို ကြေးကို ပြန်မအမ်းပါ။',
        'Banned listings are removed at once and the account may be suspended. Fees for them are not refunded.',
      ),
    ],
  ),
  (
    context.t('ဈေးနှုန်း၊ ပို့ခ၊ ငွေလက်ခံခြင်း', 'Prices, delivery fees and payments'),
    [
      context.t(
        'App တွင် ပြထားသော ဈေးနှင့် ပို့ခ အတိုင်းသာ ယူရမည်။ အော်ဒါ တင်ပြီးမှ ဈေးမတိုးရ။',
        'Charge only the price and delivery fee shown in the app. Never raise the price after an order is placed.',
      ),
      context.t(
        'ငွေဝင်/မဝင်ကို ကိုယ့် wallet app တွင် ၂၄ နာရီအတွင်း စစ်ပြီး "ငွေရပြီ" သို့မဟုတ် "ငွေမရပါ" ကို မှန်ကန်စွာ နှိပ်ရမည်။',
        'Check your wallet app within 24 hours and tap "Payment received" or "Not received" truthfully.',
      ),
      context.t('Wallet နံပါတ်ကို ပြောင်းလဲပါက app ထဲတွင် ချက်ချင်း ပြင်ပါ။', 'Update your wallet numbers in the app as soon as they change.'),
    ],
  ),
  (
    context.t('ပို့ဆောင်ခြင်း', 'Shipping'),
    [
      context.t(
        'ငွေရပြီးနောက် ပြထားသော ပို့ရက်အတွင်း ပို့ပါ။ မပို့နိုင်ပါက ဝယ်သူကို အကြောင်းကြားပြီး ငွေအပြည့် ပြန်အမ်းပါ။',
        'Ship within the delivery days you show after payment. If you cannot, tell the buyer and give a full refund.',
      ),
      context.t(
        'ပစ္စည်းကို သေချာ ထုပ်ပိုးပါ။ ပို့ဆောင်စဉ် ပျက်စီးမှုအတွက် ရောင်းသူ တာဝန်ရှိသည်။',
        'Pack goods well. You are responsible for damage in transit.',
      ),
    ],
  ),
  (
    context.t('ပြန်ပေးခြင်း နှင့် ငွေပြန်အမ်းခြင်း', 'Returns and refunds'),
    [
      context.t(
        'ပစ္စည်းမှား၊ ပျက်စီး၊ မပြည့်စုံ၊ ဖော်ပြချက်နှင့် မကိုက်ပါက (ရရှိပြီး ၃ ရက်အတွင်း တိုင်ကြားလျှင်) ၇ ရက်အတွင်း အသစ်လဲ သို့မဟုတ် ငွေပြန်အမ်းရမည်။',
        'If an item is wrong, damaged, incomplete or not as described (reported within 3 days of delivery), replace it or refund within 7 days.',
      ),
      context.t(
        'ငွေပြန်အမ်းချိန်တွင် ဝယ်သူ၏ ငွေပြန်အမ်းမည့် wallet သို့ ပြန်အမ်းပြီး ငွေလွှဲ အမှတ် ID ကို မှတ်ထားပါ။',
        'Refund to the buyer\'s refund wallet and keep the transaction ID.',
      ),
      context.t(
        'စိတ်ပြောင်း၍ ပြန်ပေးခြင်း မူဝါဒကို ဆိုင်အချက်အလက်တွင် ရှင်းလင်းစွာ ရေးပါ။',
        'Write your change-of-mind return policy clearly in your shop info.',
      ),
    ],
  ),
  (
    context.t('Zaeelink ကြေး', 'Zaeelink fees'),
    [
      context.t(
        'တင်ထားသော ပစ္စည်းတစ်ခုလျှင် လစဉ် 100 ကျပ်။ လကုန်တွင် ငွေတောင်းခံလွှာ ကို Viber/SMS ဖြင့် ပို့ပြီး app အပြင်ဘက်တွင် KBZPay/WavePay ဖြင့် ပေးရမည်။ App ထဲတွင် ငွေမယူပါ။',
        '100 MMK per listed product per month. The invoice is sent by Viber/SMS at month end and paid outside the app by KBZPay/WavePay. No payment inside the app.',
      ),
      context.t(
        'ငွေတောင်းခံလွှာ ကို ၇ ရက်အတွင်း မပေးပါက ပစ္စည်းအသစ် တင်ခွင့် ခေတ္တပိတ်ပါမည်။ ၃၀ ရက်ကျော်ပါက ဆိုင်ကို ဖျောက်ထားနိုင်သည်။',
        'If an invoice is unpaid after 7 days, new listings are paused. After 30 days the shop may be hidden.',
      ),
      context.t(
        'လကြားတွင် ဖျက်သော ပစ္စည်းအတွက် ထိုလ ကြေးကို ပြန်မအမ်းပါ။ ကြေး ပြောင်းလဲပါက ၃၀ ရက် ကြိုတင် အသိပေးပါမည်။',
        'Deleting a product mid-month does not refund that month\'s fee. Fee changes are announced 30 days ahead.',
      ),
    ],
  ),
  (
    context.t('ဝယ်သူ၏ ကိုယ်ရေးအချက်အလက်', 'Buyer data'),
    [
      context.t(
        'ဝယ်သူ၏ အမည်၊ ဖုန်း၊ လိပ်စာကို ထို အော်ဒါ ပို့ရန်အတွက်သာ သုံးပါ။ ကြော်ငြာ၊ ရောင်းချ သို့မဟုတ် အခြားသူထံ မပေးရ။',
        'Use buyers\' names, phones and addresses only to deliver that order. Never use them for ads, sell them or share them.',
      ),
    ],
  ),
  (
    context.t('ဆိုင်ပိတ်ခြင်း', 'Suspension and closing'),
    [
      context.t(
        'တိုင်ကြားချက် များပြားခြင်း၊ ငွေယူပြီး မပို့ခြင်း၊ တားမြစ်ပစ္စည်း၊ ကြေးမပေးခြင်း ဖြစ်ပါက ခေတ္တ/အပြီး ပိတ်နိုင်သည်။ အကြောင်းပြချက်ကို ပြပြီး Help မှ အယူခံနိုင်သည်။',
        'Many reports, taking money without shipping, banned items or unpaid fees can lead to suspension or closure. You will see the reason and can appeal through Help.',
      ),
      context.t(
        'ဆိုင်ပိတ်လိုပါက ဖွင့်ထားသော အော်ဒါများကို ပြီးအောင် ပို့/ပြန်အမ်းပြီး ကျန်ရှိသော ကြေးကို ပေးပါ။',
        'To close your shop, finish or refund all open orders and pay any remaining fees.',
      ),
    ],
  ),
];

/// Asks the signed-in buyer/seller to accept the current terms (first time or after a change).
Future<void> _askTerms(BuildContext context) => showDialog(
  context: context,
  barrierDismissible: false,
  builder: (c) => PopScope(
    canPop: false,
    child: AlertDialog(
      title: Text(context.t('စည်းကမ်းချက်များ', 'Terms and conditions')),
      content: Text(
        context.t(
          'ဆက်လက်အသုံးပြုရန် Zaeelink ၏ စည်းကမ်းချက်များ (ဗားရှင်း ${AppState.termsVersion}၊ ${AppState.termsUpdated}) ကို ဖတ်ပြီး သဘောတူပါ။',
          'Please read and accept the Zaeelink terms (Version ${AppState.termsVersion}, ${AppState.termsUpdated}) to continue.',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.push(c, MaterialPageRoute(builder: (_) => TermsPage(tab: AppScope.read(context).role == Role.seller ? 2 : 1))),
          child: Text(context.t('ဖတ်ရန်', 'Read terms')),
        ),
        FilledButton(
          onPressed: () {
            AppScope.read(context).acceptTerms();
            Navigator.pop(c);
          },
          child: Text(context.t('သဘောတူသည်', 'I agree')),
        ),
      ],
    ),
  ),
);

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: pageBar(context, context.t('အကူအညီ', 'Help')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Section(
          title: context.t('ငွေပေးပြီး ပစ္စည်းမရလျှင်', 'Paid but nothing arrived?'),
          children: [
            Text(
              context.t(
                '၁) အော်ဒါထဲမှ ရောင်းသူဖုန်းကို ဆက်ပါ။ ၂) အော်ဒါထဲရှိ "ပြဿနာ တိုင်ကြားရန်" နှိပ်ပါ။ ၃) အက်ဒမင် က ၂၄ နာရီအတွင်း စစ်ပြီး လိုအပ်ပါက ရောင်းသူကို ပိတ်ပါမည်။',
                '1) Call the seller from the order. 2) Tap "Report a problem" in the order. 3) Admin checks within 24 hours and suspends the seller if needed.',
              ),
            ),
          ],
        ),
        Section(
          title: context.t('Zaeelink ကို ဆက်သွယ်ရန်', 'Contact Zaeelink'),
          children: [Text('Viber / ${context.t('ဖုန်း', 'Phone')}: 09 000 000 000 (sample)')],
        ),
        Section(
          title: context.t('Zaeelink က ဘယ်တော့မှ မတောင်းသည်များ', 'Zaeelink will never ask for'),
          children: [
            Text(
              context.t(
                'Wallet PIN၊ OTP ကုဒ်၊ Zaeelink အမည်ဖြင့် ငွေလွှဲခိုင်းခြင်း။',
                'Your wallet PIN, OTP codes, or money sent to "Zaeelink" for an order.',
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

/// "How to use" sheet. Shown once after the first login, and from the menu.
Future<void> showGuide(BuildContext context, Role role) {
  final steps = switch (role) {
    Role.buyer => [
      (
        Icons.search_rounded,
        context.t('ပစ္စည်းရှာပါ', 'Find a product'),
        context.t('အမျိုးအစား သို့မဟုတ် ရှာဖွေရန်ဖြင့် ရှာပါ။ အရွယ်/အရောင် ရွေးပါ။', 'Browse categories or search. Pick size and colour.'),
      ),
      (
        Icons.qr_code_2_rounded,
        context.t('ရောင်းသူထံ တိုက်ရိုက်ပေးပါ', 'Pay the seller directly'),
        context.t(
          'KBZPay/WavePay နံပါတ် သို့မဟုတ် QR ဖြင့် ပေးပြီး screenshot တင်ပါ။ COD သို့မဟုတ် ကိုယ်တိုင်လာယူလည်း ရသည်။',
          'Pay to their KBZPay/WavePay number or QR and upload the screenshot. COD or self-collection also works.',
        ),
      ),
      (
        Icons.local_shipping_outlined,
        context.t('အော်ဒါ ကို စောင့်ကြည့်ပါ', 'Track your order'),
        context.t(
          'Orders တွင် အခြေအနေ၊ ဘောက်ချာ ကြည့်ပါ။ ပစ္စည်းရရင် "ပစ္စည်းရပြီ" နှိပ်ပါ။',
          'See status and voucher in Orders. Tap "I received it" when it arrives.',
        ),
      ),
      (
        Icons.flag_outlined,
        context.t('ပြဿနာရှိလျှင် တိုင်ကြားပါ', 'Report problems'),
        context.t('ပစ္စည်း၊ ဆိုင်၊ အော်ဒါ စာမျက်နှာတိုင်းတွင် တိုင်ကြားရန် ခလုတ်ရှိသည်။', 'Every product, shop and order page has a report button.'),
      ),
    ],
    Role.seller => [
      (
        Icons.account_balance_wallet_outlined,
        context.t('ငွေလက်ခံ wallet ထည့်ပါ', 'Add your wallets'),
        context.t('Shop → Wallets တွင် KPay/WavePay နံပါတ်၊ အမည်၊ QR ထည့်ပါ။', 'Shop → Wallets: add your KPay/WavePay number, name and QR.'),
      ),
      (
        Icons.add_box_outlined,
        context.t('ပစ္စည်းတင်ပါ', 'List products'),
        context.t(
          'Products → ပစ္စည်းအသစ်။ ဓာတ်ပုံ၊ ဈေး၊ size၊ အရောင် ထည့်ပါ။ တစ်ခု 100 ကျပ် (လကုန် ငွေတောင်းခံလွှာ)။',
          'Products → Add: photos, price, sizes, colours. 100 MMK each (monthly invoice).',
        ),
      ),
      (
        Icons.fact_check_outlined,
        context.t('ငွေစစ်ပြီး ပို့ပါ', 'Check payment, then ship'),
        context.t(
          'Orders → ကိုယ့် wallet app တွင် ငွေဝင်/မဝင် စစ်ပြီး "ငွေရပြီ" → "ပို့ပြီး" နှိပ်ပါ။',
          'Orders → check your wallet app, tap "Payment received", then "Mark shipped".',
        ),
      ),
      (
        Icons.bar_chart_rounded,
        context.t('အရောင်းစာရင်း ကြည့်ပါ', 'See your sales'),
        context.t('Dashboard → အရောင်းစာရင်း တွင် ပစ္စည်းအလိုက် စုစုပေါင်း ကြည့်ပါ။', 'Dashboard → Sales report shows totals per product.'),
      ),
    ],
    Role.admin => [
      (
        Icons.verified_user_outlined,
        context.t('ရောင်းသူ စစ်ပါ', 'Check sellers'),
        context.t('မှတ်ပုံတင်၊ selfie၊ wallet အမည် စစ်ပြီး ✓ ၃ ခု ပြည့်မှ အတည်ပြုပါ။', 'Check NRC, selfie and wallet name. Approve after all 3 ticks.'),
      ),
      (
        Icons.flag_outlined,
        context.t('တိုင်ကြားချက်', 'Reports'),
        context.t('ပစ္စည်းဖျောက်၊ ရောင်းသူပိတ် သို့မဟုတ် ပိတ်သိမ်းပါ။', 'Hide the product, suspend the seller, or dismiss.'),
      ),
      (
        Icons.receipt_long_outlined,
        'Fees',
        context.t(
          'လပိတ်ပြီး ငွေတောင်းခံလွှာ ထုတ်၊ Viber ဖြင့် ပို့၊ ပေးပြီး မှတ်ပါ။ App ထဲတွင် ငွေမယူပါ။',
          'Close the month, send invoices by Viber, mark paid. No payment inside the app.',
        ),
      ),
    ],
  };
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.t('အသုံးပြုနည်း', 'How to use Zaeelink'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            for (final (i, (icon, h, b)) in steps.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      backgroundColor: Brand.greenLight,
                      child: Icon(icon, color: Brand.green),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${i + 1}. $h', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                          Text(b, style: const TextStyle(color: Brand.muted, height: 1.4)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            FilledButton(onPressed: () => Navigator.pop(c), child: Text(context.t('စတင်မည်', 'Got it'))),
          ],
        ),
      ),
    ),
  );
}

/// Shows the guide once per role after login.
void guideOnce(BuildContext context, Role role) {
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    if (!context.mounted) return;
    final st = AppScope.read(context);
    if (st.needsTerms) await _askTerms(context);
    if (!context.mounted) return;
    if (st.takeGuide(role.name)) showGuide(context, role);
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              aboutProduct ? context.t('ပစ္စည်း တိုင်ကြားရန်', 'Report product') : context.t('ရောင်းသူ တိုင်ကြားရန်', 'Report seller'),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            RadioGroup<String>(
              groupValue: reason,
              onChanged: (v) => set(() => reason = v),
              child: Column(
                children: [for (final r in reasons) RadioListTile<String>(value: r, title: Text(label(r)), contentPadding: EdgeInsets.zero)],
              ),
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
                toast(context, context.t('တိုင်ကြားပြီး။ အက်ဒမင် က ၂၄ နာရီအတွင်း စစ်ပါမည်။', 'Report sent. Admin will check within 24 hours.'));
              },
              child: Text(context.t('ပို့မည်', 'Send report')),
            ),
          ],
        ),
      ),
    ),
  );
}
