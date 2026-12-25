import 'package:material_ui/material_ui.dart';

import '../../app_state.dart';
import '../../data/catalog.dart';
import '../../data/models.dart';
import '../../l10n.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../common/legal.dart';
import '../common/password.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});
  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int tab = 0;

  @override
  void initState() {
    super.initState();
    guideOnce(context, Role.admin);
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final pending = st.sellers.where((s) => s.status == SellerStatus.pending).length;
    final open = st.reports.where((r) => r.status == 'open').length;
    final titles = [
      context.t('ရောင်းသူ စစ်ဆေးခြင်း', 'Seller checks'),
      context.t('တိုင်ကြားချက်များ', 'Reports'),
      context.t('Listing ကြေးများ', 'Listing fees'),
      context.t('စည်းမျဉ်း', 'Rules'),
    ];
    return HomeTab(
      goHome: () => setState(() => tab = 0),
      child: Scaffold(
        appBar: AppBar(
          title: Text('Admin · ${titles[tab]}'),
          actions: [
            IconButton(
              tooltip: context.t('စကားဝှက် ပြန်သတ်မှတ်ရန်', 'Reset a password'),
              onPressed: () => showAdminResetPassword(context),
              icon: const Icon(Icons.lock_reset_rounded),
            ),
            IconButton(tooltip: context.t('ထွက်မည်', 'Log out'), onPressed: () => st.chooseRole(null), icon: const Icon(Icons.logout_rounded)),
            const LangButton(),
          ],
        ),
        body: IndexedStack(index: tab, children: const [_Sellers(), _Reports(), _Fees(), _Rules()]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: [
            NavigationDestination(
              icon: Badge(isLabelVisible: pending > 0, label: Text('$pending'), child: const Icon(Icons.verified_user_outlined)),
              label: context.t('ရောင်းသူ', 'Sellers'),
            ),
            NavigationDestination(
              icon: Badge(isLabelVisible: open > 0, label: Text('$open'), child: const Icon(Icons.flag_outlined)),
              label: context.t('တိုင်ကြား', 'Reports'),
            ),
            const NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Fees'),
            NavigationDestination(icon: const Icon(Icons.rule_rounded), label: context.t('စည်းမျဉ်း', 'Rules')),
          ],
        ),
      ),
    );
  }
}

