class Question {
  final String id;
  final String text;
  final List<String> options;
  final String correctAnswer;
  final String difficulty;

  Question({
    required this.id, 
    required this.text, 
    required this.options, 
    required this.correctAnswer, 
    required this.difficulty
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as String? ?? 'unknown_id',
      text: json['text'] as String? ?? 'Missing question text',
      options: (json['options'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ?? [],
      correctAnswer: json['correctAnswer'] as String? ?? '',
      difficulty: json['difficulty'] as String? ?? 'Medium',
    );
  }
}

class Tile {
  final String id;
  final String name;
  final String type;
  final String rarity;

  Tile({
    required this.id, 
    required this.name, 
    required this.type, 
    required this.rarity
  });

  factory Tile.fromJson(Map<String, dynamic> json) {
    return Tile(
      id: json['id'] as String? ?? 'unknown_tile',
      name: json['name'] as String? ?? 'Unknown',
      type: json['type'] as String? ?? 'Wild',
      rarity: json['rarity'] as String? ?? 'Common',
    );
  }
}

class Combo {
  final String name;
  final List<String> requiredTileIds;
  final int points;

  Combo({
    required this.name, 
    required this.requiredTileIds, 
    required this.points
  });

  factory Combo.fromJson(Map<String, dynamic> json) {
    int parsedPoints = 0;
    if (json['points'] != null) {
      if (json['points'] is int) {
        parsedPoints = json['points'];
      } else if (json['points'] is String) {
        parsedPoints = int.tryParse(json['points']) ?? 0;
      }
    }

    return Combo(
      name: json['name'] as String? ?? 'Unnamed Combo',
      requiredTileIds: (json['requiredTileIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ?? [],
      points: parsedPoints,
    );
  }
}