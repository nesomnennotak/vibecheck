import 'dart:math' as math;

import 'package:image/image.dart' as img;

/// Числовые характеристики фото. Все значения нормализованы в диапазон 0..1.
class ImageFeatures {
  const ImageFeatures({
    required this.brightness,
    required this.contrast,
    required this.saturation,
    required this.warmth,
    required this.colorfulness,
    required this.complexity,
    required this.greenRatio,
    required this.blueRatio,
    required this.shadowRatio,
    required this.vividRatio,
  });

  /// Средняя яркость кадра.
  final double brightness;

  /// Контраст (стандартное отклонение яркости).
  final double contrast;

  /// Средняя насыщенность цветов.
  final double saturation;

  /// Теплота палитры: 0 — холодные тона, 1 — тёплые (преобладание R над B).
  final double warmth;

  /// «Цветастость» кадра (метрика Haspe–Süsstrat).
  final double colorfulness;

  /// Сложность кадра: плотность деталей и границ.
  final double complexity;

  /// Доля пикселей с преобладанием зелёного (природа).
  final double greenRatio;

  /// Доля пикселей с преобладанием синего (небо, вода).
  final double blueRatio;

  /// Доля тёмных пикселей (тени).
  final double shadowRatio;

  /// Доля ярких и насыщенных пикселей (неон, акценты).
  final double vividRatio;

  Map<String, double> toMap() => {
        'brightness': brightness,
        'contrast': contrast,
        'saturation': saturation,
        'warmth': warmth,
        'colorfulness': colorfulness,
        'complexity': complexity,
        'green': greenRatio,
        'blue': blueRatio,
        'shadow': shadowRatio,
        'vivid': vividRatio,
      };
}

/// Извлекает [ImageFeatures] из изображения.
///
/// Работает на уменьшенной копии кадра — быстро и без сторонних нативных
/// зависимостей, поэтому одинаково работает на iOS и Android.
class ImageFeaturesExtractor {
  static ImageFeatures extract(img.Image image) {
    final width = image.width;
    final height = image.height;
    final count = width * height;
    if (count == 0) {
      return const ImageFeatures(
        brightness: 0,
        contrast: 0,
        saturation: 0,
        warmth: 0.5,
        colorfulness: 0,
        complexity: 0,
        greenRatio: 0,
        blueRatio: 0,
        shadowRatio: 0,
        vividRatio: 0,
      );
    }

    final luma = List<double>.filled(count, 0);
    var sumLuma = 0.0;
    var sumLumaSq = 0.0;
    var sumSaturation = 0.0;
    var sumWarmth = 0.0;
    var sumRg = 0.0;
    var sumRgSq = 0.0;
    var sumYb = 0.0;
    var sumYbSq = 0.0;
    var shadowPixels = 0;
    var vividPixels = 0;
    var greenPixels = 0;
    var bluePixels = 0;

    var index = 0;
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final pixel = image.getPixel(x, y);
        final r = pixel.r / 255.0;
        final g = pixel.g / 255.0;
        final b = pixel.b / 255.0;

        final l = 0.299 * r + 0.587 * g + 0.114 * b;
        luma[index] = l;
        sumLuma += l;
        sumLumaSq += l * l;

        final maxChannel = math.max(r, math.max(g, b));
        final minChannel = math.min(r, math.min(g, b));
        final saturation =
            maxChannel == 0 ? 0.0 : (maxChannel - minChannel) / maxChannel;
        sumSaturation += saturation;

        sumWarmth += r - b;

        // Компоненты метрики цветастости Haspe–Süsstrat.
        final rg = r - g;
        final yb = 0.5 * (r + g) - b;
        sumRg += rg;
        sumRgSq += rg * rg;
        sumYb += yb;
        sumYbSq += yb * yb;

        if (l < 0.25) shadowPixels++;
        if (saturation > 0.5 && l > 0.45) vividPixels++;
        if (g > r && g > b && g > 0.2 && saturation > 0.15) greenPixels++;
        if (b > r && b > g && b > 0.2 && saturation > 0.15) bluePixels++;

        index++;
      }
    }

    final meanLuma = sumLuma / count;
    final variance = math.max(0.0, sumLumaSq / count - meanLuma * meanLuma);
    final contrast = _clamp01(math.sqrt(variance) * 2.2);
    final saturation = _clamp01(sumSaturation / count);
    // r-b лежит в -1..1; сдвигаем в 0..1.
    final warmth = _clamp01((sumWarmth / count + 1) / 2);

    final meanRg = sumRg / count;
    final meanYb = sumYb / count;
    final stdRg = math.sqrt(
      math.max(0.0, sumRgSq / count - meanRg * meanRg),
    );
    final stdYb = math.sqrt(
      math.max(0.0, sumYbSq / count - meanYb * meanYb),
    );
    final gamma = math.sqrt(stdRg * stdRg + stdYb * stdYb);
    final mu = math.sqrt(meanRg * meanRg + meanYb * meanYb);
    final colorfulness = _clamp01((gamma + 0.3 * mu) / 0.7);

    // Сложность: средний градиент яркости между соседними пикселями.
    var gradientSum = 0.0;
    var gradientCount = 0;
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final i = y * width + x;
        if (x + 1 < width) {
          gradientSum += (luma[i] - luma[i + 1]).abs();
          gradientCount++;
        }
        if (y + 1 < height) {
          gradientSum += (luma[i] - luma[i + width]).abs();
          gradientCount++;
        }
      }
    }
    final complexity = gradientCount == 0
        ? 0.0
        : _clamp01(gradientSum / gradientCount * 6);

    return ImageFeatures(
      brightness: _clamp01(meanLuma),
      contrast: contrast,
      saturation: saturation,
      warmth: warmth,
      colorfulness: colorfulness,
      complexity: complexity,
      greenRatio: greenPixels / count,
      blueRatio: bluePixels / count,
      shadowRatio: shadowPixels / count,
      vividRatio: vividPixels / count,
    );
  }

  static double _clamp01(double value) => value < 0
      ? 0
      : (value > 1 ? 1 : value);
}