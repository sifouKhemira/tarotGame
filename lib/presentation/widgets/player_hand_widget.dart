import 'package:flutter/material.dart';

import '../../domain/entities/card.dart' as game_card;
import 'card_widget.dart';

class PlayerHandWidget extends StatelessWidget {
  final List<game_card.Card> cards;
  final Function(game_card.Card) onCardTap;

  const PlayerHandWidget({
    Key? key,
    required this.cards,
    required this.onCardTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          const Text(
            'Vos cartes',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: cards.map((card) {
                    return CardWidget(
                      card: card,
                      onTap: () => onCardTap(card),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}