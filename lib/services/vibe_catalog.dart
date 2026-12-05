import 'dart:ui';

import '../models/vibe.dart';

/// Профиль вайба: ожидаемое значение каждой фичи кадра.
class VibeProfile {
  const VibeProfile({
    required this.brightness,
    required this.contrast,
    required this.saturation,
    required this.warmth,
    required this.colorfulness,
    required this.complexity,
    required this.green,
    required this.blue,
    required this.shadow,
    required this.vivid,
  });

  final double brightness;
  final double contrast;
  final double saturation;
  final double warmth;
  final double colorfulness;
  final double complexity;
  final double green;
  final double blue;
  final double shadow;
  final double vivid;
}

/// Вайб + его профиль characteristics.
class VibeDefinition {
  const VibeDefinition({required this.category, required this.profile});

  final VibeCategory category;
  final VibeProfile profile;
}

/// Каталог из 10 вайбов с их «портретами» по фичам кадра.
const List<VibeDefinition> kVibeCatalog = [
  VibeDefinition(
    category: VibeCategory(
      id: 'cozy',
      name: 'Уют',
      emoji: '🕯️',
      tagline: 'Плед, чай и тёплый свет',
      description:
          'Этот кадр хочется завернуть в плед. Тёплые тона, мягкий свет и '
          'ощущение home — здесь хорошо и ничего не нужно.',
      accent: Color(0xFFFFB74D),
    ),
    profile: VibeProfile(
      brightness: 0.52,
      contrast: 0.38,
      saturation: 0.45,
      warmth: 0.72,
      colorfulness: 0.40,
      complexity: 0.45,
      green: 0.20,
      blue: 0.25,
      shadow: 0.30,
      vivid: 0.25,
    ),
  ),
  VibeDefinition(
    category: VibeCategory(
      id: 'minimal',
      name: 'Минимализм',
      emoji: '⬜',
      tagline: 'Ничего лишнего. Только суть',
      description:
          'Чистые линии, воздух и тишина между объектами. Кадр дышит и не '
          'просит внимания — он уже всё сказал.',
      accent: Color(0xFFE0E0E0),
    ),
    profile: VibeProfile(
      brightness: 0.68,
      contrast: 0.35,
      saturation: 0.22,
      warmth: 0.50,
      colorfulness: 0.22,
      complexity: 0.22,
      green: 0.15,
      blue: 0.30,
      shadow: 0.15,
      vivid: 0.12,
    ),
  ),
  VibeDefinition(
    category: VibeCategory(
      id: 'nature',
      name: 'Природа',
      emoji: '🌿',
      tagline: 'Лес дышит в этом кадре',
      description:
          'Зелень, воздух и живой свет. Такой кадр пахнет хвоей и дождём — '
          'в нём хочется идти босиком.',
      accent: Color(0xFF81C784),
    ),
    profile: VibeProfile(
      brightness: 0.55,
      contrast: 0.45,
      saturation: 0.50,
      warmth: 0.48,
      colorfulness: 0.45,
      complexity: 0.60,
      green: 0.55,
      blue: 0.30,
      shadow: 0.30,
      vivid: 0.30,
    ),
  ),
  VibeDefinition(
    category: VibeCategory(
      id: 'retro',
      name: 'Ретро',
      emoji: '📼',
      tagline: 'Плёночное тепло из прошлого',
      description:
          'Припылённые тона, мягкий свет и лёгкая зернистость. Кадр будто '
          'найден на чердаке — и это прекрасно.',
      accent: Color(0xFFA1887F),
    ),
    profile: VibeProfile(
      brightness: 0.48,
      contrast: 0.42,
      saturation: 0.38,
      warmth: 0.62,
      colorfulness: 0.38,
      complexity: 0.50,
      green: 0.25,
      blue: 0.28,
      shadow: 0.35,
      vivid: 0.22,
    ),
  ),
  VibeDefinition(
    category: VibeCategory(
      id: 'neon',
      name: 'Неон',
      emoji: '🌃',
      tagline: 'Ночной город не спит',
      description:
          'Кислотные цвета, отражения в лужах и электрическая энергия улиц. '
          'Этот кадр снят городом, который никогда не спит.',
      accent: Color(0xFFE040FB),
    ),
    profile: VibeProfile(
      brightness: 0.38,
      contrast: 0.62,
      saturation: 0.68,
      warmth: 0.45,
      colorfulness: 0.70,
      complexity: 0.60,
      green: 0.25,
      blue: 0.45,
      shadow: 0.45,
      vivid: 0.60,
    ),
  ),
  VibeDefinition(
    category: VibeCategory(
      id: 'lux',
      name: 'Люкс',
      emoji: '🥂',
      tagline: 'Дорого, тихо, без лишнего пафоса',
      description:
          'Глубокие тёмные тона, точный свет и ощущение «это стоит дороже, '
          'чем твоя машина». Кадр в костюме-двойке.',
      accent: Color(0xFFFFD54F),
    ),
    profile: VibeProfile(
      brightness: 0.42,
      contrast: 0.55,
      saturation: 0.40,
      warmth: 0.55,
      colorfulness: 0.35,
      complexity: 0.40,
      green: 0.18,
      blue: 0.30,
      shadow: 0.50,
      vivid: 0.28,
    ),
  ),
  VibeDefinition(
    category: VibeCategory(
      id: 'drama',
      name: 'Драма',
      emoji: '🎭',
      tagline: 'Свет против тени',
      description:
          'Жёсткий контраст, глубокие тени и напряжение в каждой линии. Это '
          'не просто фото — это сцена из большого фильма.',
      accent: Color(0xFF90A4AE),
    ),
    profile: VibeProfile(
      brightness: 0.40,
      contrast: 0.72,
      saturation: 0.35,
      warmth: 0.48,
      colorfulness: 0.32,
      complexity: 0.50,
      green: 0.20,
      blue: 0.30,
      shadow: 0.55,
      vivid: 0.25,
    ),
  ),
  VibeDefinition(
    category: VibeCategory(
      id: 'fresh',
      name: 'Свежесть',
      emoji: '🌊',
      tagline: 'Вдох океана и чистое небо',
      description:
          'Воздух, вода и много света. После этого кадра хочется открыть окно '
          'и глубоко вдохнуть.',
      accent: Color(0xFF4FC3F7),
    ),
    profile: VibeProfile(
      brightness: 0.70,
      contrast: 0.42,
      saturation: 0.52,
      warmth: 0.42,
      colorfulness: 0.48,
      complexity: 0.42,
      green: 0.30,
      blue: 0.55,
      shadow: 0.18,
      vivid: 0.38,
    ),
  ),
  VibeDefinition(
    category: VibeCategory(
      id: 'romance',
      name: 'Романтика',
      emoji: '🌸',
      tagline: 'Бабочки в животе и закат в глазах',
      description:
          'Нежные пастельные тона, мягкий фокус и свет, из которого снятся '
          'свидания. Этот кто-то сфотографировал в сердце.',
      accent: Color(0xFFF48FB1),
    ),
    profile: VibeProfile(
      brightness: 0.62,
      contrast: 0.32,
      saturation: 0.48,
      warmth: 0.65,
      colorfulness: 0.45,
      complexity: 0.38,
      green: 0.25,
      blue: 0.35,
      shadow: 0.20,
      vivid: 0.30,
    ),
  ),
  VibeDefinition(
    category: VibeCategory(
      id: 'energy',
      name: 'Энергия',
      emoji: '⚡',
      tagline: 'Заряд на весь день',
      description:
          'Яркие краски, движение и драйв. Этот кадр хочется поставить на '
          'повтор — как любимый трек перед стартом.',
      accent: Color(0xFFFF7043),
    ),
    profile: VibeProfile(
      brightness: 0.58,
      contrast: 0.60,
      saturation: 0.65,
      warmth: 0.55,
      colorfulness: 0.65,
      complexity: 0.62,
      green: 0.28,
      blue: 0.35,
      shadow: 0.28,
      vivid: 0.55,
    ),
  ),
];