class _Sellers extends StatelessWidget {
  const _Sellers();
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final pend = st.sellers.where((s) => s.status == SellerStatus.pending).toList();
    final rest = st.sellers.where((s) => [SellerStatus.approved, SellerStatus.suspended, SellerStatus.rejected].contains(s.status)).toList();
    Widget doc(String? img, String label, IconData icon) => Expanded(
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: Container(
              decoration: BoxDecoration(color: const Color(0xFFEEF0E4), borderRadius: BorderRadius.circular(10)),
              clipBehavior: Clip.antiAlias,
              child: img != null
                  ? GestureDetector(
                      onTap: () => showDialog(
                        context: context,
                        builder: (_) => Dialog(
                          child: InteractiveViewer(child: Img64(img, fit: BoxFit.contain)),
                        ),
                      ),
                      child: Img64(img),
                    )
                  : Icon(icon, color: Brand.muted, size: 30),
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (pend.isEmpty) Banner2(context.t('စစ်ရန် မရှိပါ', 'No sellers waiting'), tone: Tone.ok),
        for (final s in pend)
          Builder(
            builder: (context) {
              final ck = st.adminChecks[s.id] ?? {};
              final all = ck['a'] == true && ck['b'] == true && ck['c'] == true;
              return Section(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: SellerAvatar(s),
                    title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('${s.owner} · ${s.city} · ${s.phone}\n${context.t('လျှောက်သည့်ရက်', 'Applied')} ${s.applied}'),
                    trailing: Tag(context.t('စောင့်ဆိုင်း', 'Pending'), colour: const Color(0xFFB07A00)),
                  ),
                  Row(
                    children: [
                      doc(s.docs['nrcf'], context.t('မှတ်ပုံတင် အရှေ့', 'NRC front'), Icons.badge_outlined),
                      const SizedBox(width: 8),
                      doc(s.docs['nrcb'], context.t('မှတ်ပုံတင် အနောက်', 'NRC back'), Icons.badge_outlined),
                    ],
                  ),
                  const SizedBox(height: 8),
                  for (final k in walletKinds)
                    if (s.wallet(k) != null || k == 'kpay' || k == 'wave')
                      KV(walletNames[k]!, s.wallet(k) == null ? '—' : '${s.wallet(k)!.phone} · ${s.wallet(k)!.name}'),
                  for (final (k, l) in [
                    ('a', context.t('မှတ်ပုံတင် ဓာတ်ပုံ ရှင်းလင်းပြီး ပိုင်ရှင်အမည် ကိုက်ညီသည်', 'NRC photos are clear and match the owner name')),
                    ('b', context.t('ဖုန်း OTP အတည်ပြုပြီး၊ wallet အမည် = မှတ်ပုံတင်အမည်', 'Phone OTP verified, wallet name matches NRC name')),
                    ('c', context.t('ဖုန်း/video ဖြင့် ဆက်သွယ်စစ်ဆေးပြီး', 'Phone or video call done')),
                  ])
                    Tick(ck[k] == true, (v) => st.setCheck(s.id, k, v), l),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: all
                              ? () {
                                  st.approve(s);
                                  toast(context, context.t('${s.name} ကို အတည်ပြုပြီး', '${s.name} approved'));
                                }
                              : null,
                          child: Text(context.t('အတည်ပြုမည်', 'Approve')),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Brand.red,
                            side: const BorderSide(color: Brand.red),
                          ),
                          onPressed: () => _reject(context, st, s),
                          child: Text(context.t('ငြင်းမည်', 'Reject')),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        const SizedBox(height: 8),
        Text(context.t('ရောင်းသူ အားလုံး', 'All sellers'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        for (final s in rest)
          Card(
            child: ListTile(
              leading: SellerAvatar(s, size: 40),
              title: Text(s.name),
              subtitle: Text(
                '${s.city} · ${st.products.where((p) => p.sellerId == s.id).length} ${context.t('ပစ္စည်း', 'products')}${s.listingsPaused ? ' · ${context.t('တင်ခွင့်ခေတ္တပိတ်', 'listing paused')}' : ''}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: context.t('စကားဝှက် ပြန်သတ်မှတ်ရန်', 'Reset password'),
                    onPressed: () => showAdminResetPassword(context, seller: s),
                    icon: const Icon(Icons.lock_reset_rounded),
                  ),
                  switch (s.status) {
                    SellerStatus.approved => TextButton(
                      onPressed: () => st.suspend(s, true),
                      child: Text(context.t('ပိတ်မည်', 'Suspend'), style: const TextStyle(color: Brand.red)),
                    ),
                    SellerStatus.suspended => TextButton(onPressed: () => st.suspend(s, false), child: Text(context.t('ပြန်ဖွင့်', 'Restore'))),
                    _ => Tag(context.t('ငြင်းထား', 'Rejected'), colour: Brand.muted),
                  },
                ],
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _reject(BuildContext context, AppState st, Seller s) async {
    final reason = TextEditingController(text: context.t('မှတ်ပုံတင် ဓာတ်ပုံ မရှင်းလင်းပါ', 'NRC photos are not clear'));
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(context.t('ငြင်းပယ်ရသည့် အကြောင်းရင်း', 'Reason for rejecting')),
        content: TextField(controller: reason, maxLines: 3),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(context.t('မလုပ်တော့ပါ', 'Cancel'))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Brand.red, minimumSize: const Size(64, 44)),
            onPressed: () => Navigator.pop(c, true),
            child: Text(context.t('ငြင်းမည်', 'Reject')),
          ),
        ],
      ),
    );
    if (ok == true) st.reject(s, reason.text.trim());
  }
}

class _Reports extends StatelessWidget {
  const _Reports();
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final open = st.reports.where((r) => r.status == 'open').toList();
    final done = st.reports.where((r) => r.status != 'open').toList();
    String reason(String r) => switch (r) {
      'scam' => context.t('လိမ်လည်မှု သံသယ', 'Possible scam'),
      'banned' => context.t('တားမြစ်ပစ္စည်း', 'Banned item'),
      'late' => context.t('မပို့/နောက်ကျ', 'Not delivered / late'),
      'wrong' => context.t('ပစ္စည်းမမှန်', 'Wrong item'),
      _ => context.t('အခြား', 'Other'),
    };
    String target(Report r) {
      if (r.aboutProduct) {
        final p = st.product(r.target);
        return p == null ? '—' : '${context.t('ပစ္စည်း', 'Product')}: ${productName(context, p)} (${st.seller(p.sellerId)?.name ?? ''})';
      }
      return '${context.t('ရောင်းသူ', 'Seller')}: ${st.seller(r.target)?.name ?? '—'}';
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (open.isEmpty) Banner2(context.t('ဖွင့်ထားသော တိုင်ကြားချက် မရှိပါ', 'No open reports'), tone: Tone.ok),
        for (final r in open)
          Section(
            title: '${r.id} · ${reason(r.reason)}',
            children: [
              Text(target(r), style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text('"${r.note}" · ${r.by} · ${r.date}', style: const TextStyle(color: Brand.muted)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (r.aboutProduct) OutlinedButton(onPressed: () => st.resolveReport(r, 'hide'), child: Text(context.t('ပစ္စည်းဖျောက်မည်', 'Hide product'))),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Brand.red,
                      side: const BorderSide(color: Brand.red),
                    ),
                    onPressed: () => st.resolveReport(r, 'suspend'),
                    child: Text(context.t('ရောင်းသူပိတ်မည်', 'Suspend seller')),
                  ),
                  TextButton(onPressed: () => st.resolveReport(r, 'dismiss'), child: Text(context.t('ပြဿနာမရှိ၊ ပိတ်မည်', 'Dismiss'))),
                ],
              ),
            ],
          ),
        if (done.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(context.t('ဖြေရှင်းပြီး', 'Closed'), style: const TextStyle(fontWeight: FontWeight.w700)),
          for (final r in done) ListTile(dense: true, contentPadding: EdgeInsets.zero, title: Text('${r.id} · ${target(r)}'), subtitle: Text(r.status)),
        ],
      ],
    );
  }
}

