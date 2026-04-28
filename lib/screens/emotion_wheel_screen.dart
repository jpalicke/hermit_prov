import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/emotions.dart';
import '../services/settings_service.dart';
import '../services/tts_service.dart';

// ─── Segment model ────────────────────────────────────────────────────────────

class _Segment {
  final EmotionEntry emotion;
  final double r1, r2; // as fractions of outerRadius
  final double startDeg, endDeg; // degrees from north (top), clockwise
  final Color fillColor;

  const _Segment({
    required this.emotion,
    required this.r1,
    required this.r2,
    required this.startDeg,
    required this.endDeg,
    required this.fillColor,
  });

  bool contains(Offset center, double outerRadius, Offset point) {
    final dx = point.dx - center.dx;
    final dy = point.dy - center.dy;
    final r = sqrt(dx * dx + dy * dy) / outerRadius;
    if (r < r1 - 0.01 || r > r2 + 0.01) return false;
    // Convert to degrees-from-north, clockwise
    final angle = (atan2(dx, -dy) * 180 / pi + 360) % 360;
    if (startDeg < endDeg) return angle >= startDeg && angle < endDeg;
    return angle >= startDeg || angle < endDeg; // wrap-around case
  }
}

// ─── Segment builder ──────────────────────────────────────────────────────────

Color _lighten(Color color, int amount) => Color.fromARGB(
      (color.a * 255).round().clamp(0, 255),
      ((color.r * 255).round() + amount).clamp(0, 255),
      ((color.g * 255).round() + amount).clamp(0, 255),
      ((color.b * 255).round() + amount).clamp(0, 255),
    );

List<_Segment> _buildSegments() {
  int totalOuter = 0;
  for (final e in kEmotionWheel) {
    for (final m in e.mid) {
      totalOuter += m.outer.length;
    }
  }

  final result = <_Segment>[];
  double currentAngle = 0;

  for (final e in kEmotionWheel) {
    final emotionOuterCount = e.mid.fold<int>(0, (a, m) => a + m.outer.length);
    final emotionAngle = (emotionOuterCount / totalOuter) * 360;

    result.add(_Segment(
      emotion: EmotionEntry(word: e.core, ring: 'core', category: e.core, color: e.color),
      r1: 48 / 250, r2: 95 / 250,
      startDeg: currentAngle,
      endDeg: currentAngle + emotionAngle,
      fillColor: e.color,
    ));

    double midAngle = currentAngle;
    for (final m in e.mid) {
      final midSpan = (m.outer.length / totalOuter) * 360;
      result.add(_Segment(
        emotion: EmotionEntry(word: m.name, ring: 'mid', category: e.core, color: e.color),
        r1: 95 / 250, r2: 160 / 250,
        startDeg: midAngle,
        endDeg: midAngle + midSpan,
        fillColor: _lighten(e.color, 30),
      ));

      double outerAngle = midAngle;
      final outerSpan = 360.0 / totalOuter;
      for (final o in m.outer) {
        result.add(_Segment(
          emotion: EmotionEntry(word: o, ring: 'outer', category: e.core, color: e.color),
          r1: 160 / 250, r2: 1.0,
          startDeg: outerAngle,
          endDeg: outerAngle + outerSpan,
          fillColor: _lighten(e.color, 60),
        ));
        outerAngle += outerSpan;
      }
      midAngle += midSpan;
    }
    currentAngle += emotionAngle;
  }
  return result;
}

final _kSegments = _buildSegments();
final _kFlatEmotions = buildFlatEmotionList();

// ─── CustomPainter ────────────────────────────────────────────────────────────

class _WheelPainter extends CustomPainter {
  final EmotionEntry? selected;
  final Offset center;
  final double outerRadius;

