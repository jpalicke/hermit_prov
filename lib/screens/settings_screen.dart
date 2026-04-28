import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/settings_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool _ttsEnabled;
  late double _speechRate;
  late bool _hapticsEnabled;

  @override
  void initState() {
    super.initState();
    final s = SettingsService.instance;
    _ttsEnabled = s.ttsEnabled;
    _speechRate = s.speechRate;
    _hapticsEnabled = s.hapticsEnabled;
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
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: Text(
                'settings',
                style: GoogleFonts.caveat(
                  color: const Color(0xFFF2F2F4),
                  fontSize: 40,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 32),
            _SectionLabel('Voice'),
            _SettingRow(
              label: 'Read prompts aloud',
              child: Switch(
                value: _ttsEnabled,
                onChanged: (v) {
                  setState(() => _ttsEnabled = v);
                  SettingsService.instance.setTtsEnabled(v);
                },
                activeThumbColor: const Color(0xFFF2F2F4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Speech rate',
                        style: TextStyle(
                          color: _ttsEnabled
                              ? const Color(0xFFF2F2F4)
                              : const Color(0xFFF2F2F4).withValues(alpha: 0.3),
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        _speechRate.toStringAsFixed(2),
                        style: TextStyle(
                          color: const Color(0xFFF2F2F4).withValues(alpha: 0.4),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Slider(
                    value: _speechRate,
                    min: 0.5,
                    max: 1.5,
                    divisions: 20,
                    activeColor: _ttsEnabled
                        ? const Color(0xFFF2F2F4)
                        : const Color(0xFFF2F2F4).withValues(alpha: 0.2),
                    inactiveColor: const Color(0xFF2C2C30),
                    onChanged: _ttsEnabled
                        ? (v) {
                            setState(() => _speechRate = v);
                            SettingsService.instance.setSpeechRate(v);
                          }
                        : null,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'slower',
                        style: TextStyle(
                          color: const Color(0xFFF2F2F4).withValues(alpha: 0.25),
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        'faster',
                        style: TextStyle(
                          color: const Color(0xFFF2F2F4).withValues(alpha: 0.25),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _SectionLabel('Feedback'),
            _SettingRow(
              label: 'Haptics',
              child: Switch(
                value: _hapticsEnabled,
                onChanged: (v) {
                  setState(() => _hapticsEnabled = v);
                  SettingsService.instance.setHapticsEnabled(v);
                },
                activeThumbColor: const Color(0xFFF2F2F4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          color: const Color(0xFFF2F2F4).withValues(alpha: 0.35),
          fontSize: 11,
          letterSpacing: 1.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final String label;
  final Widget child;
  const _SettingRow({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFFF2F2F4),
              fontSize: 15,
            ),
          ),
          child,
        ],
      ),
    );
  }
}
