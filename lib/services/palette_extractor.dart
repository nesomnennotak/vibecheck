import 'dart:ui';

import 'package:image/image.dart' as img;

/// Извлекает доминантную палитру кадра методом k-means по пикселям.
class PaletteExtractor {
  static List<Color> extract(
    img.Image image, {
    int k = 5,
    int iterations = 10,
  }) {
    final width = image.width;
    final height = image.height;
    if (width == 0 || height == 0) return const [];

    final reds = <int>[];
    final greens = <int>[];
    final blues = <int>[];
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final pixel = image.getPixel(x, y);
        reds.add(pixel.r.toInt());
        greens.add(pixel.g.toInt());
        blues.add(pixel.b.toInt());
      }
    }
    final count = reds.length;
    if (count == 0) return const [];

    // Детерминированная инициализация центроидов: равномерно по кадру.
    final centroids = List<List<double>>.generate(
      k,
      (i) {
        final idx = (i * count) ~/ k;
        return [
          reds[idx].toDouble(),
          greens[idx].toDouble(),
          blues[idx].toDouble(),
        ];
      },
    );

    final clusterCounts = List<int>.filled(k, 0);
    final clusterSums =
        List.generate(k, (_) => [0.0, 0.0, 0.0]);

    for (var iteration = 0; iteration < iterations; iteration++) {
      for (var c = 0; c < k; c++) {
        clusterCounts[c] = 0;
        clusterSums[c][0] = 0;
        clusterSums[c][1] = 0;
        clusterSums[c][2] = 0;
      }
      for (var i = 0; i < count; i++) {
        var best = 0;
        var bestDistance = double.infinity;
        for (var c = 0; c < k; c++) {
          final dr = reds[i] - centroids[c][0];
          final dg = greens[i] - centroids[c][1];
          final db = blues[i] - centroids[c][2];
          final distance = dr * dr + dg * dg + db * db;
          if (distance < bestDistance) {
            bestDistance = distance;
            best = c;
          }
        }
        clusterCounts[best]++;
        clusterSums[best][0] += reds[i];
        clusterSums[best][1] += greens[i];
        clusterSums[best][2] += blues[i];
      }
      for (var c = 0; c < k; c++) {
        if (clusterCounts[c] > 0) {
          centroids[c][0] = clusterSums[c][0] / clusterCounts[c];
          centroids[c][1] = clusterSums[c][1] / clusterCounts[c];
          centroids[c][2] = clusterSums[c][2] / clusterCounts[c];
        }
      }
    }

    final clusters = <_PaletteCluster>[];
    for (var c = 0; c < k; c++) {
      if (clusterCounts[c] == 0) continue;
      clusters.add(
        _PaletteCluster(
          r: clusterSums[c][0] / clusterCounts[c],
          g: clusterSums[c][1] / clusterCounts[c],
          b: clusterSums[c][2] / clusterCounts[c],
          size: clusterCounts[c],
        ),
      );
    }
    clusters.sort((a, b) => b.size.compareTo(a.size));

    final palette = <Color>[];
    for (final cluster in clusters) {
      final color = Color.fromARGB(
        255,
        _clampByte(cluster.r.round()),
        _clampByte(cluster.g.round()),
        _clampByte(cluster.b.round()),
      );
      // Убираем почти одинаковые цвета, чтобы палитра не дублировалась.
      // Каналы Color — double 0..1; порог 48/255 ≈ 0.19 по RGB-расстоянию.
      const duplicateThreshold = (48 / 255) * (48 / 255);
      final isDuplicate = palette.any((existing) =>
          _colorDistanceSquared(existing, color) < duplicateThreshold);
      if (isDuplicate) continue;
      palette.add(color);
      if (palette.length == k) break;
    }
    return palette;
  }

  static int _clampByte(int value) => value < 0 ? 0 : (value > 255 ? 255 : value);

  static double _colorDistanceSquared(Color a, Color b) {
    final dr = a.r - b.r;
    final dg = a.g - b.g;
    final db = a.b - b.b;
    return dr * dr + dg * dg + db * db;
  }
}

class _PaletteCluster {
  const _PaletteCluster({
    required this.r,
    required this.g,
    required this.b,
    required this.size,
  });

  final double r;
  final double g;
  final double b;
  final int size;
}