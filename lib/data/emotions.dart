import 'package:flutter/material.dart';

class EmotionEntry {
  final String word;
  final String ring; // 'core', 'mid', 'outer'
  final String category;
  final Color color;

  const EmotionEntry({
    required this.word,
    required this.ring,
    required this.category,
    required this.color,
  });
}

class EmotionMid {
  final String name;
  final List<String> outer;
  const EmotionMid({required this.name, required this.outer});
}

class EmotionCore {
  final String core;
  final Color color;
  final List<EmotionMid> mid;
  const EmotionCore({required this.core, required this.color, required this.mid});
}

const List<EmotionCore> kEmotionWheel = [
  EmotionCore(core: 'Anger', color: Color(0xFFD45C8A), mid: [
    EmotionMid(name: 'Rage', outer: ['Hate', 'Hostile']),
    EmotionMid(name: 'Exasperated', outer: ['Agitated', 'Frustrated']),
    EmotionMid(name: 'Irritable', outer: ['Annoyed', 'Aggravated']),
    EmotionMid(name: 'Envy', outer: ['Resentful', 'Jealous']),
    EmotionMid(name: 'Disgust', outer: ['Contempt', 'Revolted']),
  ]),
  EmotionCore(core: 'Sadness', color: Color(0xFF7B8FD4), mid: [
    EmotionMid(name: 'Suffering', outer: ['Agony', 'Hurt']),
    EmotionMid(name: 'Sadness', outer: ['Depressed', 'Sorrow']),
    EmotionMid(name: 'Disappointed', outer: ['Dismayed', 'Displeased']),
    EmotionMid(name: 'Shameful', outer: ['Regretful', 'Guilty']),
    EmotionMid(name: 'Neglected', outer: ['Isolated', 'Lonely']),
    EmotionMid(name: 'Despair', outer: ['Grief', 'Powerless']),
  ]),
  EmotionCore(core: 'Surprise', color: Color(0xFF6ECFBE), mid: [
    EmotionMid(name: 'Stunned', outer: ['Shocked', 'Dismayed']),
    EmotionMid(name: 'Confused', outer: ['Disillusioned', 'Perplexed']),
    EmotionMid(name: 'Amazed', outer: ['Astonished', 'Awe-struck']),
    EmotionMid(name: 'Overcome', outer: ['Speechless', 'Astounded']),
    EmotionMid(name: 'Moved', outer: ['Stimulated', 'Touched']),
  ]),
  EmotionCore(core: 'Joy', color: Color(0xFF8FD46E), mid: [
    EmotionMid(name: 'Content', outer: ['Pleased', 'Satisfied']),
    EmotionMid(name: 'Happy', outer: ['Amused', 'Delighted']),
    EmotionMid(name: 'Cheerful', outer: ['Jovial', 'Blissful']),
    EmotionMid(name: 'Proud', outer: ['Triumphant', 'Illustrious']),
    EmotionMid(name: 'Optimistic', outer: ['Eager', 'Hopeful']),
    EmotionMid(name: 'Enthusiastic', outer: ['Excited', 'Zeal']),
    EmotionMid(name: 'Elation', outer: ['Euphoric', 'Jubilation']),
    EmotionMid(name: 'Enthralled', outer: ['Enchanted', 'Rapture']),
  ]),
  EmotionCore(core: 'Love', color: Color(0xFFD4CC6E), mid: [
    EmotionMid(name: 'Affectionate', outer: ['Romantic', 'Fondness']),
    EmotionMid(name: 'Longing', outer: ['Sentimental', 'Attracted']),
    EmotionMid(name: 'Desire', outer: ['Passion', 'Infatuation']),
    EmotionMid(name: 'Tenderness', outer: ['Caring', 'Compassionate']),
    EmotionMid(name: 'Peaceful', outer: ['Relieved', 'Satisfied']),
  ]),
  EmotionCore(core: 'Fear', color: Color(0xFFE8956E), mid: [
    EmotionMid(name: 'Scared', outer: ['Helpless', 'Frightened']),
    EmotionMid(name: 'Terror', outer: ['Hysterical', 'Panic']),
    EmotionMid(name: 'Insecure', outer: ['Inferior', 'Inadequate']),
    EmotionMid(name: 'Nervous', outer: ['Worried', 'Anxious']),
    EmotionMid(name: 'Horror', outer: ['Mortified', 'Dread']),
  ]),
];

List<EmotionEntry> buildFlatEmotionList() {
  final result = <EmotionEntry>[];
  for (final e in kEmotionWheel) {
    result.add(EmotionEntry(word: e.core, ring: 'core', category: e.core, color: e.color));
    for (final m in e.mid) {
      result.add(EmotionEntry(word: m.name, ring: 'mid', category: e.core, color: e.color));
      for (final o in m.outer) {
        result.add(EmotionEntry(word: o, ring: 'outer', category: e.core, color: e.color));
      }
    }
  }
  return result;
}
