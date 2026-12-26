/// Memory-pair rules for a small board. No timer and no lose state.
library;

enum PicnicFace { berry, bunny, sandwich, apple, fox, bread }

class PicnicCard {
  PicnicCard({required this.face, this.faceUp = false, this.matched = false});

  final PicnicFace face;
  bool faceUp;
  bool matched;

  PicnicCard copy() =>
      PicnicCard(face: face, faceUp: faceUp, matched: matched);

  Map<String, Object> toJson() => {
    'face': face.name,
    'faceUp': faceUp,
    'matched': matched,
  };

  factory PicnicCard.fromJson(Map<String, dynamic> json) {
    return PicnicCard(
      face: PicnicFace.values.byName(json['face'] as String),
      faceUp: json['faceUp'] as bool,
      matched: json['matched'] as bool,
    );
  }
}

class PairBoard {
  PairBoard(this.cards, {this.moves = 0, this.firstIndex});

  final List<PicnicCard> cards;
  int moves;
  int? firstIndex;

  /// Level one is three pairs on a 2x3 blanket.
  factory PairBoard.levelOne({List<PicnicFace>? order}) {
    final faces = order ??
        <PicnicFace>[
          PicnicFace.berry,
          PicnicFace.bunny,
          PicnicFace.sandwich,
          PicnicFace.bunny,
          PicnicFace.sandwich,
          PicnicFace.berry,
        ];
    return PairBoard([for (final face in faces) PicnicCard(face: face)]);
  }

  bool get isWon => cards.isNotEmpty && cards.every((card) => card.matched);

  /// Flips [index]. Returns a short result name for the UI.
  FlipResult flip(int index) {
    if (index < 0 || index >= cards.length) return FlipResult.ignored;
    final card = cards[index];
    if (card.matched || card.faceUp) return FlipResult.ignored;

    final open = firstIndex;
    if (open == null) {
      card.faceUp = true;
      firstIndex = index;
      return FlipResult.first;
    }
    if (open == index) return FlipResult.ignored;

    card.faceUp = true;
    moves += 1;
    final other = cards[open];
    firstIndex = null;
    if (other.face == card.face) {
      other.matched = true;
      card.matched = true;
      return isWon ? FlipResult.won : FlipResult.match;
    }
    return FlipResult.mismatch;
  }

  void hideMismatches() {
    for (final card in cards) {
      if (!card.matched) card.faceUp = false;
    }
    firstIndex = null;
  }

  void revealAll() {
    for (final card in cards) {
      card.faceUp = true;
    }
  }

  void hideUnmatched() {
    for (final card in cards) {
      if (!card.matched) card.faceUp = false;
    }
  }

  Map<String, Object> toJson() => {
    'moves': moves,
    'cards': cards.map((card) => card.toJson()).toList(),
  };

  factory PairBoard.fromJson(Map<String, dynamic> json) {
    final raw = json['cards'] as List<dynamic>;
    return PairBoard(
      raw
          .map((item) => PicnicCard.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
      moves: json['moves'] as int,
    );
  }
}

enum FlipResult { ignored, first, match, mismatch, won }
