import 'package:flutter/material.dart';

class BottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onSelected;
  const BottomNav({super.key, required this.currentIndex, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    Widget item(IconData icon, String label, int idx) {
      final sel = idx == currentIndex;
      return GestureDetector(
        onTap: () => onSelected(idx),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: sel ? 10 : 8),
          decoration: BoxDecoration(color: sel ? primary.withOpacity(0.12) : Colors.transparent, borderRadius: BorderRadius.circular(12)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(icon, color: sel ? primary : Colors.white70), const SizedBox(height: 4), Text(label, style: TextStyle(fontSize: 12, color: sel ? primary : Colors.white70))]),
        ),
      );
    }

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(color: Theme.of(context).canvasColor, border: Border(top: BorderSide(color: Colors.white.withOpacity(0.03)))),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [item(Icons.fastfood, 'Food', 0), item(Icons.fitness_center, 'Exercise', 1), item(Icons.person, 'User', 2)]),
      ),
    );
  }
}
