import 'package:material_ui/material_ui.dart';

import '../../app_state.dart';
import '../../l10n.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../../widgets/logo.dart';
import 'legal.dart';

/// Log in or sign up, by phone (SMS code) or email (password).
class AuthScreen extends StatefulWidget {
  final bool asSeller;
  const AuthScreen({super.key, required this.asSeller});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool signUp = false;
  bool byPhone = true;
  bool codeSent = false;
  bool agreed = false;
  final name = TextEditingController();
  final owner = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final code = TextEditingController();

  bool get needCode => byPhone || signUp;

  @override
  void initState() {
    super.initState();
    signUp = widget.asSeller && AppScope.read(context).sellers.isEmpty;
  }

  void _reset() => setState(() {
    codeSent = false;
    code.clear();
  });

  Msg? _check() {
    if (signUp && name.text.trim().isEmpty) {
      return widget.asSeller ? const Msg('ဆိုင်အမည် ထည့်ပါ', 'Enter your shop name') : const Msg('အမည် ထည့်ပါ', 'Enter your name');
    }
    if (byPhone && !validPhone(phone.text)) return const Msg('09 ဖြင့်စသော ဖုန်းနံပါတ် ထည့်ပါ', 'Enter a phone number starting with 09');
    if (!byPhone) {
      if (!RegExp(r'^\S+@\S+\.\S+$').hasMatch(email.text.trim())) return const Msg('Email မှန်ကန်စွာ ထည့်ပါ', 'Enter a valid email');
      if (password.text.length < 6) return const Msg('စကားဝှက် အနည်းဆုံး ၆ လုံး', 'Password needs 6+ characters');
    }
    return null;
  }

  void _sendCode() {
    if (!okOr(context, _check())) return;
    setState(() => codeSent = true);
    toast(
      context,
      byPhone
          ? context.t('SMS ကုဒ် ပို့ပြီး (demo: 123456)', 'SMS code sent (demo: 123456)')
          : context.t('Email သို့ ကုဒ်ပို့ပြီး (demo: 123456)', 'Code sent to your email (demo: 123456)'),
    );
  }