  _WheelPainter({required this.selected, required this.center, required this.outerRadius});

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..style = PaintingStyle.fill;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFF111111)
      ..strokeWidth = 0.8;

    for (final seg in _kSegments) {
      final isSelected = selected != null &&
          selected!.word == seg.emotion.word &&
          selected!.ring == seg.emotion.ring;
      fill.color = isSelected ? Colors.white : seg.fillColor;
      final path = _segPath(seg);
      canvas.drawPath(path, fill);
      canvas.drawPath(path, stroke);
    }

    // Center disc
    fill.color = const Color(0xFF1A1A1A);
    canvas.drawCircle(center, outerRadius * (46 / 250), fill);
    stroke.color = const Color(0xFF2C2C30);
    canvas.drawCircle(center, outerRadius * (46 / 250), stroke);

    // Core ring labels
    final coreR = outerRadius * ((48 + 95) / 2 / 250);
    for (final seg in _kSegments.where((s) => s.emotion.ring == 'core')) {
      final midDeg = (seg.startDeg + seg.endDeg) / 2;
      final isSelected = selected?.word == seg.emotion.word && selected?.ring == 'core';
      _drawLabel(
        canvas, seg.emotion.word, coreR, midDeg,
        outerRadius * 0.052,
        isSelected ? seg.emotion.color : const Color(0xFF111111),
        bold: true,
      );
    }
  }

  Path _segPath(_Segment seg) {
    final r1 = seg.r1 * outerRadius;
    final r2 = seg.r2 * outerRadius;
    final startRad = (seg.startDeg - 90) * pi / 180;
    final sweepRad = (seg.endDeg - seg.startDeg) * pi / 180;
    return Path()
      ..moveTo(center.dx + r1 * cos(startRad), center.dy + r1 * sin(startRad))
      ..arcTo(Rect.fromCircle(center: center, radius: r1), startRad, sweepRad, false)
      ..lineTo(center.dx + r2 * cos(startRad + sweepRad), center.dy + r2 * sin(startRad + sweepRad))
      ..arcTo(Rect.fromCircle(center: center, radius: r2), startRad + sweepRad, -sweepRad, false)
      ..close();
  }

  void _drawLabel(Canvas canvas, String text, double r, double midDeg,
      double fontSize, Color color, {bool bold = false}) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final midRad = (midDeg - 90) * pi / 180;
    final pos = Offset(center.dx + r * cos(midRad), center.dy + r * sin(midRad));

    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    var rotate = midRad + pi / 2;
    if (midDeg > 90 && midDeg < 270) rotate += pi;
    canvas.rotate(rotate);
    canvas.translate(-tp.width / 2, -tp.height / 2);
    tp.paint(canvas, Offset.zero);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_WheelPainter old) =>
      old.selected?.word != selected?.word || old.selected?.ring != selected?.ring ||
      old.outerRadius != outerRadius;
}

// ─── Screen ───────────────────────────────────────────────────────────────────

class EmotionWheelScreen extends StatefulWidget {
  const EmotionWheelScreen({super.key});

  @override
  State<EmotionWheelScreen> createState() => _EmotionWheelScreenState();
}

class _EmotionWheelScreenState extends State<EmotionWheelScreen> {
  EmotionEntry? _selected;
  final List<EmotionEntry> _history = [];
  String _filter = 'all'; // all | core | mid | outer

  static const _filterLabels = {
    'all': 'Any',
    'core': 'Core only',
    'mid': 'Feelings',
    'outer': 'Nuanced',
  };

  void _select(EmotionEntry entry) {
    if (SettingsService.instance.hapticsEnabled) HapticFeedback.selectionClick();
    setState(() {
      _selected = entry;
      _history.insert(0, entry);
      if (_history.length > 8) _history.removeLast();
    });
    if (SettingsService.instance.ttsEnabled) TtsService.instance.speak(entry.word);
  }

  void _pickRandom() {
    final pool = _filter == 'all'
        ? _kFlatEmotions
        : _kFlatEmotions.where((e) => e.ring == _filter).toList();
    if (pool.isEmpty) return;
    final rand = pool[Random().nextInt(pool.length)];
    _select(rand);
  }

  void _onWheelTap(Offset position, Offset center, double outerRadius) {
    for (final seg in _kSegments.reversed) {
      if (seg.contains(center, outerRadius, position)) {
        _select(seg.emotion);
        return;
      }
    }
  }

