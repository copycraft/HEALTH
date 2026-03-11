class ExerciseEntry {
  final String id;
  final String activity;
  final double met;
  final double minutes;
  final double distanceKm;
  final DateTime time;

  ExerciseEntry({
    required this.id,
    required this.activity,
    required this.met,
    required this.minutes,
    required this.distanceKm,
    DateTime? time,
  }) : time = time ?? DateTime.now();
}
