import 'package:material_ui/material_ui.dart';

import '../../app_state.dart';
import '../../l10n.dart';
import '../../widgets/common.dart';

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
Future<void> showAdminResetPassword(BuildContext context) async {
  final login = TextEditingController();
  await showDialog<void>(
    context: context,
    builder: (c) {
      String? pw;
      bool busy = false;
      return StatefulBuilder(
        builder: (c, set) => AlertDialog(
          title: Text(context.t('စကားဝှက် ပြန်သတ်မှတ်ရန်', 'Reset a password')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: pw == null
                ? [
                    Text(
                      context.t('ဖုန်းခေါ်၍ အကောင့်ပိုင်ရှင် ဟုတ်မဟုတ် အရင်စစ်ပါ။', 'First check it is really the account owner, for example by calling them.'),
                    ),
                    const SizedBox(height: 12),
                    Field(context.t('ဖုန်း သို့မဟုတ် email', 'Phone or email'), login, hint: '09… / +65… / name@gmail.com'),
                  ]
                : [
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
                  ],
          ),
          actions: pw == null
              ? [
                  TextButton(onPressed: () => Navigator.pop(c), child: Text(context.t('မလုပ်တော့ပါ', 'Cancel'))),
                  FilledButton(
                    onPressed: busy
                        ? null
                        : () async {
                            if (login.text.trim().isEmpty) return;
                            set(() => busy = true);
                            final (p, m) = await AppScope.read(context).adminResetPassword(login.text);
                            if (!c.mounted) return;
                            set(() {
                              busy = false;
                              pw = p;
                            });
                            if (m != null) toast(context, context.t(m.mm, m.en));
                          },
                    child: Text(context.t('စကားဝှက်သစ် ပေးမည်', 'Reset')),
                  ),
                ]
              : [
                  TextButton(onPressed: () => copyText(context, pw!), child: Text(context.t('ကူးမည်', 'Copy'))),
                  FilledButton(onPressed: () => Navigator.pop(c), child: Text(context.t('ပြီးပြီ', 'Done'))),
                ],
        ),
      );
    },
  );
}