  String _ringLabel(String ring) => switch (ring) {
        'core' => 'Core Emotion',
        'mid' => 'Feeling',
        _ => 'Nuance',
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0F),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                    color: const Color(0xFFF2F2F4).withValues(alpha: 0.6),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Text(
                    'emotion wheel',
                    style: GoogleFonts.caveat(
                      color: const Color(0xFFF2F2F4),
                      fontSize: 32,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            // Scrollable body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Wheel
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final side = constraints.maxWidth;
                          final center = Offset(side / 2, side / 2);
                          final outerRadius = side / 2 * 0.93;
                          return GestureDetector(
                            onTapUp: (d) => _onWheelTap(d.localPosition, center, outerRadius),
                            child: CustomPaint(
                              size: Size(side, side),
                              painter: _WheelPainter(
                                selected: _selected,
                                center: center,
                                outerRadius: outerRadius,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    // Selected display
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: _selected != null
                              ? _selected!.color.withValues(alpha: 0.12)
                              : const Color(0xFF1A1A1E),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _selected != null
                                ? _selected!.color.withValues(alpha: 0.4)
                                : const Color(0xFF2C2C30),
                          ),
                        ),
                        child: _selected != null
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${_ringLabel(_selected!.ring)} · ${_selected!.category}'.toUpperCase(),
                                    style: TextStyle(
                                      color: _selected!.color,
                                      fontSize: 11,
                                      letterSpacing: 2,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _selected!.word,
                                    style: GoogleFonts.caveat(
                                      color: const Color(0xFFF2F2F4),
                                      fontSize: 48,
                                      fontWeight: FontWeight.w600,
                                      height: 1.1,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  GestureDetector(
                                    onTap: () => setState(() => _selected = null),
                                    child: Text(
                                      'Clear',
                                      style: TextStyle(
                                        color: const Color(0xFFF2F2F4).withValues(alpha: 0.3),
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : Center(
                                child: Text(
                                  'tap any segment to select an emotion',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: const Color(0xFFF2F2F4).withValues(alpha: 0.3),
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Random picker
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A1A1E),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF2C2C30)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'RANDOM',
                              style: TextStyle(
                                color: const Color(0xFFF2F2F4).withValues(alpha: 0.35),
                                fontSize: 11,
                                letterSpacing: 2,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _filterLabels.entries.map((e) {
                                final active = _filter == e.key;
                                return GestureDetector(
                                  onTap: () => setState(() => _filter = e.key),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 120),
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? const Color(0xFFF2F2F4)
                                          : const Color(0xFFF2F2F4).withValues(alpha: 0.06),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: active
                                            ? const Color(0xFFF2F2F4)
                                            : const Color(0xFFF2F2F4).withValues(alpha: 0.15),
                                      ),
                                    ),
                                    child: Text(
                                      e.value,
                                      style: TextStyle(
                                        color: active ? const Color(0xFF0D0D0F) : const Color(0xFFF2F2F4).withValues(alpha: 0.6),
                                        fontSize: 13,
                                        fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 12),
                            GestureDetector(
                              onTap: _pickRandom,
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF2F2F4),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  'Pick random emotion',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Color(0xFF0D0D0F),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // History
                    if (_history.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A1A1E),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFF2C2C30)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'RECENT',
                                style: TextStyle(
                                  color: const Color(0xFFF2F2F4).withValues(alpha: 0.35),
                                  fontSize: 11,
                                  letterSpacing: 2,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 10),
                              for (final item in _history)
                                GestureDetector(
                                  onTap: () => _select(item),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 5),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: BoxDecoration(
                                            color: item.color,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          item.word,
                                          style: const TextStyle(
                                            color: Color(0xFFF2F2F4),
                                            fontSize: 14,
                                          ),
                                        ),
                                        const Spacer(),
                                        Text(
                                          item.category,
                                          style: TextStyle(
                                            color: const Color(0xFFF2F2F4).withValues(alpha: 0.3),
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
