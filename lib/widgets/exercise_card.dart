import 'package:flutter/material.dart';
import '../models/exercise_entry.dart';

class ExerciseCard extends StatelessWidget {
  final ExerciseEntry entry;
  final double burned;
  const ExerciseCard({super.key, required this.entry, required this.burned});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Theme.of(context).canvasColor, borderRadius: BorderRadius.circular(12)),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(entry.activity, style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
          const SizedBox(height: 6),
          Text('${entry.minutes.toInt()} min • MET ${entry.met.toStringAsFixed(2)}${entry.distanceKm > 0 ? ' • ${entry.distanceKm} km' : ''}', style: TextStyle(color: Colors.white70, fontSize: 12)),
        ]),
        Text('${burned.toStringAsFixed(0)} kcal', style: TextStyle(fontWeight: FontWeight.w700)),
      ]),
    );
  }
}
