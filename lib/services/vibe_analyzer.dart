import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

import '../models/vibe.dart';
import 'image_features.dart';
import 'palette_extractor.dart';
import 'vibe_engine.dart';

/// Ошибка анализа изображения.
class VibeAnalysisException implements Exception {
  const VibeAnalysisException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Полный пайплайн: файл →decode→ фичи → палитра → скоринг → результат.
///
/// Тяжёлая часть (decode + анализ пикселей) вынесена в isolate, чтобы UI
/// не подтормаживал.
class VibeAnalyzer {
  VibeAnalyzer({VibeEngine? engine}) : _engine = engine ?? const VibeEngine();

  final VibeEngine _engine;
  final ImagePicker _picker = ImagePicker();

  /// Фотографирование с камеры. `null` — пользователь отменил съёмку.
  Future<VibeResult?> captureFromCamera() async {
    final file = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1600,
      imageQuality: 88,
    );
    if (file == null) return null;
    return analyzeFile(file);
  }

  /// Выбор фото из галереи. `null` — пользователь отменил выбор.
  Future<VibeResult?> pickFromGallery() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 88,
    );
    if (file == null) return null;
    return analyzeFile(file);
  }

  /// Анализ выбранного файла.
  Future<VibeResult> analyzeFile(XFile file) async {
    final Uint8List bytes;
    try {
      bytes = await file.readAsBytes();
    } catch (_) {
      throw const VibeAnalysisException(
        'Не удалось прочитать файл. Попробуй другое фото.',
      );
    }
    return analyzeBytes(bytes);
  }

  /// Анализ байтов изображения (используется и из UI, и в тестах).
  Future<VibeResult> analyzeBytes(Uint8List bytes) async {
    final _AnalysisPayload payload;
    try {
      payload = await compute(_analyzeIsolate, bytes);
    } on VibeAnalysisException {
      rethrow;
    } catch (_) {
      throw const VibeAnalysisException(
        'Не удалось разобрать изображение. Поддерживаются JPG и PNG.',
      );
    }

    final scored = _engine.score(payload.features);
    final traits = _buildTraits(payload.features);

    return VibeResult(
      top: scored.first,
      ranking: scored.take(5).toList(growable: false),
      palette: payload.palette,
      traits: traits,
      createdAt: DateTime.now(),
    );
  }

  /// Точки-«особенности» кадра для показа пользователю.
  List<String> _buildTraits(ImageFeatures f) {
    final traits = <String>[];
    if (f.warmth > 0.62) traits.add('тёплая палитра');
    if (f.warmth < 0.42) traits.add('холодные тона');
    if (f.brightness > 0.70) traits.add('много света');
    if (f.brightness < 0.35) traits.add('приглушённый свет');
    if (f.contrast > 0.62) traits.add('резкий контраст');
    if (f.complexity < 0.30) traits.add('минимум деталей');
    if (f.complexity > 0.65) traits.add('много деталей');
    if (f.greenRatio > 0.40) traits.add('много зелени');
    if (f.blueRatio > 0.45) traits.add('много неба и воды');
    if (f.shadowRatio > 0.50) traits.add('глубокие тени');
    if (f.vividRatio > 0.45) traits.add('яркие акценты');
    if (f.saturation < 0.28) traits.add('приглушённые цвета');
    if (traits.isEmpty) traits.add('сбалансированный кадр');
    return traits.take(4).toList(growable: false);
  }
}

class _AnalysisPayload {
  const _AnalysisPayload({required this.features, required this.palette});

  final ImageFeatures features;
  final List<Color> palette;
}

/// Точка входа для isolate: decode + анализ + палитра.
_AnalysisPayload _analyzeIsolate(Uint8List bytes) {
  img.Image? decoded;
  try {
    decoded = img.decodeImage(bytes);
  } catch (_) {
    decoded = null;
  }
  if (decoded == null) {
    throw const VibeAnalysisException(
      'Не удалось разобрать изображение. Поддерживаются JPG и PNG.',
    );
  }

  // Уменьшаем до 160px по длинной стороне: анализ быстрее, качество
  // цветовой статистики почти не теряется.
  final resized = _resizeLongestSide(decoded, 160);
  final features = ImageFeaturesExtractor.extract(resized);
  final palette = PaletteExtractor.extract(resized, k: 5);
  return _AnalysisPayload(features: features, palette: palette);
}

img.Image _resizeLongestSide(img.Image source, int longestSide) {
  final longest =
      source.width > source.height ? source.width : source.height;
  if (longest <= longestSide) return source;
  final scale = longestSide / longest;
  final width = (source.width * scale).round().clamp(1, 10000);
  final height = (source.height * scale).round().clamp(1, 10000);
  return img.copyResize(source, width: width, height: height);
}