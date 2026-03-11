import 'package:fluent_ui/fluent_ui.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import 'onboarding_screen.dart';

class UserScreen extends StatelessWidget {
  const UserScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);
    final bfNavy = state.bodyFatPercentNavy;
    final bf = (bfNavy.isFinite && !bfNavy.isNaN) ? bfNavy : state.bodyFatPercent;
    final macros = state.macroRecommendation();

    return NavigationView(
      content: ScaffoldPage(
        header: const PageHeader(title: Text('Profile & Metrics')),
        content: Padding(
          padding: const EdgeInsets.all(16),
          child: ListView(children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(child: Text('Weight: ${state.weightKg.toStringAsFixed(1)} kg')),
                    Text('Height: ${state.heightCm.toStringAsFixed(0)} cm • Age: ${state.age}'),
                    const SizedBox(width: 12),
                    Button(child: const Text('Edit'), onPressed: () => Navigator.of(context).push(FluentPageRoute(builder: (_) => const OnboardingScreen()))),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [
              _row('BMI', state.bmi.toStringAsFixed(1)),
              _row('BMR (kcal/day)', state.bmr.toStringAsFixed(0)),
              _row('TDEE (est)', state.tdee.toStringAsFixed(0)),
              _row('Body fat %', bf.isFinite ? bf.toStringAsFixed(1) : '—'),
              _row('Ideal weight (Devine)', '${state.idealWeightDevine.toStringAsFixed(1)} kg'),
              _row('Ideal weight (BMI 22.5)', '${state.idealWeightBmi22.toStringAsFixed(1)} kg'),
              _row('FFMI', state.ffmi.toStringAsFixed(2)),
              _row('EER (est)', state.eer.toStringAsFixed(0)),
            ]))),
            const SizedBox(height: 12),
            Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [
              Text('Macro recommendation: ${macros['kcal'].toStringAsFixed(0)} kcal/day', style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text('Protein ${(macros['protein_pct'] * 100).toStringAsFixed(0)}% → ${macros['protein_g'].toStringAsFixed(0)} g'),
              Text('Fat ${(macros['fat_pct'] * 100).toStringAsFixed(0)}% → ${macros['fat_g'].toStringAsFixed(0)} g'),
              Text('Carbs ${(macros['carb_pct'] * 100).toStringAsFixed(0)}% → ${macros['carb_g'].toStringAsFixed(0)} g'),
            ]))),
          ]),
        ),
      ),
    );
  }

  Widget _row(String k, String v) => Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(k), Text(v, style: const TextStyle(fontWeight: FontWeight.w700))]));
}
