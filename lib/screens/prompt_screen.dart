import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/prompt_service.dart';
import '../services/settings_service.dart';
import '../services/tts_service.dart';
import 'emotion_wheel_screen.dart';

class PromptScreen extends StatefulWidget {
  const PromptScreen({super.key});

  @override
  State<PromptScreen> createState() => _PromptScreenState();
}

class _PromptScreenState extends State<PromptScreen> {
  static const _categories = [
    ('Word', 'nouns', Color(0xFFFFD93D)),
    ('Emotion', 'emotions', Color(0xFFC77DFF)),
    ('Place', 'locations', Color(0xFF4ECDC4)),
    ('Job', 'occupations', Color(0xFF06D6A0)),
    ('Relationship', 'relationships', Color(0xFFFF6B6B)),
  ];

  int _selectedCategory = 0;
  String _prompt = '';

  Color get _currentColor => _categories[_selectedCategory].$3;

  @override
  void initState() {
    super.initState();
    _newPrompt();
  }

  void _newPrompt() {
    if (SettingsService.instance.hapticsEnabled) HapticFeedback.selectionClick();
    final cat = _categories[_selectedCategory].$2;
    setState(() {
      _prompt = PromptService.getRandom(cat);
    });
  }

  void _speakPrompt() => TtsService.instance.speak(_prompt);

  void _selectCategory(int index) {
    setState(() => _selectedCategory = index);
    _newPrompt();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0F),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 12, 0),
              child: Row(
                children: [
                  Text(
                    'prompts',
                    style: GoogleFonts.caveat(
                      color: const Color(0xFFF2F2F4),
                      fontSize: 40,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  if (_categories[_selectedCategory].$2 == 'emotions')
                    IconButton(
                      icon: const Icon(Icons.donut_large_rounded),
                      color: const Color(0xFFC77DFF),
                      tooltip: 'Open emotion wheel',
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const EmotionWheelScreen()),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _CategoryTabs(
              categories: _categories.map((c) => (c.$1, c.$3)).toList(),
              selected: _selectedCategory,
              onTap: _selectCategory,
            ),
            Expanded(
              child: _PromptDisplay(
                prompt: _prompt,
                color: _currentColor,
                onNew: _newPrompt,
                onSpeak: _speakPrompt,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryTabs extends StatelessWidget {
  final List<(String, Color)> categories;
  final int selected;
  final ValueChanged<int> onTap;

  const _CategoryTabs({
    required this.categories,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (int i = 0; i < categories.length; i++)
            GestureDetector(
              onTap: () => onTap(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: i == selected
                      ? categories[i].$2.withValues(alpha: 0.20)
                      : categories[i].$2.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: i == selected
                        ? categories[i].$2
                        : categories[i].$2.withValues(alpha: 0.35),
                    width: i == selected ? 1.5 : 1,
                  ),
                ),
                child: Text(
                  categories[i].$1,
                  style: TextStyle(
                    color: i == selected
                        ? categories[i].$2
                        : categories[i].$2.withValues(alpha: 0.55),
                    fontSize: 13,
                    fontWeight:
                        i == selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PromptDisplay extends StatefulWidget {
  final String prompt;
  final Color color;
  final VoidCallback onNew;
  final VoidCallback onSpeak;

  const _PromptDisplay({
    required this.prompt,
    required this.color,
    required this.onNew,
    required this.onSpeak,
  });

  @override
  State<_PromptDisplay> createState() => _PromptDisplayState();
}

class _PromptDisplayState extends State<_PromptDisplay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();
  }

  @override
  void didUpdateWidget(_PromptDisplay old) {
    super.didUpdateWidget(old);
    if (old.prompt != widget.prompt || old.color != widget.color) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onNew,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: FadeTransition(
                  opacity: _fade,
                  child: Text(
                    widget.prompt,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.caveat(
                      color: const Color(0xFFF2F2F4),
                      fontSize: 56,
                      fontWeight: FontWeight.w600,
                      height: 1.1,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 40),
              child: Column(
                children: [
                  Text(
                    'tap anywhere for new prompt',
                    style: TextStyle(
                      color: const Color(0xFFF2F2F4).withValues(alpha: 0.25),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: widget.onSpeak,
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: widget.color.withValues(alpha: 0.10),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: widget.color.withValues(alpha: 0.5),
                              width: 1.5,
                            ),
                          ),
                          child: Icon(
                            Icons.volume_up_rounded,
                            color: widget.color.withValues(alpha: 0.7),
                            size: 22,
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      GestureDetector(
                        onTap: widget.onNew,
                        child: Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: widget.color.withValues(alpha: 0.25),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: widget.color,
                              width: 1.5,
                            ),
                          ),
                          child: Icon(
                            Icons.refresh_rounded,
                            color: widget.color,
                            size: 28,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
