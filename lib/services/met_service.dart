import 'dart:math';

class MetService {
  static final List<List<double>> walking = [
    [2.0, 2.0],
    [3.0, 2.3],
    [4.0, 2.8],
    [5.0, 3.5],
    [6.0, 4.3],
  ];

  static final List<List<double>> running = [
    [6.0, 7.0],
    [8.0, 8.3],
    [10.0, 9.8],
    [12.0, 11.0],
    [14.0, 12.0],
  ];

  static final List<List<double>> cycling = [
    [10.0, 4.0],
    [15.0, 6.8],
    [20.0, 8.0],
    [25.0, 10.0],
  ];

  static final List<List<double>> rowing = [
    [3.0, 4.0],
    [5.0, 6.5],
    [7.0, 8.5],
    [10.0, 10.5],
  ];

  static final List<List<double>> canoeing = [
    [2.0, 3.0],
    [4.0, 4.5],
    [6.0, 6.0],
  ];

  static final List<List<double>> swimming = [
    [1.0, 6.0],
    [2.0, 8.0],
    [3.0, 10.0],
    [4.0, 11.5],
  ];

  static double _interp(List<List<double>> t, double speed) {
    if (t.isEmpty) return 3.0;
    if (speed <= t.first[0]) return t.first[1];
    if (speed >= t.last[0]) return t.last[1];
    for (var i = 0; i < t.length - 1; i++) {
      final a = t[i];
      final b = t[i + 1];
      if (speed >= a[0] && speed <= b[0]) {
        final frac = (speed - a[0]) / (b[0] - a[0]);
        return a[1] + frac * (b[1] - a[1]);
      }
    }
    return t.last[1];
  }

  static double metFor(String activity, double speedKmh, {double manual = 3.0}) {
    switch (activity.toLowerCase()) {
      case 'walking':
        return _interp(walking, speedKmh);
      case 'running':
        return _interp(running, speedKmh);
      case 'cycling':
        return _interp(cycling, speedKmh);
      case 'rowing':
        return _interp(rowing, speedKmh);
      case 'canoeing':
      case 'kayaking':
        return _interp(canoeing, speedKmh);
      case 'swimming':
        return _interp(swimming, speedKmh);
      default:
        return max(0.1, manual);
    }
  }

  static double calories(double met, double weightKg, double minutes) {
    return met * weightKg * (minutes / 60.0);
  }
}
