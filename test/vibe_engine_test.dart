import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:vibe_check/models/vibe.dart';
import 'package:vibe_check/services/image_features.dart';
import 'package:vibe_check/services/palette_extractor.dart';
import 'package:vibe_check/services/vibe_engine.dart';

const _engine = VibeEngine();

ImageFeatures _features({
  double brightness = 0.5,
  double contrast = 0.45,
  double saturation = 0.45,
  double warmth = 0.5,
  double colorfulness = 0.4,
  double complexity = 0.45,
  double greenRatio = 0.2,
  double blueRatio = 0.25,
  double shadowRatio = 0.25,
  double vividRatio = 0.2,
}) {
  return ImageFeatures(
    brightness: brightness,
    contrast: contrast,
    saturation: saturation,
    warmth: warmth,
    colorfulness: colorfulness,
    complexity: complexity,
    greenRatio: greenRatio,
    blueRatio: blueRatio,
    shadowRatio: shadowRatio,
    vividRatio: vividRatio,
  );
}

img.Image _solidImage(int r, int g, int b, [int size = 32]) {
  final image = img.Image(width: size, height: size);
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      image.setPixel(x, y, img.ColorRgb8(r, g, b));
    }
  }
  return image;
}

void main() {
  group('VibeEngine', () {
    test('каталог содержит 10 вайбов с уникальными id', () {
      final ids = _engine.catalog.map((v) => v.id).toList();
      expect(ids.length, 10);
      expect(ids.toSet().length, 10);
    });

    test('тёплый приглушённый кадр → Уют', () {
      final scored = _engine.score(
        _features(
          brightness: 0.52,
          contrast: 0.38,
          saturation: 0.42,
          warmth: 0.75,
          colorfulness: 0.38,
          complexity: 0.45,
          shadowRatio: 0.30,
        ),
      );
      expect(scored.first.vibe.id, 'cozy');
    });

    test('зелёный кадр → Природа', () {
      final scored = _engine.score(
        _features(
          brightness: 0.55,
          contrast: 0.45,
          saturation: 0.5,
          colorfulness: 0.45,
          complexity: 0.6,
          greenRatio: 0.6,
        ),
      );
      expect(scored.first.vibe.id, 'nature');
    });

    test('тёмный кадр с кислотными красками → Неон', () {
      final scored = _engine.score(
        _features(
          brightness: 0.35,
          contrast: 0.68,
          saturation: 0.7,
          warmth: 0.45,
          colorfulness: 0.72,
          complexity: 0.55,
          blueRatio: 0.35,
          shadowRatio: 0.5,
          vividRatio: 0.55,
        ),
      );
      expect(scored.first.vibe.id, 'neon');
    });

    test('победитель получает 100%, список отсортирован', () {
      final scored = _engine.score(_features());
      expect(scored.first.percent, closeTo(100, 0.001));
      for (var i = 1; i < scored.length; i++) {
        expect(scored[i].percent, lessThanOrEqualTo(scored[i - 1].percent));
        expect(scored[i].percent, greaterThanOrEqualTo(0));
        expect(scored[i].percent, lessThanOrEqualTo(100.001));
      }
    });

    test('VibeResult собран корректно', () {
      final scored = _engine.score(_features());
      final result = VibeResult(
        top: scored.first,
        ranking: scored.take(5).toList(),
        palette: const [],
        traits: const ['тест'],
        createdAt: DateTime(2026),
      );
      expect(result.ranking.length, 5);
      expect(result.scorePercent, 100);
      expect(result.top.vibe.emoji, isNotEmpty);
    });
  });

  group('ImageFeaturesExtractor', () {
    test('белый кадр: яркость ~1, цветастость ~0', () {
      final features =
          ImageFeaturesExtractor.extract(_solidImage(255, 255, 255));
      expect(features.brightness, greaterThan(0.9));
      expect(features.colorfulness, lessThan(0.1));
      expect(features.complexity, lessThan(0.05));
    });

    test('чёрный кадр: тени доминируют', () {
      final features = ImageFeaturesExtractor.extract(_solidImage(0, 0, 0));
      expect(features.brightness, lessThan(0.1));
      expect(features.shadowRatio, greaterThan(0.9));
    });

    test('красный кадр: теплота высокая', () {
      final features = ImageFeaturesExtractor.extract(_solidImage(255, 0, 0));
      expect(features.warmth, greaterThan(0.7));
    });

    test('зелёный кадр: высокая доля зелени', () {
      final features = ImageFeaturesExtractor.extract(_solidImage(0, 200, 0));
      expect(features.greenRatio, greaterThan(0.8));
    });

    test('синий кадр: высокая доля синего', () {
      final features = ImageFeaturesExtractor.extract(_solidImage(0, 0, 255));
      expect(features.blueRatio, greaterThan(0.8));
    });

    test('шахматный узор сложнее однотонного кадра', () {
      final checker = img.Image(width: 32, height: 32);
      for (var y = 0; y < 32; y++) {
        for (var x = 0; x < 32; x++) {
          final white = ((x ~/ 4) + (y ~/ 4)).isEven;
          checker.setPixel(
            x,
            y,
            white ? img.ColorRgb8(255, 255, 255) : img.ColorRgb8(0, 0, 0),
          );
        }
      }
      final checkerFeatures = ImageFeaturesExtractor.extract(checker);
      final solidFeatures =
          ImageFeaturesExtractor.extract(_solidImage(128, 128, 128));
      expect(
        checkerFeatures.complexity,
        greaterThan(solidFeatures.complexity),
      );
    });
  });

  group('PaletteExtractor', () {
    test('извлекает доминантные цвета двухцветного кадра', () {
      final image = img.Image(width: 20, height: 20);
      for (var y = 0; y < 20; y++) {
        for (var x = 0; x < 20; x++) {
          image.setPixel(
            x,
            y,
            x < 10
                ? img.ColorRgb8(220, 40, 40)
                : img.ColorRgb8(40, 40, 220),
          );
        }
      }
      final palette = PaletteExtractor.extract(image, k: 3);
      expect(palette, isNotEmpty);
      expect(palette.length, lessThanOrEqualTo(3));
      // Каналы Color — double 0..1. Хотя бы один цвет близок к красному,
      // другой — к синему.
      final hasRed = palette.any((c) => c.r > 0.6 && c.b < 0.4);
      final hasBlue = palette.any((c) => c.b > 0.6 && c.r < 0.4);
      expect(hasRed && hasBlue, isTrue);
    });

    test('однотонный кадр даёт одну палитру', () {
      final palette =
          PaletteExtractor.extract(_solidImage(10, 200, 30), k: 5);
      expect(palette.length, 1);
    });
  });
}