class _Fees extends StatelessWidget {
  const _Fees();
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final active = st.sellers.where((s) => [SellerStatus.approved, SellerStatus.suspended].contains(s.status)).toList();
    final running = active.fold(0, (a, s) => a + st.listedIn(s.id, st.month));
    final unpaid = st.invoices.where((i) => !i.paid).fold(0, (a, i) => a + i.amount);
    final closed = st.closedMonths.contains(st.month);
    final feeSwitch = Card(
      child: SwitchListTile(
        value: st.feesOn,
        onChanged: (v) async {
          if (v &&
              !await confirm(
                context,
                title: context.t('Listing ကြေး ဖွင့်မည်လား', 'Turn on the listing fee?'),
                body: context.t(
                  'ရောင်းသူများကို ၃၀ ရက် ကြိုတင် အသိပေးပြီး စည်းကမ်းချက် အသစ် ထုတ်ပြီးမှ ဖွင့်ပါ။',
                  'Tell sellers 30 days ahead and publish updated terms before you turn it on.',
                ),
                ok: context.t('ဖွင့်မည်', 'Turn on'),
              )) {
            return;
          }
          st.setFeesOn(v);
        },
        title: Text(context.t('Listing ကြေး ကောက်မည် (100 ကျပ်)', 'Charge listing fee (100 MMK)'), style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(st.feesOn ? context.t('ဖွင့်ထား', 'On') : context.t('ပိတ်ထား · ရောင်းချခြင်း အခမဲ့', 'Off · selling is free')),
      ),
    );
    if (!st.feesOn) {
      return ListView(padding: const EdgeInsets.all(16), children: [feeSwitch]);
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        feeSwitch,
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _Box(
                ks(context, running * 100),
                context.t('${monthName(st.month, true)} · $running ခု', '${monthName(st.month, false)} so far · $running'),
                Brand.green,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: _Box(ks(context, unpaid), context.t('မပေးရသေး', 'Unpaid invoices'), Brand.red)),
          ],
        ),
        const SizedBox(height: 12),
        Banner2(
          context.t(
            'ကြေးကို app အပြင်ဘက် (Zaeelink KBZPay merchant) သို့ ပေးခိုင်းပါ။ App ထဲတွင် ငွေပေးခလုတ် သို့မဟုတ် link မထည့်ပါ (Google Play payments policy)။',
            'Sellers pay outside the app, to the Zaeelink KBZPay merchant account. No pay button or link inside the app (Google Play payments policy).',
          ),
          tone: Tone.warn,
        ),
        if (!closed)
          Section(
            title: '${monthName(st.month, context.mm)} · ${context.t('ရေတွက်ဆဲ', 'running')}',
            children: [
              for (final s in active) KV(s.name, '${st.listedIn(s.id, st.month)} × 100 = ${ks(context, st.listedIn(s.id, st.month) * 100)}'),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () async {
                  if (await confirm(
                    context,
                    title: context.t('လပိတ်ပြီး ငွေတောင်းခံလွှာ ထုတ်မည်လား', 'Close the month and create invoices?'),
                    ok: context.t('ထုတ်မည်', 'Create'),
                  )) {
                    st.closeMonth();
                  }
                },
                child: Text(context.t('လပိတ်ပြီး ငွေတောင်းခံလွှာ ထုတ်မည် (demo)', 'Close month and create invoices (demo)')),
              ),
            ],
          ),
        Text('Invoices', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        for (final i in st.invoices.reversed)
          Builder(
            builder: (context) {
              final s = st.seller(i.sellerId)!;
              final text =
                  'Zaeelink invoice – ${s.name}\n${monthName(i.month, false)}: ${i.count} listings × 100 = ${digits(i.amount)} MMK\n'
                  'Please pay to Zaeelink KBZPay merchant (number on our Viber) and send the screenshot. Thank you.';
              return Section(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text('${s.name} · ${monthName(i.month, context.mm)}', style: const TextStyle(fontWeight: FontWeight.w700)),
                      ),
                      Tag(i.paid ? context.t('ပေးပြီး', 'Paid') : context.t('မပေးရသေး', 'Unpaid'), colour: i.paid ? Brand.green : Brand.red),
                    ],
                  ),
                  KV('${i.count} × 100', ks(context, i.amount), bold: true),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(minimumSize: const Size(40, 40)),
                        onPressed: () => copyText(context, text),
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        label: Text(context.t('စာကူးရန်', 'Copy text')),
                      ),
                      if (!i.paid)
                        FilledButton(
                          style: FilledButton.styleFrom(minimumSize: const Size(40, 40)),
                          onPressed: () => st.markPaid(i),
                          child: Text(context.t('ပေးပြီး', 'Mark paid')),
                        ),
                      if (!i.paid)
                        TextButton(
                          onPressed: () => st.pauseListings(s, !s.listingsPaused),
                          child: Text(s.listingsPaused ? context.t('တင်ခွင့်ပြန်ဖွင့်', 'Unpause listings') : context.t('တင်ခွင့်ခေတ္တပိတ်', 'Pause listings')),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
      ],
    );
  }
}

