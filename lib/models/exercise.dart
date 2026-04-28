import 'package:phosphor_flutter/phosphor_flutter.dart';

enum Tier { free, paid }

enum TimerMode { countdown, autoAdvance, segmented, openEnded }

enum PromptMode { wordPair, single, emotion, none }

class ExerciseSegment {
  final String label;
  final String hint;
  final int durationSeconds;

  const ExerciseSegment({
    required this.label,
    required this.hint,
    required this.durationSeconds,
  });
}

class ExercisePhase {
  final String label;
  final String hint;
  final int triggerAtSecond;

  const ExercisePhase({
    required this.label,
    required this.hint,
    required this.triggerAtSecond,
  });
}

class ScaffoldLine {
  final String speaker;
  final String instruction;

  const ScaffoldLine({required this.speaker, required this.instruction});
}

class Exercise {
  final String id;
  final String title;
  final String tagline;
  final String description;
  final Tier tier;
  final TimerMode timerMode;
  final PromptMode promptMode;
  final List<String> promptCategories;

  final int? defaultDurationSeconds;
  final int? minDurationSeconds;
  final int? maxDurationSeconds;

  final List<ExerciseSegment>? segments;
  final List<ExercisePhase>? phases;
  final List<ScaffoldLine>? scaffold;
  final List<String>? modes;

  final bool hasRepCounter;
  final bool hasChecklist;
  final List<String>? checklistItems;
  final bool supportsDrivingMode;

  final String colorHex;
  final PhosphorIconData icon;

  const Exercise({
    required this.id,
    required this.title,
    required this.tagline,
    required this.description,
    required this.tier,
    required this.timerMode,
    required this.promptMode,
    this.promptCategories = const [],
    this.defaultDurationSeconds,
    this.minDurationSeconds,
    this.maxDurationSeconds,
    this.segments,
    this.phases,
    this.scaffold,
    this.modes,
    this.hasRepCounter = false,
    this.hasChecklist = false,
    this.checklistItems,
    this.supportsDrivingMode = true,
    required this.colorHex,
    required this.icon,
  });
}
