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
  bool busy = false;
  final name = TextEditingController();
  final owner = TextEditingController();
  final phone = TextEditingController();
  String cc = '+95';

  /// The number with the chosen country code. Myanmar stays in the usual 09... form.
  String get fullPhone {
    final t = phone.text.replaceAll(RegExp(r'[\s\-().]'), '');
    if (t.startsWith('+')) return t;
    final local = t.replaceFirst(RegExp(r'^0+'), '');
    if (local.isEmpty) return '';
    return cc == '+95' ? '0$local' : '$cc$local';
  }

  final email = TextEditingController();
  final password = TextEditingController();
  final code = TextEditingController();

  bool get live => AppScope.read(context).live;
  // Phone and email both log in with a password. Only the demo asks an email code at sign-up.
  bool get needCode => !byPhone && signUp && !live;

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
    if (byPhone && !(signUp ? validPhone(fullPhone) : looksLikePhone(fullPhone))) {
      return cc == '+95'
          ? const Msg('မြန်မာ မိုဘိုင်းနံပါတ် မှန်ကန်စွာ ထည့်ပါ (09…)', 'Enter a correct Myanmar mobile number (09…)')
          : const Msg('ဖုန်းနံပါတ် မှန်ကန်စွာ ထည့်ပါ', 'Enter a correct phone number');
    }
    if (!byPhone && !RegExp(r'^\S+@\S+\.\S+$').hasMatch(email.text.trim())) return const Msg('Email မှန်ကန်စွာ ထည့်ပါ', 'Enter a valid email');
    if (password.text.length < 6) return const Msg('စကားဝှက် အနည်းဆုံး ၆ လုံး', 'Password needs 6+ characters');
    return null;
  }

  Future<void> _sendCode() async {
    if (!okOr(context, _check())) return;
    setState(() => codeSent = true);
    toast(
      context,
      byPhone
          ? context.t('SMS ကုဒ် ပို့ပြီး (demo: 123456)', 'SMS code sent (demo: 123456)')
          : context.t('Email သို့ ကုဒ်ပို့ပြီး (demo: 123456)', 'Code sent to your email (demo: 123456)'),
    );
  }

  Future<void> _submit() async {
    final s = AppScope.read(context);
    if (!okOr(context, _check())) return;
    if (signUp && !agreed) {
      toast(context, context.t('စည်းကမ်းချက်ကို သဘောတူပါ', 'Please agree to the terms'));
      return;
    }
    final id = byPhone ? fullPhone : email.text;
    if (live) {
      setState(() => busy = true);
      final m = await s.liveAuth(
        asSeller: widget.asSeller,
        signUp: signUp,
        byPhone: byPhone,
        id: id,
        name: name.text,
        owner: owner.text,
        password: password.text,
        code: code.text,
      );
      if (!mounted) return;
      setState(() => busy = false);
      if (okOr(context, m)) toast(context, signUp ? context.t('အကောင့်ဖွင့်ပြီး', 'Account created') : context.t('ဝင်ပြီး', 'Logged in'));
      return;
    }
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
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 116,
                          child: DropdownButtonFormField<String>(
                            menuMaxHeight: 420,
                            initialValue: cc,
                            isExpanded: true,
                            decoration: InputDecoration(labelText: context.t('နိုင်ငံ', 'Country')),
                            items: [for (final c in phoneCountries) DropdownMenuItem(value: c.$2, child: Text('${c.$1} ${c.$2}'))],
                            selectedItemBuilder: (_) => [for (final c in phoneCountries) Text('${c.$1} ${c.$2}')],
                            onChanged: (v) => setState(() => cc = v ?? '+95'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: phone,
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(
                              labelText: context.t('ဖုန်းနံပါတ်', 'Phone number'),
                              hintText: cc == '+95' ? '09 xxx xxx xxx' : '9xxx xxxx',
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Field('Email', email, keyboard: TextInputType.emailAddress),
                Field(context.t('စကားဝှက် (အနည်းဆုံး ၆ လုံး)', 'Password (6+ characters)'), password, obscure: true),
                if (needCode && codeSent)
                  Field(
                    '${byPhone ? context.t('SMS ကုဒ်', 'SMS code') : context.t('Email အတည်ပြုကုဒ်', 'Email code')}${s.live ? '' : ' (demo: 123456)'}',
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
                if (busy)
                  const Padding(
                    padding: EdgeInsets.all(8),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (needCode && !codeSent)
                  FilledButton(
                    onPressed: _sendCode,
                    child: Text(byPhone ? context.t('SMS ကုဒ် ပို့မည်', 'Send SMS code') : context.t('အတည်ပြုကုဒ် ပို့မည်', 'Send verification code')),
                  )
                else
                  FilledButton(onPressed: _submit, child: Text(signUp ? context.t('အကောင့်ဖွင့်မည်', 'Create account') : context.t('ဝင်မည်', 'Log in'))),
                if (!signUp)
                  TextButton(
                    onPressed: () async {
                      if (byPhone) {
                        await showDialog<void>(
                          context: context,
                          builder: (c) => AlertDialog(
                            title: Text(context.t('စကားဝှက် မေ့နေပါသလား', 'Forgot password?')),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.t(
                                    'Zaeelink ကို ဆက်သွယ်ပါ။ သင့်အကောင့် ဟုတ်မဟုတ် စစ်ပြီး ယာယီ စကားဝှက် ပို့ပေးပါမည်။',
                                    'Contact Zaeelink. We check it is your account, then send you a temporary password.',
                                  ),
                                ),
                                const SizedBox(height: 14),
                                const SupportContact(),
                              ],
                            ),
                            actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(context.t('ပိတ်မည်', 'Close')))],
                          ),
                        );
                        return;
                      }
                      if (!s.live) {
                        toast(
                          context,
                          context.t('စကားဝှက် ပြန်သတ်မှတ်ရန် link ကို email သို့ ပို့ပြီး (demo)', 'Password reset link sent to your email (demo)'),
                        );
                        return;
                      }
                      if (!RegExp(r'^\S+@\S+\.\S+$').hasMatch(email.text.trim())) {
                        toast(context, context.t('Email အရင်ထည့်ပါ', 'Enter your email first'));
                        return;
                      }
                      final m = await s.resetPassword(email.text);
                      if (context.mounted && okOr(context, m)) {
                        toast(context, context.t('စကားဝှက် ပြန်သတ်မှတ်ရန် link ကို email သို့ ပို့ပြီး', 'Password reset link sent to your email'));
                      }
                    },
                    child: Text(context.t('စကားဝှက် မေ့နေပါသလား', 'Forgot password?')),
                  ),
                const SizedBox(height: 18),
                if (!s.live)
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

class AdminLogin extends StatefulWidget {
  const AdminLogin({super.key});
  @override
  State<AdminLogin> createState() => _AdminLoginState();
}

class _AdminLoginState extends State<AdminLogin> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool busy = false;

  Future<void> _go({bool create = false}) async {
    if (password.text.length < 6) {
      toast(context, context.t('စကားဝှက် အနည်းဆုံး ၆ လုံး', 'Password needs 6+ characters'));
      return;
    }
    setState(() => busy = true);
    final m = await AppScope.read(context).adminSignIn(email.text, password.text, create: create);
    if (!mounted) return;
    setState(() => busy = false);
    okOr(context, m);
  }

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
          if (!s.live) ...[
            Banner2(
              context.t(
                'အစစ်အမှန် app တွင် အက်ဒမင် email ဖြင့်သာ ဝင်ရပါမည်။ ဤ demo တွင် တိုက်ရိုက်ဝင်နိုင်ပါသည်။',
                'In the real app, only the admin email can log in. In this demo you can go straight in.',
              ),
              tone: Tone.info,
            ),
            FilledButton.icon(
              onPressed: s.adminLogIn,
              icon: const Icon(Icons.admin_panel_settings_outlined),
              label: Text(context.t('အက်ဒမင် အဖြစ် ဝင်မည် (demo)', 'Enter as admin (demo)')),
            ),
          ] else ...[
            Field('Email', email, keyboard: TextInputType.emailAddress),
            Field(context.t('စကားဝှက်', 'Password'), password, obscure: true),
            if (busy)
              const Center(child: CircularProgressIndicator())
            else ...[
              FilledButton(onPressed: _go, child: Text(context.t('ဝင်မည်', 'Log in'))),
              TextButton(
                onPressed: () => _go(create: true),
                child: Text(context.t('ပထမဆုံးအကြိမ်လား။ အက်ဒမင် အကောင့် ဖွင့်ရန်', 'First time? Create the admin account')),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              context.t('ပထမဆုံးအကြိမ်တွင် email အတည်ပြု link ပို့ပါမည်။', 'The first time, we send a link to verify your email.'),
              style: const TextStyle(color: Brand.muted),
            ),
          ],
        ],
      ),
    );
  }
}