class _Box extends StatelessWidget {
  final String value, label;
  final Color colour;
  const _Box(this.value, this.label, this.colour);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: colour.withValues(alpha: .08),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: colour.withValues(alpha: .25)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          child: Text(
            value,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: colour),
          ),
        ),
        Text(label, style: const TextStyle(color: Brand.muted, fontSize: 12)),
      ],
    ),
  );
}

class _Rules extends StatelessWidget {
  const _Rules();
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    List<Widget> bullets(List<String> xs) => [
      for (final x in xs)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.check_circle_outline, size: 18, color: Brand.green),
              const SizedBox(width: 8),
              Expanded(child: Text(x)),
            ],
          ),
        ),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _SupportNumber(),
        Section(
          title: context.t('ငွေကြေး စည်းမျဉ်း', 'Money rules'),
          children: bullets([
            context.t('ဝယ်သူ → ရောင်းသူ wallet တိုက်ရိုက်။ Zaeelink က ငွေမကိုင်။', 'Buyer pays seller\'s wallet directly. Zaeelink holds no money.'),
            st.feesOn
                ? context.t('Listing ကြေး: ပစ္စည်းတစ်ခုတင်တိုင်း 100 ကျပ်၊ လစဉ် ငွေတောင်းခံလွှာ။', 'Listing fee: 100 MMK per product listed, monthly invoice.')
                : context.t('Listing ကြေး ပိတ်ထား: ရောင်းချခြင်း အခမဲ့ (Fees တွင် ဖွင့်နိုင်)။', 'Listing fee is off: selling is free (turn on in Fees).'),
            context.t('ပစ္စည်းဖျက်လည်း ထိုလ ကြေးမလျော့ (နမူနာ စည်းကမ်း)။', 'Deleting a product does not refund that month\'s fee (sample rule).'),
            context.t(
              'ငွေတောင်းခံလွှာ ၇ ရက်ကျော် မပေး → ပစ္စည်းအသစ်တင်ခွင့် ခေတ္တပိတ် (နမူနာ စည်းကမ်း)။',
              'Invoice unpaid after 7 days → new listings paused (sample rule).',
            ),
          ]),
        ),
        Section(
          title: context.t('တားမြစ်ပစ္စည်း စကားလုံးများ', 'Banned item keywords'),
          children: [
            Wrap(spacing: 6, runSpacing: 6, children: [for (final b in bannedWords) Tag(b, colour: Brand.red)]),
            const SizedBox(height: 8),
            Text(
              context.t('ပစ္စည်းတင်ချိန်တွင် ဤစကားလုံးများ ပါပါက ပိတ်သည်။', 'Listings containing these words are blocked when saved.'),
              style: const TextStyle(color: Brand.muted),
            ),
          ],
        ),
        Section(
          title: 'Google Play ${context.t('စစ်ရန်', 'checklist')}',
          children: bullets([
            context.t('App ထဲတွင် ကြေးပေးရန် ခလုတ်/link မရှိ', 'No in-app fee payment or link'),
            context.t('ရောင်းသူ အတည်ပြုခြင်း + တိုင်ကြားရန် ခလုတ်', 'Seller verification and report buttons'),
            context.t('"ရောင်းသူထံ တိုက်ရိုက်ပေး" သတိပေးချက်', '"Pay seller directly" warning at checkout'),
            context.t('App ထဲမှ အကောင့်ဖျက်နိုင်', 'In-app account deletion'),
            context.t('Privacy policy + Data safety form', 'Privacy policy and Data safety form'),
            context.t('Personal account: tester ၁၂ ယောက် × ၁၄ ရက်', 'Personal account: 12 testers × 14 days closed test'),
          ]),
        ),
        Section(
          title: context.t('အော်ဒါ အကျဉ်း', 'Orders overview'),
          children: [
            Text(
              context.t(
                'အော်ဒါ စုစုပေါင်း ${st.orders.length} ခု။ Zaeelink က ငွေမကိုင်သဖြင့် ငြင်းခုံမှုတွင် screenshot နှင့် မှတ်တမ်းကိုသာ ကြည့်သည်။',
                '${st.orders.length} orders in total. Zaeelink holds no money, so disputes are judged from screenshots and order logs only.',
              ),
            ),
          ],
        ),
        OutlinedButton.icon(
          onPressed: () => showGuide(context, Role.admin),
          icon: const Icon(Icons.menu_book_outlined),
          label: Text(context.t('အသုံးပြုနည်း', 'How to use')),
        ),
      ],
    );
  }
}

