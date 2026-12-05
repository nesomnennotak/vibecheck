import 'dart:math' as math;

import '../models/vibe.dart';
import 'image_features.dart';
import 'vibe_catalog.dart';

/// Движок: переводит фичи кадра в проценты совпадения с каждым вайбом.
///
/// Скоринг гауссовский: для каждой фичи считаем exp(-((x-mu)^2)/(2*sigma^2)),
/// усредняем с весами и нормализуем на лучший вайб (он получает 100%).
class VibeEngine {
  const VibeEngine();

  /// Базовый «допуск» по фичам.
  static const double _sigma = 0.22;

  /// У tighter-допуск для отличительных фич.
  static const double _greenSigma = 0.18;
  static const double _blueSigma = 0.18;
  static const double _vividSigma = 0.16;

  /// Весь каталог вайбов.
  List<VibeCategory> get catalog =>
      kVibeCatalog.map((d) => d.category).toList(growable: false);

  /// Скоринг кадра по всем вайбам.
  ///
  /// Возвращает список [ScoredVibe], отсортированный по убыванию совпадения;
  /// у победителя percent = 100.
  List<ScoredVibe> score(ImageFeatures features) {
    final values = features.toMap();
    final rawScores = <VibeDefinition, double>{};

    for (final definition in kVibeCatalog) {
      final p = definition.profile;
      var weightedSum = 0.0;
      var weightTotal = 0.0;

      void add(String key, double expected, double sigma, double weight) {
        final value = values[key];
        if (value == null) return;
        final z = (value - expected) / sigma;
        weightedSum += weight * math.exp(-0.5 * z * z);
        weightTotal += weight;
      }

      // Базовые фичи.
      add('brightness', p.brightness, _sigma, 1.0);
      add('contrast', p.contrast, _sigma, 1.2);
      add('saturation', p.saturation, _sigma, 1.0);
      add('warmth', p.warmth, _sigma, 1.2);
      add('colorfulness', p.colorfulness, _sigma, 1.0);
      add('complexity', p.complexity, _sigma, 1.0);
      // Отличительные фичи с более узким допуском и большим весом.
      add('green', p.green, _greenSigma, 1.4);
      add('blue', p.blue, _blueSigma, 1.4);
      add('shadow', p.shadow, _sigma, 1.0);
      add('vivid', p.vivid, _vividSigma, 1.3);

      final score = weightTotal == 0 ? 0.0 : weightedSum / weightTotal;
      rawScores[definition] = score;
    }

    final maxScore = rawScores.values.fold<double>(
      0.0,
      (a, b) => a > b ? a : b,
    );

    if (maxScore <= 0) {
      // Вырожденный случай: все вайбы получают равную долю.
      final equal = 100 / kVibeCatalog.length;
      return [
        for (final d in kVibeCatalog)
          ScoredVibe(vibe: d.category, percent: equal),
      ]..sort((a, b) => b.percent.compareTo(a.percent));
    }

    final scored = rawScores.entries
        .map(
          (e) => ScoredVibe(
            vibe: e.key.category,
            percent: (e.value / maxScore) * 100,
          ),
        )
        .toList()
      ..sort((a, b) => b.percent.compareTo(a.percent));
    return scored;
  }
}