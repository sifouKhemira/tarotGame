import 'package:flutter/material.dart' hide Card;
import 'package:tarot_africain/core/constants/card_assets.dart';

import '../../domain/entities/card.dart';

class CardWidget extends StatelessWidget {
  final Card card;
  final bool faceUp;
  final bool isSelected;
  final VoidCallback? onTap;
  final double width;
  final double height;

  const CardWidget({
    Key? key,
    required this.card,
    this.faceUp = true,
    this.isSelected = false,
    this.onTap,
    this.width = 80,
    this.height = 120,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        width: width,
        height: height,
        margin: EdgeInsets.symmetric(horizontal: 4),
        transform: Matrix4.identity()
          ..translate(0.0, isSelected ? -20.0 : 0.0),
        child: Stack(
          children: [
            // Carte
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: Offset(2, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  faceUp ? CardAssets.getCardPath(card) : CardAssets.cardBack,
                  width: width,
                  height: height,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    // Fallback si l'image n'est pas trouvée
                    return Container(
                      width: width,
                      height: height,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.black, width: 2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          _getCardLabel(),
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            // Bordure de sélection
            if (isSelected)
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.blue, width: 3),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _getCardLabel() {
    if (card.isExcuse) return 'Excuse';
    if (card.isTrump) return 'A${card.value}';
    return '${_getRankLabel()}${_getSuitSymbol()}';
  }

  String _getRankLabel() {
    switch (card.rank) {
      case CardRank.jack: return 'V';
      case CardRank.knight: return 'C';
      case CardRank.queen: return 'D';
      case CardRank.king: return 'R';
      case CardRank.ace: return 'A';
      default: return '${card.value}';
    }
  }

  String _getSuitSymbol() {
    switch (card.suit) {
      case CardSuit.clubs: return '♣';
      case CardSuit.spades: return '♠';
      case CardSuit.diamonds: return '♦';
      case CardSuit.hearts: return '♥';
      default: return '';
    }
  }
}

// Widget pour une main de cartes
class PlayerHand extends StatelessWidget {
  final List cards;
  final Function(Card) onCardTap;
  final bool faceUp;

  const PlayerHand({
    Key? key,
    required this.cards,
    required this.onCardTap,
    this.faceUp = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140,
      padding: EdgeInsets.all(8),
      child: Center(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: cards.map((card) {
              return CardWidget(
                card: card,
                faceUp: faceUp,
                onTap: () => onCardTap(card),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

// Widget pour le paquet de cartes ordinaires visible
class OrdinaryCardsDisplay extends StatelessWidget {
  final List cards;
  final String playerName;

  const OrdinaryCardsDisplay({
    Key? key,
    required this.cards,
    required this.playerName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          playerName,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 4),
        Container(
          height: 60,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: cards.take(5).map((card) {
              return CardWidget(
                card: card,
                width: 40,
                height: 60,
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}