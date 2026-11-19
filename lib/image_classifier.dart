import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:dev_mobile_flutter_miage/image_classifier_stub.dart'
    if (dart.library.js_interop) 'package:dev_mobile_flutter_miage/image_classifier_web.dart';

const List<String> kActivityCategories = <String>[
  'Sport',
  'Shopping',
  'Culture',
  'Détente',
  'Gastronomie',
  'Loisirs',
];

abstract class ActivityImageClassifier {
  Future<String> classify(Uint8List imageBytes, {String? fileName});
}

const Map<String, List<String>> _categoryKeywords = <String, List<String>>{
  'Sport': <String>[
    'sport',
    'sports',
    'tennis',
    'racket',
    'racquet',
    'soccer',
    'football',
    'basketball',
    'volleyball',
    'baseball',
    'rugby',
    'golf',
    'swimming',
    'swim',
    'surf',
    'ski',
    'snowboard',
    'skate',
    'skateboard',
    'bicycle',
    'bike',
    'cycling',
    'mountain bike',
    'climb',
    'climbing',
    'escalade',
    'hiking',
    'trail',
    'running',
    'marathon',
    'gym',
    'dumbbell',
    'barbell',
    'yoga',
    'fitness',
    'kayak',
    'canoe',
    'paddle',
    'rowing',
    'boxing',
    'martial',
    'equestrian',
    'stadium',
    'athlete',
    'jersey',
    'running shoe',
    'sneaker',
    'velo',
    'natation',
    'course',
    'randonnee',
    'cliff',
    'alp',
    'mountain',
    'soccer ball',
    'tennis ball',
    'golf ball',
    'ping-pong ball',
    'rugby ball',
    'scuba diver',
    'snorkel',
    'bicycle-built-for-two',
  ],
  'Shopping': <String>[
    'shopping',
    'shop',
    'store',
    'mall',
    'boutique',
    'market',
    'supermarket',
    'grocery',
    'handbag',
    'backpack',
    'purse',
    'tote',
    'shopping cart',
    'clothes',
    'clothing',
    'dress',
    'shirt',
    'suit',
    'jacket',
    'coat',
    'shoe',
    'high heel',
    'boot',
    'sunglasses',
    'jewelry',
    'perfume',
    'fashion',
    'magasin',
    'achat',
    'vetement',
    'mode',
  ],
  'Culture': <String>[
    'culture',
    'museum',
    'musee',
    'gallery',
    'art',
    'painting',
    'sculpture',
    'statue',
    'monument',
    'castle',
    'palace',
    'chateau',
    'cathedral',
    'church',
    'temple',
    'mosque',
    'library',
    'book',
    'theater',
    'theatre',
    'cinema',
    'opera',
    'concert',
    'orchestra',
    'piano',
    'guitar',
    'violin',
    'cello',
    'exhibition',
    'exposition',
    'expo',
    'louvre',
    'histoire',
    'historique',
  ],
  'Détente': <String>[
    'detente',
    'relax',
    'relaxation',
    'spa',
    'massage',
    'sauna',
    'jacuzzi',
    'hot tub',
    'bathtub',
    'beach',
    'seashore',
    'coast',
    'ocean',
    'sea',
    'lake',
    'sunset',
    'sunrise',
    'hammock',
    'lounge',
    'park',
    'garden',
    'flower',
    'forest',
    'nature',
    'zen',
    'meditation',
    'wellness',
    'bien etre',
    'plage',
    'repos',
    'promontory',
    'sandbar',
    'lakeside',
    'valley',
    'coral reef',
  ],
  'Gastronomie': <String>[
    'gastronomie',
    'food',
    'restaurant',
    'cafe',
    'coffee',
    'espresso',
    'tea',
    'wine',
    'beer',
    'cocktail',
    'meal',
    'dish',
    'pizza',
    'burger',
    'cheeseburger',
    'sandwich',
    'pasta',
    'spaghetti',
    'sushi',
    'salad',
    'soup',
    'steak',
    'seafood',
    'bakery',
    'croissant',
    'cake',
    'pastry',
    'dessert',
    'ice cream',
    'chocolate',
    'cheese',
    'cooking',
    'chef',
    'cuisine',
    'repas',
    'vin',
    'boulangerie',
    'patisserie',
  ],
  'Loisirs': <String>[
    'loisir',
    'loisirs',
    'leisure',
    'game',
    'board game',
    'video game',
    'joystick',
    'arcade',
    'bowling',
    'billiard',
    'pool table',
    'chess',
    'puzzle',
    'amusement',
    'roller coaster',
    'carousel',
    'ferris wheel',
    'zoo',
    'aquarium',
    'camping',
    'tent',
    'picnic',
    'party',
    'festival',
    'balloon',
    'kite',
    'drone',
  ],
};

