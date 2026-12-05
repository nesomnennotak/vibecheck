import 'package:material_ui/material_ui.dart';

import '../models/vibe.dart';

/// Анимированная шкала совпадения с вайбом.
class VibeBar extends StatelessWidget {
  const VibeBar({
    super.key,
    required this.item,
    required this.isLeader,
    this.delay = Duration.zero,
  });

  final ScoredVibe item;
  final bool isLeader;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final accent = item.vibe.accent;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(item.vibe.emoji, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.vibe.name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isLeader ? FontWeight.w700 : FontWeight.w500,
                    color: isLeader ? Colors.white : Colors.white70,
                  ),
                ),
              ),
              Text(
                '${item.percent.round()}%',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isLeader ? accent : Colors.white54,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: item.percent / 100),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 8,
                backgroundColor: Colors.white10,
                valueColor: AlwaysStoppedAnimation(accent),
              ),
            ),
          ),
        ],
      ),
    );
  }
}