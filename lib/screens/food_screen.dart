import 'package:fluent_ui/fluent_ui.dart';
import 'package:provider/provider.dart';
import '../services/food_service.dart';
import '../state/app_state.dart';

class FoodScreen extends StatefulWidget {
  const FoodScreen({super.key});
  @override
  State<FoodScreen> createState() => _FoodScreenState();
}

class _FoodScreenState extends State<FoodScreen> {
  String meal = 'breakfast';
  String query = '';
  List results = [];

  void _search(String q) {
    setState(() {
      query = q;
      results = FoodService.search(q);
    });
  }

  Future<void> _addSample(BuildContext ctx, String meal, dynamic item) async {
    final controller = TextEditingController(text: '100');
    final grams = await showDialog<double>(
      context: ctx,
      builder: (c) => ContentDialog(
        title: const Text('Enter grams'),
        content: TextBox(controller: controller),
        actions: [
          Button(child: const Text('Cancel'), onPressed: () => Navigator.pop(c)),
          FilledButton(child: const Text('Add'), onPressed: () => Navigator.pop(c, double.tryParse(controller.text) ?? 100)),
        ],
      ),
    );
    if (grams != null) Provider.of<AppState>(context, listen: false).addFood(meal, item, grams);
  }

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);
    return NavigationView(
      content: ScaffoldPage(
        header: const PageHeader(title: Text('Food')),
        content: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              ComboBox<String>(
                value: meal,
                items: ['breakfast', 'lunch', 'dinner', 'supper'].map((m) => ComboBoxItem(value: m, child: Text(m))).toList(),
                onChanged: (v) => setState(() => meal = v ?? meal),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Search'),
                  const SizedBox(height: 6),
                  TextBox(placeholder: 'Search...', onChanged: _search),
                ]),
              ),
              const SizedBox(width: 8),
              Button(child: const Text('Search'), onPressed: () => _search(query)),
            ]),
            const SizedBox(height: 12),

            if (results.isEmpty)
              Wrap(
                spacing: 8,
                children: FoodService.sample.map((s) => Button(child: Text(s.name), onPressed: () => _addSample(context, meal, s))).toList(),
              )
            else
              SizedBox(
                height: 200,
                child: ListView.builder(
                  itemCount: results.length,
                  itemBuilder: (c, i) {
                    final item = results[i];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: Row(
                          children: [
                            Expanded(child: Text(item.name)),
                            Text('${item.kcalPer100g.toStringAsFixed(0)} kcal/100g'),
                            const SizedBox(width: 8),
                            Button(child: const Text('Add'), onPressed: () => _addSample(context, meal, item)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

            const SizedBox(height: 12),
            const Text('Meals', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                children: ['breakfast', 'lunch', 'dinner', 'supper'].map((m) {
                  final list = state.meals[m] ?? [];
                  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(m[0].toUpperCase() + m.substring(1), style: const TextStyle(fontWeight: FontWeight.w600)),
                    if (list.isEmpty)
                      const Text('— empty —', style: TextStyle(color: Colors.grey))
                    else
                      Column(
                        children: list.asMap().entries.map((e) {
                          final idx = e.key;
                          final rec = e.value;
                          final item = rec['item'];
                          final grams = rec['grams'];
                          return Card(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              child: Row(
                                children: [
                                  Expanded(child: Text(item.name)),
                                  Text('${grams.toStringAsFixed(0)} g — ${(grams / 100.0 * item.kcalPer100g).toStringAsFixed(0)} kcal'),
                                  const SizedBox(width: 8),
                                  Button(child: const Icon(FluentIcons.delete), onPressed: () => state.removeFood(m, idx)),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      )
                  ]);
                }).toList(),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
