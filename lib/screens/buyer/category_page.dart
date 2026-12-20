import 'package:material_ui/material_ui.dart';

import '../../app_state.dart';
import '../../data/catalog.dart';
import '../../l10n.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import 'home.dart';

/// Category tab: departments on the left, their sub-categories on the right.
class CategoryPage extends StatefulWidget {
  final VoidCallback openHome;
  const CategoryPage({super.key, required this.openHome});
  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  String dept = departments.first.id;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final d = deptOf(dept);
    void pick({String sub = ''}) {
      s.browse(dept: d.id, sub: sub);
      widget.openHome();
    }

    int count(bool Function(dynamic) test) => s.products.where((p) => s.visible(p) && test(p)).length;

    return Scaffold(
      appBar: AppBar(title: Text(context.t('အမျိုးအစားများ', 'Categories')), actions: const [LangButton()]),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 104,
            color: Brand.bg,
            child: ListView(
              children: [
                for (final x in departments)
                  InkWell(
                    onTap: () => setState(() => dept = x.id),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                      decoration: BoxDecoration(
                        color: x.id == dept ? Colors.white : null,
                        border: Border(left: BorderSide(color: x.id == dept ? Brand.green : Colors.transparent, width: 4)),
                      ),
                      child: Column(
                        children: [
                          Icon(x.icon, color: x.id == dept ? x.colour : Brand.muted),
                          const SizedBox(height: 4),
                          Text(
                            context.mm ? x.mm : x.en,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: x.id == dept ? FontWeight.w800 : FontWeight.w500,
                              color: x.id == dept ? Brand.ink : Brand.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              color: Colors.white,
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  InkWell(
                    onTap: () => pick(),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: LinearGradient(colors: [d.colour, Color.lerp(d.colour, Colors.black, .3)!]),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              context.t('${d.mm} အားလုံး ကြည့်ရန်', 'See all in ${d.en}'),
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15),
                            ),
                          ),
                          Text(
                            '${count((p) => s.inDept(p, d))}',
                            style: const TextStyle(color: Brand.gold, fontWeight: FontWeight.w800),
                          ),
                          const Icon(Icons.chevron_right, color: Colors.white),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    children: [
                      for (final x in d.subs)
                        Builder(
                          builder: (_) {
                            final p = s.products.where((p) => s.visible(p) && p.sub == x.id && p.photos.isNotEmpty).firstOrNull;
                            return RoundTile(
                              context.mm ? x.mm : x.en,
                              x.icon,
                              d.colour,
                              p == null ? null : ProductImage(p, radius: 0),
                              () => pick(sub: x.id),
                              width: 88,
                            );
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
