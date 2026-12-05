import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/vibe.dart';
import '../services/vibe_analyzer.dart';
import 'result_screen.dart';

/// Главный экран: выбор фото и запуск анализа вайба.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  static const _phrases = [
    'Вытаскиваем цвета...',
    'Считаем вайбы...',
    'Спрашиваем у пикселей...',
    'Почти уловили...',
  ];

  final VibeAnalyzer _analyzer = VibeAnalyzer();
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..repeat(reverse: true);

  bool _busy = false;
  Timer? _phraseTimer;
  int _phraseIndex = 0;

  @override
  void dispose() {
    _pulse.dispose();
    _phraseTimer?.cancel();
    super.dispose();
  }

  Future<void> _runAnalysis(Future<VibeResult?> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _phraseIndex = 0;
    });
    HapticFeedback.selectionClick();
    _phraseTimer = Timer.periodic(const Duration(milliseconds: 850), (_) {
      if (!mounted) return;
      setState(() => _phraseIndex = (_phraseIndex + 1) % _phrases.length);
    });

    try {
      final result = await action();
      if (result == null || !mounted) return;
      HapticFeedback.mediumImpact();
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ResultScreen(result: result)),
      );
    } on VibeAnalysisException catch (e) {
      if (mounted) _showError(e.message);
    } catch (_) {
      if (mounted) {
        _showError('Что-то пошло не так. Попробуй ещё раз.');
      }
    } finally {
      _phraseTimer?.cancel();
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF3A2440),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const _Backdrop(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _PulseOrb(animation: _pulse),
                    const SizedBox(height: 30),
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Color(0xFFB388FF), Color(0xFF64FFDA)],
                      ).createShader(bounds),
                      child: const Text(
                        'ВАЙБЧЕК',
                        style: TextStyle(
                          fontSize: 38,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 8,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Сфотографируй что угодно —\nузнай, что за вайб у кадра',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.4,
                        color: Colors.white60,
                      ),
                    ),
                    const SizedBox(height: 44),
                    _PickButton(
                      icon: Icons.photo_camera_rounded,
                      label: 'Снять фото',
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7C4DFF), Color(0xFFE040FB)],
                      ),
                      onTap: () => _runAnalysis(_analyzer.captureFromCamera),
                    ),
                    const SizedBox(height: 14),
                    _PickButton(
                      icon: Icons.photo_library_rounded,
                      label: 'Из галереи',
                      gradient: const LinearGradient(
                        colors: [Color(0xFF00BFA5), Color(0xFF64FFDA)],
                      ),
                      onTap: () => _runAnalysis(_analyzer.pickFromGallery),
                    ),
                    const SizedBox(height: 26),
                    const Text(
                      'Всё считается на устройстве — твои фото никуда не улетают',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: Colors.white38),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_busy) _BusyOverlay(text: _phrases[_phraseIndex]),
        ],
      ),
    );
  }
}

/// Мягкое градиентное свечение на фоне.
class _Backdrop extends StatelessWidget {
  const _Backdrop();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF171029), Color(0xFF0B0B14), Color(0xFF0B0B14)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -110,
            left: -70,
            child: _glow(280, const Color(0x557C4DFF)),
          ),
          Positioned(
            bottom: -90,
            right: -60,
            child: _glow(260, const Color(0x44E040FB)),
          ),
          Positioned(
            top: 220,
            right: -50,
            child: _glow(170, const Color(0x3300BFA5)),
          ),
        ],
      ),
    );
  }

  static Widget _glow(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ),
        ),
      );
}

/// Пульсирующая сфера с хрустальным шаром.
class _PulseOrb extends StatelessWidget {
  const _PulseOrb({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final scale = 0.96 + animation.value * 0.08;
        return Transform.scale(scale: scale, child: child);
      },
      child: Container(
        width: 128,
        height: 128,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const RadialGradient(
            colors: [Color(0xFF9E6BFF), Color(0xFF4A2B8A)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF7C4DFF).withValues(alpha: 0.45),
              blurRadius: 44,
              spreadRadius: 6,
            ),
          ],
        ),
        child: const Center(
          child: Text('🔮', style: TextStyle(fontSize: 56)),
        ),
      ),
    );
  }
}

/// Большая кнопка выбора источника фото.
class _PickButton extends StatelessWidget {
  const _PickButton({
    required this.icon,
    required this.label,
    required this.gradient,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Gradient gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Ink(
            height: 60,
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 24),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Оверлей «идёт анализ» с вращающимися фразами.
class _BusyOverlay extends StatelessWidget {
  const _BusyOverlay({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black54,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 54,
              height: 54,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation(Color(0xFFB388FF)),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              text,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white70,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}