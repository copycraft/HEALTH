// Placeholders & notes for fitness integration
// Use packages such as 'health' (https://pub.dev/packages/health) for Google Fit / Apple Health
// This file contains stubs where you can add syncing later.

class FitService {
  // Example stubs:
  static Future<bool> requestPermissions() async {
    // implement using health package
    return false;
  }

  static Future<void> syncExerciseData() async {
    // push exercise entries to Google Fit / Apple Health
  }

  static Future<void> readStepCount() async {
    // read steps
  }
}
