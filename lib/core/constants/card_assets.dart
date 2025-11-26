import 'package:flutter/material.dart' hide Card;

import '../../domain/entities/card.dart';

class CardAssets {
  // Chemins de base
  static const String _basePath = 'assets/images/cards';
  static const String _clubsPath = '$_basePath/clubs';
  static const String _spadesPath = '$_basePath/spades';
  static const String _diamondsPath = '$_basePath/diamonds';
  static const String _heartsPath = '$_basePath/hearts';
  static const String _trumpsPath = '$_basePath/trumps';

  // Carte spéciale
  static const String excuse = '$_basePath/excuse.png';
  static const String cardBack = '$_basePath/card_back.png';

  // Méthode pour obtenir le chemin d'une carte
  static String getCardPath(Card card) {
    if (card.isExcuse) {
      return excuse;
    }

    if (card.isTrump) {
      return '$_trumpsPath/${card.value}_trump.png';
    }

    final suitPath = _getSuitPath(card.suit);
    final rankName = _getRankName(card.rank);
    return '$suitPath/$rankName.png';
  }

  static String _getSuitPath(CardSuit suit) {
    switch (suit) {
      case CardSuit.clubs:
        return _clubsPath;
      case CardSuit.spades:
        return _spadesPath;
      case CardSuit.diamonds:
        return _diamondsPath;
      case CardSuit.hearts:
        return _heartsPath;
      default:
        return _basePath;
    }
  }

  static String _getRankName(CardRank rank) {
    // Mapper le rank au nom de fichier
    switch (rank) {
      case CardRank.two:
        return '2';
      case CardRank.three:
        return '3';
      case CardRank.four:
        return '4';
      case CardRank.five:
        return '5';
      case CardRank.six:
        return '6';
      case CardRank.seven:
        return '7';
      case CardRank.eight:
        return '8';
      case CardRank.nine:
        return '9';
      case CardRank.ten:
        return '10';
      case CardRank.jack:
        return 'jack';
      case CardRank.knight:
        return 'knight';
      case CardRank.queen:
        return 'queen';
      case CardRank.king:
        return 'king';
      case CardRank.ace:
        return 'ace';
      default:
        return 'unknown';
    }
  }

  // Précharger toutes les images au démarrage
  static Future preloadAllCards(BuildContext context) async {
    final List allCardPaths = [];

    // Ajouter toutes les cartes ordinaires
    for (final suit in [CardSuit.clubs, CardSuit.spades, CardSuit.diamonds, CardSuit.hearts]) {
      for (final rank in [
        CardRank.two, CardRank.three, CardRank.four, CardRank.five,
        CardRank.six, CardRank.seven, CardRank.eight, CardRank.nine,
        CardRank.ten, CardRank.jack, CardRank.knight, CardRank.queen,
        CardRank.king, CardRank.ace
      ]) {
        final card = Card(suit: suit, rank: rank, value: 0);
        allCardPaths.add(getCardPath(card));
      }
    }

    // Ajouter les atouts
    for (int i = 1; i <= 21; i++) {
      allCardPaths.add('$_trumpsPath/${i}_trump.png');
    }

    // Ajouter l'excuse et le dos
    allCardPaths.add(excuse);
    allCardPaths.add(cardBack);

    // Précharger toutes les images
    for (final path in allCardPaths) {
      await precacheImage(AssetImage(path), context);
    }
  }
}