/// Admin sets the help phone/Viber number that users see on "Forgot password" and in Help.
class _SupportNumber extends StatefulWidget {
  const _SupportNumber();
  @override
  State<_SupportNumber> createState() => _SupportNumberState();
}

class _SupportNumberState extends State<_SupportNumber> {
  late final c = TextEditingController(text: AppScope.read(context).supportPhone);
  @override
  Widget build(BuildContext context) => Section(
    title: context.t('အကူအညီ ဖုန်း / Viber', 'Help phone / Viber'),
    children: [
      Text(
        context.t('စကားဝှက်မေ့သူများနှင့် အကူအညီလိုသူများ ဤနံပါတ်ကို မြင်ရပါမည်။', 'Users see this number on "Forgot password" and in Help.'),
        style: const TextStyle(color: Brand.muted),
      ),
      const SizedBox(height: 8),
      Field(context.t('ဖုန်းနံပါတ် (09… သို့မဟုတ် +65…)', 'Phone number (09… or +65…)'), c, keyboard: TextInputType.phone),
      Align(
        alignment: Alignment.centerRight,
        child: FilledButton(
          onPressed: () {
            if (okOr(context, AppScope.read(context).setSupportPhone(c.text))) toast(context, context.t('သိမ်းပြီး', 'Saved'));
          },
          child: Text(context.t('သိမ်းမည်', 'Save')),
        ),
      ),
    ],
  );
}
