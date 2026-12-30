import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/indian_theme.dart';
import '../widgets/cultural_art.dart';
import 'home_page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  void _enterAsGuest(BuildContext context) {
    AppState.instance.continueAsGuest();
    Navigator.of(context).pushReplacement(
      CulturalPageRoute(page: const HomePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF4A1414),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned.fill(child: CustomPaint(painter: _MandalaBgPainter())),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xAA4A1414), Color(0xEE6B1D18), Color(0xFF2D0B0B)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, c) {
                final wide = c.maxWidth >= 720;
                return Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: wide ? 780 : 460),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: wide ? 118 : 96,
                            height: wide ? 118 : 96,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const RadialGradient(
                                colors: [Color(0xFFFFE08A), Color(0xFFE08E26), Color(0xFF9E2A1E)],
                              ),
                              border: Border.all(color: const Color(0xFFFFD166), width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.orange.withValues(alpha: 0.45),
                                  blurRadius: 32,
                                  spreadRadius: 4,
                                )
                              ],
                            ),
                            child: const Center(
                              child: Text('ॐ', style: TextStyle(fontSize: 48, color: Color(0xFF4A1414), fontWeight: FontWeight.bold)),
                            ),
                          ),
                          const SizedBox(height: 22),
                          const Text(
                            'चरिवा  •  CHARIVA',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Georgia',
                              fontFamilyFallback: IndianTypography.serifFallback,
                              color: Color(0xFFFFD166),
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 3,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Timeless Stories of Bharat & the World',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white70, fontSize: 15, letterSpacing: 0.6),
                          ),
                          const SizedBox(height: 20),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 8,
                            runSpacing: 8,
                            children: const [
                              _TagChip(label: '🕉️ Mythology'),
                              _TagChip(label: '⚔️ Epics'),
                              _TagChip(label: '🪔 Folklore'),
                              _TagChip(label: '🌺 Regional Traditions'),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Container(
                            padding: EdgeInsets.all(wide ? 26 : 20),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF8EE).withValues(alpha: 0.97),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: const Color(0xFFD9A441), width: 2),
                              boxShadow: const [
                                BoxShadow(color: Colors.black38, blurRadius: 24, offset: Offset(0, 10))
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Text(
                                  'Every Tradition Has a Story',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF5B1A1A),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'Step into a living archive of gods, heroes, sages, tricksters and folk legends — lovingly retold with their origins, cultural background and moral wisdom.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 14, height: 1.55, color: Color(0xFF4E342E)),
                                ),
                                const SizedBox(height: 18),
                                const _FeatureRow(icon: Icons.auto_stories, color: Color(0xFFB23A2A), title: '100+ Traditional Profiles', subtitle: 'Mythology, epics and regional folklore'),
                                const _FeatureRow(icon: Icons.favorite, color: Color(0xFFD97706), title: 'Favourites & Bookmarks', subtitle: 'Save stories and pick up where you left off'),
                                const _FeatureRow(icon: Icons.psychology, color: Color(0xFF0E7C7B), title: 'Cultural Quizzes', subtitle: 'Test your knowledge of legendary tales'),
                                const SizedBox(height: 22),
                                SizedBox(
                                  height: 54,
                                  child: ElevatedButton.icon(
                                    onPressed: () => _enterAsGuest(context),
                                    icon: const Icon(Icons.explore_rounded),
                                    label: const Text(
                                      'Continue as Guest',
                                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFB23A2A),
                                      foregroundColor: Colors.white,
                                      elevation: 3,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'No login required • Explore freely as a guest',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 12, color: Color(0xFF7A5C4F)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  final String label;
  const _TagChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x66FFD166)),
      ),
      child: Text(label, style: const TextStyle(color: Color(0xFFFFE8B3), fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  const _FeatureRow({required this.icon, required this.color, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF3B1F1A))),
                Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.black54)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MandalaBgPainter extends CustomPainter {
  const _MandalaBgPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.2);
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0x33FFD166)
      ..strokeWidth = 1.5;
    final petalPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0x26FFD166)
      ..strokeWidth = 1.2;

    for (double r = 60; r < size.width * 0.9; r += 46) {
      canvas.drawCircle(center, r, ringPaint);
    }
    const petals = 24;
    for (int i = 0; i < petals; i++) {
      final a = (2 * math.pi / petals) * i;
      final path = Path();
      final tip = Offset(center.dx + math.cos(a) * size.width * 0.55, center.dy + math.sin(a) * size.width * 0.55);
      final perp = Offset(-math.sin(a) * 36, math.cos(a) * 36);
      final mid = Offset(center.dx + math.cos(a) * size.width * 0.28, center.dy + math.sin(a) * size.width * 0.28);
      path.moveTo(center.dx, center.dy);
      path.quadraticBezierTo(mid.dx + perp.dx, mid.dy + perp.dy, tip.dx, tip.dy);
      path.quadraticBezierTo(mid.dx - perp.dx, mid.dy - perp.dy, center.dx, center.dy);
      canvas.drawPath(path, petalPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