/// Countries in the phone picker (flag, code, name). Myanmar first.
/// SMS only reaches countries allowed in Firebase > Authentication > Settings > SMS region policy.
const phoneCountries = [
  ('🇲🇲', '+95', 'Myanmar'),
  ('🇸🇬', '+65', 'Singapore'),
  ('🇹🇭', '+66', 'Thailand'),
  ('🇲🇾', '+60', 'Malaysia'),
  ('🇰🇷', '+82', 'South Korea'),
  ('🇯🇵', '+81', 'Japan'),
  ('🇨🇳', '+86', 'China'),
  ('🇹🇼', '+886', 'Taiwan'),
  ('🇭🇰', '+852', 'Hong Kong'),
  ('🇲🇴', '+853', 'Macau'),
  ('🇮🇳', '+91', 'India'),
  ('🇧🇩', '+880', 'Bangladesh'),
  ('🇱🇦', '+856', 'Laos'),
  ('🇰🇭', '+855', 'Cambodia'),
  ('🇻🇳', '+84', 'Vietnam'),
  ('🇮🇩', '+62', 'Indonesia'),
  ('🇵🇭', '+63', 'Philippines'),
  ('🇧🇳', '+673', 'Brunei'),
  ('🇦🇪', '+971', 'UAE'),
  ('🇶🇦', '+974', 'Qatar'),
  ('🇸🇦', '+966', 'Saudi Arabia'),
  ('🇰🇼', '+965', 'Kuwait'),
  ('🇦🇺', '+61', 'Australia'),
  ('🇳🇿', '+64', 'New Zealand'),
  ('🇬🇧', '+44', 'United Kingdom'),
  ('🇩🇪', '+49', 'Germany'),
  ('🇫🇷', '+33', 'France'),
  ('🇮🇱', '+972', 'Israel'),
  ('🇺🇸', '+1', 'USA / Canada'),
];