String _normalizeText(String input) {
  final lower = input.toLowerCase();
  const accents = <String, String>{
    'à': 'a',
    'â': 'a',
    'ä': 'a',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'î': 'i',
    'ï': 'i',
    'ô': 'o',
    'ö': 'o',
    'ù': 'u',
    'û': 'u',
    'ü': 'u',
    'ç': 'c',
  };
  final buffer = StringBuffer();
  for (var i = 0; i < lower.length; i++) {
    final char = lower[i];
    final mapped = accents[char];
    if (mapped != null) {
      buffer.write(mapped);
    } else if (RegExp(r'[a-z0-9]').hasMatch(char)) {
      buffer.write(char);
    } else {
      buffer.write(' ');
    }
  }
  return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

String? _matchCategoryInInputs(Iterable<String> inputs) {
  for (final raw in inputs) {
    final normalized = _normalizeText(raw);
    if (normalized.isEmpty) {
      continue;
    }
    final padded = ' $normalized ';
    for (final entry in _categoryKeywords.entries) {
      for (final keyword in entry.value) {
        if (padded.contains(' $keyword ')) {
          return entry.key;
        }
      }
    }
  }
  return null;
}

String mapImageLabelsToCategory(
  Iterable<String> labels, {
  String? fileName,
}) {
  final fromLabels = _matchCategoryInInputs(labels);
  if (fromLabels != null) {
    return fromLabels;
  }

  if (fileName != null && fileName.trim().isNotEmpty) {
    final fromFileName = _matchCategoryInInputs(<String>[fileName]);
    if (fromFileName != null) {
      return fromFileName;
    }
  }

  return 'Loisirs';
}

class HeuristicActivityImageClassifier implements ActivityImageClassifier {
  const HeuristicActivityImageClassifier();

  @override
  Future<String> classify(Uint8List imageBytes, {String? fileName}) async {
    if (fileName != null && fileName.trim().isNotEmpty) {
      final fromFileName = _matchCategoryInInputs(<String>[fileName]);
      if (fromFileName != null) {
        return fromFileName;
      }
    }

    if (imageBytes.isEmpty) {
      return 'Loisirs';
    }

    // Deterministic byte statistics across the 6 valid categories so offline or
    // unlabeled images always resolve to a valid category.
    final step = imageBytes.length > 4096 ? imageBytes.length ~/ 4096 : 1;
    var hash = imageBytes.length;
    for (var i = 0; i < imageBytes.length; i += step) {
      hash = (hash * 31 + imageBytes[i]) & 0x7fffffff;
    }
    return kActivityCategories[hash % kActivityCategories.length];
  }
}

String detectImageMimeType(Uint8List bytes, {String? fileName}) {
  if (bytes.length >= 4 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47) {
    return 'image/png';
  }
  if (bytes.length >= 12 &&
      bytes[0] == 0x52 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x46 &&
      bytes[8] == 0x57 &&
      bytes[9] == 0x45 &&
      bytes[10] == 0x42 &&
      bytes[11] == 0x50) {
    return 'image/webp';
  }
  if (bytes.length >= 3 &&
      bytes[0] == 0xFF &&
      bytes[1] == 0xD8 &&
      bytes[2] == 0xFF) {
    return 'image/jpeg';
  }

  final lower = (fileName ?? '').trim().toLowerCase();
  if (lower.endsWith('.png')) {
    return 'image/png';
  }
  if (lower.endsWith('.webp')) {
    return 'image/webp';
  }
  return 'image/jpeg';
}

class DefaultActivityImageClassifier implements ActivityImageClassifier {
  const DefaultActivityImageClassifier({
    this.fallback = const HeuristicActivityImageClassifier(),
    this.webTimeout = const Duration(seconds: 20),
  });

  final ActivityImageClassifier fallback;
  final Duration webTimeout;

  @override
  Future<String> classify(Uint8List imageBytes, {String? fileName}) async {
    if (kIsWeb && imageBytes.isNotEmpty) {
      try {
        final mimeType = detectImageMimeType(imageBytes, fileName: fileName);
        final dataUrl = 'data:$mimeType;base64,${base64Encode(imageBytes)}';
        final labels = await classifyDataUrlWithPlatformModel(
          dataUrl,
        ).timeout(webTimeout);
        if (labels.isNotEmpty) {
          return mapImageLabelsToCategory(labels, fileName: fileName);
        }
      } catch (error) {
        debugPrint('Web MobileNet classification fallback: $error');
      }
    }

    return fallback.classify(imageBytes, fileName: fileName);
  }
}
