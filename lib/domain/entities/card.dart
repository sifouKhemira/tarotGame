enum CardSuit { clubs, spades, diamonds, hearts, trump, excuse }
enum CardRank {
  two, three, four, five, six, seven, eight, nine, ten,
  jack, knight, queen, king, ace, // Cartes ordinaires
  trump1, trump2,  trump21, // Atouts there is others cards here we need to add dont forget them
excuse // L'excuse
}

class Card {
  final CardSuit suit;
  final CardRank rank;
  final int value; // Pour les atouts: 1-21, excuse: 0 ou 22

  Card({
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
}