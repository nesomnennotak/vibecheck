import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../models/vibe.dart';
import '../widgets/palette_strip.dart';
import '../widgets/vibe_bar.dart';

/// Экран результата: главный вайб, палитра, рейтинг и шеринг.
class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.result});

  final VibeResult result;

  Future<void> _share(BuildContext context) async {
    final top = result.top;
    final text =
        'Мой вайб по фото: ${top.vibe.emoji} ${top.vibe.name} — '
        '${result.scorePercent}%! 🔮\nПроверь свой кадр в Вайбчеке.';
    try {
      await SharePlus.instance.share(ShareParams(text: text));
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Не удалось открыть меню шеринга'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final top = result.top;
    final accent = top.vibe.accent;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              accent.withValues(alpha: 0.30),
              const Color(0xFF0B0B14),
              const Color(0xFF0B0B14),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    top.vibe.emoji,
                    style: const TextStyle(fontSize: 76),
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    top.vibe.name,
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: Text(
                    top.vibe.tagline,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      fontStyle: FontStyle.italic,
                      color: Colors.white60,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: accent, width: 2),
                      color: accent.withValues(alpha: 0.12),
                    ),
                    child: Text(
                      '${result.scorePercent}% совпадения',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: accent,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  top.vibe.description,
                  style: const TextStyle(
                    fontSize: 15.5,
                    height: 1.5,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final trait in result.traits)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: Colors.white.withValues(alpha: 0.08),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Text(
                          trait,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 26),
                const _SectionTitle('ПАЛИТРА КАДРА'),
                const SizedBox(height: 12),
                PaletteStrip(colors: result.palette),
                const SizedBox(height: 26),
                const _SectionTitle('ДРУГИЕ ВАЙБЫ РЯДОМ'),
                const SizedBox(height: 12),
                for (var i = 0; i < result.ranking.length; i++)
                  VibeBar(item: result.ranking[i], isLeader: i == 0),
                const SizedBox(height: 26),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _share(context),
                        icon: const Icon(Icons.ios_share_rounded),
                        label: const Text('Поделиться'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: accent,
                          foregroundColor: Colors.black,
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: const BorderSide(color: Colors.white38),
                          foregroundColor: Colors.white70,
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        child: const Text('Ещё раз'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        letterSpacing: 2,
        color: Colors.white38,
      ),
    );
  }
}