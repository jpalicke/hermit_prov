import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../models/exercise.dart';

final List<Exercise> kExercises = [
  Exercise(
    id: 'cat-clock',
    title: 'Cat / Clock',
    tagline: 'Association & justification',
    description:
        'Two unrelated words. Connect them out loud. Don\'t stop talking.',
    tier: Tier.free,
    timerMode: TimerMode.countdown,
    promptMode: PromptMode.wordPair,
    promptCategories: ['nouns'],
    defaultDurationSeconds: 180,
    minDurationSeconds: 120,
    maxDurationSeconds: 300,
    supportsDrivingMode: true,
    colorHex: '#FFD93D',
    icon: PhosphorIcons.cat(PhosphorIconsStyle.fill),
  ),

  Exercise(
    id: 'character-creation',
    title: 'Character Creation',
    tagline: 'Physicality → face → voice',
    description: 'Build a character, monologue, switch, return.',
    tier: Tier.paid,
    timerMode: TimerMode.segmented,
    promptMode: PromptMode.none,
    segments: [
      ExerciseSegment(
        label: 'Character 1',
        hint: 'Physicality → face → voice',
        durationSeconds: 60,
      ),
      ExerciseSegment(
        label: 'Character 2',
        hint: 'Completely different',
        durationSeconds: 60,
      ),
      ExerciseSegment(
        label: 'Character 1 returns',
        hint: 'Pick up their essence',
        durationSeconds: 60,
      ),
      ExerciseSegment(
        label: 'Character 2 returns',
        hint: 'Land it',
        durationSeconds: 60,
      ),
    ],
    supportsDrivingMode: true,
    colorHex: '#FF6B6B',
    icon: PhosphorIcons.maskHappy(PhosphorIconsStyle.fill),
  ),

  Exercise(
    id: 'two-char-scenes',
    title: 'Two-Character Scenes',
    tagline: 'Scene craft, solo',
    description:
        'Grab a prompt. Play both characters. Establish, complicate, heighten.',
    tier: Tier.paid,
    timerMode: TimerMode.openEnded,
    promptMode: PromptMode.single,
    promptCategories: ['nouns', 'locations', 'occupations', 'relationships'],
    hasChecklist: true,
    checklistItems: [
      'Established base reality',
      'Introduced an unusual thing',
      'Heightened',
    ],
    supportsDrivingMode: true,
    colorHex: '#4ECDC4',
    icon: PhosphorIcons.chats(PhosphorIconsStyle.fill),
  ),

  Exercise(
    id: 'atoc-drill',
    title: 'A-to-C Drill',
    tagline: '30 sec / prompt. Go fast.',
    description: 'New prompt every 30s. Association → bad idea → initiation.',
    tier: Tier.paid,
    timerMode: TimerMode.autoAdvance,
    promptMode: PromptMode.single,
    promptCategories: ['nouns', 'emotions', 'locations'],
    defaultDurationSeconds: 30,
    phases: [
      ExercisePhase(
        label: 'A → C Association',
        hint: 'X makes me think of Y…',
        triggerAtSecond: 0,
      ),
      ExercisePhase(
        label: 'Find the Bad Idea',
        hint: 'What\'s a slightly bad idea?',
        triggerAtSecond: 9,
      ),
      ExercisePhase(
        label: 'Initiation Line',
        hint: 'Step out and say…',
        triggerAtSecond: 19,
      ),
    ],
    hasRepCounter: true,
    supportsDrivingMode: true,
    colorHex: '#C77DFF',
    icon: PhosphorIcons.lightning(PhosphorIconsStyle.fill),
  ),

  Exercise(
    id: 'five-line-game',
    title: 'Five Line Game',
    tagline: 'Game muscle in 5 lines',
    description:
        '5 lines, strict structure. Base reality → add → unusual → frame → justify.',
    tier: Tier.paid,
    timerMode: TimerMode.openEnded,
    promptMode: PromptMode.single,
    promptCategories: ['nouns', 'locations', 'occupations'],
    scaffold: [
      ScaffoldLine(speaker: 'C1', instruction: 'Establish base reality'),
      ScaffoldLine(speaker: 'C2', instruction: 'Gentle yes — add to reality'),
      ScaffoldLine(speaker: 'C1', instruction: 'Introduce an unusual thing'),
      ScaffoldLine(speaker: 'C2', instruction: 'Frame the unusual thing'),
      ScaffoldLine(speaker: 'C1', instruction: 'Justify or heighten'),
    ],
    modes: ['Justify', 'Heighten'],
    hasRepCounter: true,
    supportsDrivingMode: false,
    colorHex: '#06D6A0',
    icon: PhosphorIcons.listNumbers(PhosphorIconsStyle.fill),
  ),
];
