import 'package:fluent_ui/fluent_ui.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _form = GlobalKey<FormState>();

  late final TextEditingController _weightCtrl;
  late final TextEditingController _heightCtrl;
  late final TextEditingController _ageCtrl;
  late final TextEditingController _waistCtrl;
  late final TextEditingController _neckCtrl;
  late final TextEditingController _hipCtrl;

  String sex = 'male';
  String activity = 'lightlyActive';
  String goal = 'maintain';

  @override
  void initState() {
    super.initState();
    _weightCtrl = TextEditingController(text: '75'); // prefilled example
    _heightCtrl = TextEditingController(text: '175'); // prefilled example
    _ageCtrl = TextEditingController(text: '30'); // prefilled example
    _waistCtrl = TextEditingController(text: '');
    _neckCtrl = TextEditingController(text: '');
    _hipCtrl = TextEditingController(text: '');
  }

  @override
  void dispose() {
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _ageCtrl.dispose();
    _waistCtrl.dispose();
    _neckCtrl.dispose();
    _hipCtrl.dispose();
    super.dispose();
  }

  void _saveAndReturn(BuildContext context) {
    final state = Provider.of<AppState>(context, listen: false);

    final weight = double.tryParse(_weightCtrl.text) ?? 75;
    final height = double.tryParse(_heightCtrl.text) ?? 175;
    final age = int.tryParse(_ageCtrl.text) ?? 30;
    final waist = double.tryParse(_waistCtrl.text) ?? 0;
    final neck = double.tryParse(_neckCtrl.text) ?? 0;
    final hip = double.tryParse(_hipCtrl.text) ?? 0;

    state.setProfile(
      weightKg: weight,
      heightCm: height,
      age: age,
      sex: sex == 'male' ? Sex.male : Sex.female,
      activityLevel: ActivityLevel.values.firstWhere((e) => e.toString().contains(activity)),
      goal: goal == 'loss' ? Goal.loss : (goal == 'gain' ? Goal.gain : Goal.maintain),
      waistCm: waist > 0 ? waist : null,
      neckCm: neck > 0 ? neck : null,
      hipCm: hip > 0 ? hip : null,
    );

    // Return to main screen
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Widget labeled(String label, Widget widget) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label),
      const SizedBox(height: 6),
      widget,
    ]);
  }

  Widget buildNumberBox(TextEditingController controller, String placeholder) {
    return TextBox(
      controller: controller,
      placeholder: placeholder,
      keyboardType: TextInputType.number,
    );
  }

  @override
  Widget build(BuildContext context) {
    return NavigationView(
      content: ScaffoldPage(
        header: const PageHeader(title: Text('Setup profile')),
        content: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _form,
            child: ListView(
              children: [
                labeled('Weight (kg)', buildNumberBox(_weightCtrl, 'e.g. 75')),
                const SizedBox(height: 8),
                labeled('Height (cm)', buildNumberBox(_heightCtrl, 'e.g. 175')),
                const SizedBox(height: 8),
                labeled('Age', buildNumberBox(_ageCtrl, 'e.g. 30')),
                const SizedBox(height: 8),

                labeled(
                  'Sex',
                  ComboBox<String>(
                    value: sex,
                    items: const [
                      ComboBoxItem(value: 'male', child: Text('Male')),
                      ComboBoxItem(value: 'female', child: Text('Female')),
                    ],
                    onChanged: (v) => setState(() => sex = v ?? sex),
                  ),
                ),
                const SizedBox(height: 8),

                labeled(
                  'Activity level',
                  ComboBox<String>(
                    value: activity,
                    items: const [
                      ComboBoxItem(value: 'sedentary', child: Text('Sedentary')),
                      ComboBoxItem(value: 'lightlyActive', child: Text('Lightly active')),
                      ComboBoxItem(value: 'moderatelyActive', child: Text('Moderately active')),
                      ComboBoxItem(value: 'veryActive', child: Text('Very active')),
                      ComboBoxItem(value: 'extraActive', child: Text('Extra active')),
                    ],
                    onChanged: (v) => setState(() => activity = v ?? activity),
                  ),
                ),
                const SizedBox(height: 8),

                labeled(
                  'Goal',
                  ComboBox<String>(
                    value: goal,
                    items: const [
                      ComboBoxItem(value: 'loss', child: Text('Lose weight')),
                      ComboBoxItem(value: 'maintain', child: Text('Maintain')),
                      ComboBoxItem(value: 'gain', child: Text('Gain weight')),
                    ],
                    onChanged: (v) => setState(() => goal = v ?? goal),
                  ),
                ),
                const SizedBox(height: 12),

                const Text('Optional body measurements (for Navy BF)'),
                const SizedBox(height: 8),

                labeled('Waist (cm)', buildNumberBox(_waistCtrl, 'Optional, e.g. 80')),
                const SizedBox(height: 8),
                labeled('Neck (cm)', buildNumberBox(_neckCtrl, 'Optional, e.g. 40')),
                const SizedBox(height: 8),
                labeled('Hip (cm) — females only', buildNumberBox(_hipCtrl, 'Optional, e.g. 95')),
                const SizedBox(height: 16),

                Button(
                  child: const Text('Calculate / Save'),
                  onPressed: () => _saveAndReturn(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
