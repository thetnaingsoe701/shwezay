import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app_state.dart';
import '../../data/models.dart';
import '../../l10n.dart';
import '../../widgets/common.dart';
import 'auth.dart' show phoneCountries;

/// Change password. [forced]: shown after logging in with a temporary password from admin;
/// the user can't use the app until they choose their own.
class ChangePasswordPage extends StatefulWidget {
  final bool forced;
  const ChangePasswordPage({super.key, this.forced = false});
  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final current = TextEditingController();
  final next = TextEditingController();
  final again = TextEditingController();
  bool busy = false;

  Future<void> _save() async {
    final st = AppScope.read(context);
    if (next.text.length < 6) {
      toast(context, context.t('စကားဝှက်သစ် အနည်းဆုံး ၆ လုံး ထည့်ပါ', 'The new password needs 6 or more characters'));
      return;
    }
    if (next.text != again.text) {
      toast(context, context.t('စကားဝှက်သစ် နှစ်ခု မတူပါ', 'The two new passwords are not the same'));
      return;
    }
    setState(() => busy = true);
    final m = await st.changePassword(current.text, next.text);
    if (!mounted) return;
    setState(() => busy = false);
    if (!okOr(context, m)) return;
    toast(context, context.t('စကားဝှက် ပြောင်းပြီး', 'Password changed'));
    if (!widget.forced) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final f = widget.forced;
    return Scaffold(
      appBar: f
          ? AppBar(title: Text(context.t('စကားဝှက်သစ် ထားပါ', 'Choose a new password')), automaticallyImplyLeading: false, actions: const [LangButton()])
          : pageBar(context, context.t('စကားဝှက် ပြောင်းရန်', 'Change password')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (f)
            Banner2(
              context.t(
                'အက်ဒမင်ပေးသော ယာယီစကားဝှက်ဖြင့် ဝင်ထားပါသည်။ ဆက်သုံးရန် သင့်ကိုယ်ပိုင် စကားဝှက်သစ် ထားပါ။',
                'You logged in with a temporary password from admin. Please choose your own password to continue.',
              ),
              icon: Icons.lock_reset_rounded,
            ),
          const SizedBox(height: 8),
          Field(f ? context.t('ယာယီ စကားဝှက်', 'Temporary password') : context.t('လက်ရှိ စကားဝှက်', 'Current password'), current, obscure: true),
          Field(context.t('စကားဝှက်သစ် (အနည်းဆုံး ၆ လုံး)', 'New password (6+ characters)'), next, obscure: true),
          Field(context.t('စကားဝှက်သစ် ထပ်ထည့်ပါ', 'New password again'), again, obscure: true),
          const SizedBox(height: 8),
          FilledButton(onPressed: busy ? null : _save, child: Text(context.t('သိမ်းမည်', 'Save'))),
          if (f) TextButton(onPressed: st.logOut, child: Text(context.t('ထွက်မည်', 'Log out'))),
        ],
      ),
    );
  }
}

/// Admin: give a user a temporary password (they choose their own after logging in).
/// With [seller], resets that shop's login directly (no typing).
Future<void> showAdminResetPassword(BuildContext context, {Seller? seller}) async {
  await showDialog<void>(
    context: context,
    builder: (_) => _ResetDialog(seller: seller),
  );
}

class _ResetDialog extends StatefulWidget {
  final Seller? seller;
  const _ResetDialog({this.seller});
  @override
  State<_ResetDialog> createState() => _ResetDialogState();
}

class _ResetDialogState extends State<_ResetDialog> {
  bool byPhone = true;
  String cc = '+95';
  final phone = TextEditingController();
  final email = TextEditingController();
  String? pw;
  bool busy = false;

  /// Same rule as the login screen: Myanmar stays 09..., other countries become +cc...
  String get fullPhone {
    final t = phone.text.replaceAll(RegExp(r'[\s\-().]'), '');
    if (t.startsWith('+')) return t;
    final local = t.replaceFirst(RegExp(r'^0+'), '');
    if (local.isEmpty) return '';
    return cc == '+95' ? '0$local' : '$cc$local';
  }

