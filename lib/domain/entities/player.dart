enum PlayerType { human, bot }

class Player {
  final String id;
  final String name;
  final PlayerType type;
  final List hand;
  final List ordinaryCards; // Paquet face visible
  int score;
  int currentBid;
  int tricksWon;

  Player({
    required this.id,
    required this.name,
    required this.type,
    this.hand = const [],
    this.ordinaryCards = const [],
    this.score = 0,
    this.currentBid = 0,
    this.tricksWon = 0,
  });

  Player copyWith({
    List? hand,
    List? ordinaryCards,
    int? score,
    int? currentBid,
    int? tricksWon,
  }) {
    return Player(
      id: this.id,
      name: this.name,
      type: this.type,
      hand: hand ?? this.hand,
      ordinaryCards: ordinaryCards ?? this.ordinaryCards,
      score: score ?? this.score,
      currentBid: currentBid ?? this.currentBid,
      tricksWon: tricksWon ?? this.tricksWon,
    );
  }
}