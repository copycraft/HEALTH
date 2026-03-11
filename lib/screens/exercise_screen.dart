import 'dart:math';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../services/met_service.dart';
import '../models/exercise_entry.dart';

class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen({super.key});
  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  final activities = ['Walking', 'Running', 'Cycling', 'Rowing', 'Canoeing', 'Swimming', 'Other'];
  String selected = 'Walking';
  bool usingDistance = true;
  double distanceKm = 2.0;
  int minutes = 30;
  double speedKmh = 4.0;
  double manualMet = 3.0;
  double goalCalories = 400.0;

  double computeSpeedKmh() {
    final hrs = max(0.0001, minutes / 60.0);
    return usingDistance ? (distanceKm / hrs) : speedKmh;
  }

  double get effectiveMet => MetService.metFor(selected, computeSpeedKmh(), manual: manualMet);

  void addExercise(AppState state) {
    final entry = ExerciseEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      activity: selected,
      met: effectiveMet,
      minutes: minutes.toDouble(),
      distanceKm: usingDistance ? distanceKm : 0.0,
    );
    state.addExercise(entry);
  }

  Widget labeledInput(String label, Widget child) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label),
      const SizedBox(height: 6),
      child,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);
    final totalBurned = state.totalExerciseCaloriesBurned();

    return NavigationView(
      content: ScaffoldPage(
        header: const PageHeader(title: Text('Exercise')),
        content: Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Wrap(spacing: 16, runSpacing: 12, children: [
                SizedBox(
                  width: 240,
                  height: 180,
                  child: Card(
                    child: Center(
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text(totalBurned.toStringAsFixed(0) + ' kcal', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Text('goal ${goalCalories.toInt()} kcal', style: const TextStyle(color: Colors.grey)),
                      ]),
                    ),
                  ),
                ),
                SizedBox(
                  width: 520,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          const Text('Activity', style: TextStyle(fontWeight: FontWeight.w700)),
                          const Spacer(),
                          ComboBox<String>(
                            value: selected,
                            items: activities.map((a) => ComboBoxItem(value: a, child: Text(a))).toList(),
                            onChanged: (v) => setState(() => selected = v ?? selected),
                          ),
                        ]),
                        const SizedBox(height: 10),
                        Row(children: [
                          ToggleSwitch(checked: usingDistance, content: const Text('Distance'), onChanged: (v) => setState(() => usingDistance = v)),
                          const SizedBox(width: 8),
                          ToggleSwitch(checked: !usingDistance, content: const Text('Speed'), onChanged: (v) => setState(() => usingDistance = !v)),
                        ]),
                        const SizedBox(height: 8),
                        if (usingDistance)
                          Row(children: [
                            Expanded(
                              child: labeledInput(
                                'Distance (km)',
                                TextBox(
                                  placeholder: distanceKm.toString(),
                                  keyboardType: TextInputType.number,
                                  onChanged: (v) => setState(() => distanceKm = double.tryParse(v) ?? distanceKm),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            SizedBox(
                              width: 120,
                              child: labeledInput(
                                'Minutes',
                                TextBox(
                                  placeholder: minutes.toString(),
                                  keyboardType: TextInputType.number,
                                  onChanged: (v) => setState(() => minutes = int.tryParse(v) ?? minutes),
                                ),
                              ),
                            ),
                          ])
                        else
                          Row(children: [
                            Expanded(
                              child: labeledInput(
                                'Speed (km/h)',
                                TextBox(
                                  placeholder: speedKmh.toString(),
                                  keyboardType: TextInputType.number,
                                  onChanged: (v) => setState(() => speedKmh = double.tryParse(v) ?? speedKmh),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            SizedBox(
                              width: 120,
                              child: labeledInput(
                                'Minutes',
                                TextBox(
                                  placeholder: minutes.toString(),
                                  keyboardType: TextInputType.number,
                                  onChanged: (v) => setState(() => minutes = int.tryParse(v) ?? minutes),
                                ),
                              ),
                            ),
                          ]),
                        const SizedBox(height: 10),
                        Button(child: const Text('Add exercise'), onPressed: () => addExercise(state)),
                        const SizedBox(height: 8),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            const Text('MET (est)', style: TextStyle(color: Colors.grey)),
                            Text(effectiveMet.toStringAsFixed(2), style: const TextStyle(fontWeight: FontWeight.w700)),
                          ]),
                          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                            const Text('Calories (est)', style: TextStyle(color: Colors.grey)),
                            Text((MetService.calories(effectiveMet, state.weightKg, minutes.toDouble())).toStringAsFixed(0) + ' kcal', style: const TextStyle(fontWeight: FontWeight.w700)),
                          ]),
                        ]),
                      ]),
                    ),
                  ),
                ),
              ]),

              const SizedBox(height: 16),
              const Text('History', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              if (state.exerciseHistory.isEmpty)
                const Center(child: Padding(padding: EdgeInsets.all(12), child: Text('No exercises yet', style: TextStyle(color: Colors.grey))))
              else
                Column(
                  children: state.exerciseHistory.map((e) {
                    final burned = e.met * state.weightKg * (e.minutes / 60.0);
                    return Card(
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            child: Row(
                              children: [
                                Expanded(child: Text(e.activity, style: const TextStyle(fontWeight: FontWeight.w600))),
                                Text('${burned.toStringAsFixed(0)} kcal'),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            child: Row(
                              children: [
                                Text('${e.minutes.toInt()} min • MET ${e.met.toStringAsFixed(2)}'),
                                if (e.distanceKm > 0) ...[
                                  const SizedBox(width: 8),
                                  Text('• ${e.distanceKm} km'),
                                ]
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}