  void _submit() {
    final s = AppScope.read(context);
    if (!okOr(context, _check())) return;
    if (signUp && !agreed) {
      toast(context, context.t('စည်းကမ်းချက်ကို သဘောတူပါ', 'Please agree to the terms'));
      return;
    }
    final id = byPhone ? phone.text : email.text;
    final m = signUp
        ? s.signUp(asSeller: widget.asSeller, byPhone: byPhone, id: id, name: name.text, owner: owner.text, password: password.text, code: code.text)
        : s.logIn(asSeller: widget.asSeller, byPhone: byPhone, id: id, password: password.text, code: code.text);
    if (okOr(context, m)) toast(context, signUp ? context.t('အကောင့်ဖွင့်ပြီး', 'Account created') : context.t('ဝင်ပြီး', 'Logged in'));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final seller = widget.asSeller;
    Widget seg(String a, String b, bool first, ValueChanged<bool> on) => SegmentedButton<bool>(
      segments: [
        ButtonSegment(value: true, label: Text(a)),
        ButtonSegment(value: false, label: Text(b)),
      ],
      selected: {first},
      showSelectedIcon: false,
      onSelectionChanged: (v) => on(v.first),
    );
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => s.chooseRole(null)),
        title: Text(seller ? context.t('ရောင်းသူ အကောင့်', 'Seller account') : context.t('ဝယ်သူ အကောင့်', 'Buyer account')),
        actions: const [LangButton()],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Center(child: Logo(size: 60)),
                const SizedBox(height: 10),
                Text(
                  signUp ? context.t('အကောင့်သစ် ဖွင့်ရန်', 'Create your account') : context.t('ပြန်လည်ကြိုဆိုပါသည်', 'Welcome back'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 20),
                seg(context.t('ဝင်ရန်', 'Log in'), context.t('အကောင့်သစ်', 'Sign up'), !signUp, (v) {
                  signUp = !v;
                  _reset();
                }),
                const SizedBox(height: 10),
                seg(context.t('ဖုန်းနံပါတ်', 'Phone'), 'Email', byPhone, (v) {
                  byPhone = v;
                  _reset();
                }),
                const SizedBox(height: 18),
                if (signUp) Field(seller ? context.t('ဆိုင်အမည်', 'Shop name') : context.t('အမည်', 'Your name'), name),
                if (signUp && seller) Field(context.t('ပိုင်ရှင်အမည် (မှတ်ပုံတင်အတိုင်း)', 'Owner name (as on NRC)'), owner),
                if (byPhone)
                  Field(context.t('ဖုန်းနံပါတ်', 'Phone number'), phone, keyboard: TextInputType.phone, hint: '09xxxxxxxxx')
                else ...[
                  Field('Email', email, keyboard: TextInputType.emailAddress),
                  Field(context.t('စကားဝှက် (အနည်းဆုံး ၆ လုံး)', 'Password (6+ characters)'), password, obscure: true),
                ],
                if (needCode && codeSent)
                  Field(
                    '${byPhone ? context.t('SMS ကုဒ်', 'SMS code') : context.t('Email အတည်ပြုကုဒ်', 'Email code')} (demo: 123456)',
                    code,
                    keyboard: TextInputType.number,
                    maxLength: 6,
                  ),
                if (signUp)
                  Tick(
                    agreed,
                    (v) => setState(() => agreed = v),
                    context.t('စည်းကမ်းချက်များ နှင့် ကိုယ်ရေးအချက်အလက် မူဝါဒကို သဘောတူပါသည်။', 'I agree to the Terms and conditions and the Privacy policy.'),
                  ),
                if (signUp)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TermsPage(tab: widget.asSeller ? 2 : 1))),
                      child: Text(context.t('စည်းကမ်းချက်များ ဖတ်ရန်', 'Read the terms')),
                    ),
                  ),
                const SizedBox(height: 8),
                if (needCode && !codeSent)
                  FilledButton(
                    onPressed: _sendCode,
                    child: Text(byPhone ? context.t('SMS ကုဒ် ပို့မည်', 'Send SMS code') : context.t('အတည်ပြုကုဒ် ပို့မည်', 'Send verification code')),
                  )
                else
                  FilledButton(onPressed: _submit, child: Text(signUp ? context.t('အကောင့်ဖွင့်မည်', 'Create account') : context.t('ဝင်မည်', 'Log in'))),
                if (!signUp && !byPhone)
                  TextButton(
                    onPressed: () => toast(
                      context,
                      context.t('စကားဝှက် ပြန်သတ်မှတ်ရန် link ကို email သို့ ပို့ပြီး (demo)', 'Password reset link sent to your email (demo)'),
                    ),
                    child: Text(context.t('စကားဝှက် မေ့နေပါသလား', 'Forgot password?')),
                  ),
                const SizedBox(height: 18),
                Banner2(
                  'Demo: ${seller ? '09 777 111 222 · hla@example.com' : '09 450 123 456 · aung@example.com'} · ${context.t('စကားဝှက်', 'password')} demo123 · ${context.t('ကုဒ်', 'code')} 123456',
                  tone: Tone.warn,
                  icon: Icons.science_outlined,
                ),
                if (!seller)
                  TextButton(
                    onPressed: () => s.chooseRole(Role.seller),
                    child: Text(context.t('ရောင်းချင်ပါသလား။ ရောင်းသူ အကောင့်ဖွင့်ရန်', 'Want to sell? Open a seller account')),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AdminLogin extends StatelessWidget {
  const AdminLogin({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => s.chooseRole(null)),
        title: const Text('Zaeelink Admin'),
        actions: const [LangButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Banner2(
            context.t(
              'အစစ်အမှန် app တွင် အက်ဒမင် သည် သီးခြား web panel ဖြစ်ပြီး staff အကောင့်ဖြင့်သာ ဝင်ရပါမည်။ ဤ demo တွင် တိုက်ရိုက်ဝင်နိုင်ပါသည်။',
              'In the real app, admin is a separate web panel for staff accounts only. In this demo you can go straight in.',
            ),
            tone: Tone.info,
          ),
          FilledButton.icon(
            onPressed: s.adminLogIn,
            icon: const Icon(Icons.admin_panel_settings_outlined),
            label: Text(context.t('အက်ဒမင် အဖြစ် ဝင်မည် (demo)', 'Enter as admin (demo)')),
          ),
          const SizedBox(height: 8),
          const Text('', style: TextStyle(color: Brand.muted)),
        ],
      ),
    );
  }
}
