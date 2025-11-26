enum CardSuit { clubs, spades, diamonds, hearts, trump, excuse }

enum CardRank {
  // Ordinary cards (14)
  two, three, four, five, six, seven, eight, nine, ten,
  jack, knight, queen, king, ace,

  // Trumps (21) - You must define ALL of them for the loop to work
  trump1, trump2, trump3, trump4, trump5,
  trump6, trump7, trump8, trump9, trump10,
  trump11, trump12, trump13, trump14, trump15,
  trump16, trump17, trump18, trump19, trump20,
  trump21,

  // Excuse (1)
  excuse
}

class Card {
  final CardSuit suit;
  final CardRank rank;
  final int value; // Pour les atouts: 1-21, excuse: 0 ou 22

  const Card({
    required this.suit,
    required this.rank,
    required this.value,
  });

  bool get isTrump => suit == CardSuit.trump;
  bool get isExcuse => suit == CardSuit.excuse;

  // Compare deux cartes selon les règles du jeu
  int compareTo(Card other) {
    if (this.isExcuse) return -1; // L'excuse perd toujours
    if (other.isExcuse) return 1;

    if (this.isTrump && other.isTrump) {
      return this.value.compareTo(other.value);
    }

    if (this.isTrump) return 1;
    if (other.isTrump) return -1;

    // Même couleur
    if (this.suit == other.suit) {
      return this.value.compareTo(other.value);
    }

    return 0; // Couleurs différentes, pas de comparaison
  }

  @override
  String toString() => '$rank of $suit';
}