import 'dart:math';
import '../data/word_lists.dart';

class PromptService {
  static final _random = Random();

  static String _pick(List<String> list) => list[_random.nextInt(list.length)];

  static List<String> getWordPair() {
    final a = _pick(kNouns);
    String b;
    do {
      b = _pick(kNouns);
    } while (b == a);
    return [a, b];
  }

  static String getRandom(String category) {
    return switch (category) {
      'nouns' => _pick(kNouns),
      'emotions' => _pick([...kEmotionsCore, ...kEmotionsMiddle, ...kEmotionsOuter]),
      'emotions_core' => _pick(kEmotionsCore),
      'emotions_mid' => _pick(kEmotionsMiddle),
      'emotions_outer' => _pick(kEmotionsOuter),
      'locations' => _pick(kLocations),
      'occupations' => _pick(kOccupations),
      'relationships' => _pick(kRelationships),
      _ => _pick(kNouns),
    };
  }

  static String getRandomFromCategories(List<String> categories) {
    final category = categories[_random.nextInt(categories.length)];
    return getRandom(category);
  }

  static String getRandomEmotion({String ring = 'any'}) {
    return switch (ring) {
      'core' => _pick(kEmotionsCore),
      'mid' => _pick(kEmotionsMiddle),
      'outer' => _pick(kEmotionsOuter),
      _ => _pick([...kEmotionsCore, ...kEmotionsMiddle, ...kEmotionsOuter]),
    };
  }
}
