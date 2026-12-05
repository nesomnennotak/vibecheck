import 'dart:ui';

/// Категория вайба в каталоге приложения.
class VibeCategory {
  const VibeCategory({
    required this.id,
    required this.name,
    required this.emoji,
    required this.tagline,
    required this.description,
    required this.accent,
  });

  final String id;
  final String name;
  final String emoji;
  final String tagline;
  final String description;

  /// Акцентный цвет для UI.
  final Color accent;
}

/// Вайб с процентом совпадения после анализа.
class ScoredVibe {
  const ScoredVibe({required this.vibe, required this.percent});

  final VibeCategory vibe;
  final double percent;
}

/// Полный результат анализа одного фото.
class VibeResult {
  const VibeResult({
    required this.top,
    required this.ranking,
    required this.palette,
    required this.traits,
    required this.createdAt,
  });

  /// Победитель анализа.
  final ScoredVibe top;

  /// Топ-5 вайбов по убыванию совпадения.
  final List<ScoredVibe> ranking;

  /// Доминантная палитра кадра.
  final List<Color> palette;

  /// Замеченные особенности кадра («тёплая палитра», «глубокие тени»...).
  final List<String> traits;

  final DateTime createdAt;

  int get scorePercent => top.percent.round();
}