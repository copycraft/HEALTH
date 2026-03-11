import 'package:fluent_ui/fluent_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math';

void main() {
  runApp(const HealthApp());
}

class HealthApp extends StatelessWidget {
  const HealthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return FluentApp(
      debugShowCheckedModeBanner: false,
      title: 'Health Calculator',
      theme: FluentThemeData(
        brightness: Brightness.dark,
        accentColor: Colors.red,
        fontFamily: GoogleFonts.ibmPlexMono().fontFamily,
      ),
      builder: (context, child) {
        // Force IBM Plex Mono everywhere
        return DefaultTextStyle(
          style: GoogleFonts.ibmPlexMono(),
          child: child!,
        );
      },
      home: const MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final weight = TextEditingController();
  final height = TextEditingController();
  final age = TextEditingController();
  final waist = TextEditingController();
  final neck = TextEditingController();

  String gender = "male";
  double activityMultiplier = 1.55;

  Map<String, double> results = {};

  void calculate() {
    final w = double.tryParse(weight.text) ?? 0;
    final h = double.tryParse(height.text) ?? 0;
    final a = double.tryParse(age.text) ?? 0;
    final waistCm = double.tryParse(waist.text) ?? 0;
    final neckCm = double.tryParse(neck.text) ?? 0;

    if (w <= 0 || h <= 0 || a <= 0) return;

    final heightM = h / 100;

    // BMI
    final bmi = w / (heightM * heightM);

    // BMR (Mifflin-St Jeor)
    final bmr = gender == "male"
        ? 10 * w + 6.25 * h - 5 * a + 5
        : 10 * w + 6.25 * h - 5 * a - 161;

    // TDEE
    final tdee = bmr * activityMultiplier;

    // Ideal Weight (Devine)
    final idealWeight = gender == "male"
        ? 50 + 2.3 * ((h / 2.54) - 60)
        : 45.5 + 2.3 * ((h / 2.54) - 60);

    // Body Fat % (US Navy, male only here)
    double bodyFat = 0;
    if (gender == "male" && waistCm > 0 && neckCm > 0 && waistCm > neckCm) {
      bodyFat =
          86.010 * log(waistCm - neckCm) / ln10 -
              70.041 * log(h) / ln10 +
              36.76;
    }

    // FFMI
    final leanMass = w * (1 - bodyFat / 100);
    final ffmi = leanMass / (heightM * heightM);

    // EER
    final eer = gender == "male"
        ? 662 -
        (9.53 * a) +
        activityMultiplier * ((15.91 * w) + (539.6 * heightM))
        : 354 -
        (6.91 * a) +
        activityMultiplier * ((9.36 * w) + (726 * heightM));

    // Macro split 40/30/30
    final protein = (tdee * 0.30) / 4;
    final carbs = (tdee * 0.40) / 4;
    final fats = (tdee * 0.30) / 9;

    setState(() {
      results = {
        "BMI": bmi,
        "BMR": bmr,
        "TDEE": tdee,
        "Body Fat %": bodyFat,
        "Ideal Weight (kg)": idealWeight,
        "FFMI": ffmi,
        "EER": eer,
        "Protein (g)": protein,
        "Carbs (g)": carbs,
        "Fats (g)": fats,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return NavigationView(
      content: ScaffoldPage(
        header: const PageHeader(
          title: Text("Health Metrics Setup"),
        ),
        content: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 20,
                runSpacing: 20,
                children: [
                  buildInput("Weight (kg)", weight),
                  buildInput("Height (cm)", height),
                  buildInput("Age", age),
                  buildInput("Waist (cm)", waist),
                  buildInput("Neck (cm)", neck),
                ],
              ),

              const SizedBox(height: 20),

              ComboBox<String>(
                value: gender,
                items: const [
                  ComboBoxItem(value: "male", child: Text("Male")),
                  ComboBoxItem(value: "female", child: Text("Female")),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => gender = value);
                  }
                },
              ),

              const SizedBox(height: 20),

              Text(
                  "Activity Multiplier: ${activityMultiplier.toStringAsFixed(2)}"),

              Slider(
                value: activityMultiplier,
                min: 1.2,
                max: 1.9,
                divisions: 7,
                onChanged: (value) {
                  setState(() => activityMultiplier = value);
                },
              ),

              const SizedBox(height: 20),

              FilledButton(
                onPressed: calculate,
                child: const Text("Calculate"),
              ),

              const SizedBox(height: 40),

              if (results.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: results.entries
                      .map(
                        (e) => Padding(
                      padding:
                      const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        "${e.key}: ${e.value.toStringAsFixed(2)}",
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  )
                      .toList(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildInput(String label, TextEditingController controller) {
    return SizedBox(
      width: 220,
      child: TextBox(
        controller: controller,
        keyboardType: TextInputType.number,
      ),
    );
  }
}