  /// Phone number to send the password to by SMS, if known.
  String get smsTo {
    final s = widget.seller;
    if (s != null) return s.phone.isNotEmpty ? normPhone(s.phone) : '';
    return byPhone ? normPhone(fullPhone) : '';
  }

  Future<void> _reset() async {
    final s = widget.seller;
    final login = s != null ? '' : (byPhone ? fullPhone : email.text.trim());
    if (s == null && (byPhone ? !looksLikePhone(login) : !login.contains('@'))) {
      toast(context, context.t('ဖုန်း သို့မဟုတ် email မှန်ကန်စွာ ထည့်ပါ', 'Enter a correct phone number or email'));
      return;
    }
    setState(() => busy = true);
    final (p, m) = await AppScope.read(context).adminResetPassword(login, uid: s?.id);
    if (!mounted) return;
    setState(() {
      busy = false;
      pw = p;
    });
    if (m != null) toast(context, context.t(m.mm, m.en));
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.seller;
    final done = pw != null;
    return AlertDialog(
      title: Text(context.t('စကားဝှက် ပြန်သတ်မှတ်ရန်', 'Reset a password')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: done
              ? [
                  if (s != null) Text(s.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(context.t('ယာယီ စကားဝှက်', 'Temporary password')),
                  const SizedBox(height: 6),
                  SelectableText(pw!, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: 3)),
                  const SizedBox(height: 10),
                  Text(
                    context.t(
                      'ဤစကားဝှက်ကို အသုံးပြုသူထံ ပို့ပါ။ ဝင်ပြီးနောက် သူ့ကိုယ်ပိုင် စကားဝှက်သစ် ထားရပါမည်။',
                      'Send this to the user. After logging in, they must choose their own new password.',
                    ),
                  ),
                ]
              : [
                  Text(
                    context.t('ဖုန်းခေါ်၍ အကောင့်ပိုင်ရှင် ဟုတ်မဟုတ် အရင်စစ်ပါ။', 'First check it is really the account owner, for example by calling them.'),
                  ),
                  const SizedBox(height: 12),
                  if (s != null) ...[
                    Text(s.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                    Text([s.phone, s.email].where((x) => x.isNotEmpty).join(' · ')),
                  ] else ...[
                    SegmentedButton<bool>(
                      segments: [
                        ButtonSegment(value: true, label: Text(context.t('ဖုန်း', 'Phone'))),
                        const ButtonSegment(value: false, label: Text('Email')),
                      ],
                      selected: {byPhone},
                      onSelectionChanged: (v) => setState(() => byPhone = v.first),
                    ),
                    const SizedBox(height: 12),
                    if (byPhone)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 108,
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
                      )
                    else
                      Field('Email', email, keyboard: TextInputType.emailAddress, hint: 'name@gmail.com'),
                  ],
                ],
        ),
      ),
      actions: done
          ? [
              TextButton(onPressed: () => copyText(context, pw!), child: Text(context.t('ကူးမည်', 'Copy'))),
              if (smsTo.isNotEmpty)
                TextButton(
                  onPressed: () => launchUrl(
                    Uri(scheme: 'sms', path: smsTo, queryParameters: {'body': 'Zaeelink temporary password: $pw (please change it after logging in)'}),
                  ).catchError((_) => false),
                  child: const Text('SMS'),
                ),
              FilledButton(onPressed: () => Navigator.pop(context), child: Text(context.t('ပြီးပြီ', 'Done'))),
            ]
          : [
              TextButton(onPressed: () => Navigator.pop(context), child: Text(context.t('မလုပ်တော့ပါ', 'Cancel'))),
              FilledButton(onPressed: busy ? null : _reset, child: Text(context.t('စကားဝှက်သစ် ပေးမည်', 'Reset'))),
            ],
    );
  }
}
