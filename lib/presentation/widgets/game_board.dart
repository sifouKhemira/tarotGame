import 'package:flutter/material.dart';

import '../../domain/entities/game_state.dart';
import 'card_widget.dart';

class GameBoard extends StatelessWidget {
  final GameState gameState;

  const GameBoard({Key? key, required this.gameState}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Informations du tour
          _buildRoundInfo(),

          const SizedBox(height: 16),

          // Pli en cours
          if (gameState.currentTrick.isNotEmpty)
            _buildCurrentTrick(),

          const SizedBox(height: 16),

          // Information sur le joueur courant
          _buildCurrentPlayerInfo(),
        ],
      ),
    );
  }

  Widget _buildRoundInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            'Tour ${gameState.currentRound}/5',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${gameState.cardsPerRound} carte${gameState.cardsPerRound > 1 ? 's' : ''} par joueur',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
          if (gameState.phase == GamePhase.bidding)
            const Text(
              'Phase de paris',
              style: TextStyle(
                fontSize: 14,
                color: Colors.orangeAccent,
              ),
            )
          else if (gameState.phase == GamePhase.playing)
            const Text(
              'Phase de jeu',
              style: TextStyle(
                fontSize: 14,
                color: Colors.lightGreenAccent,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCurrentTrick() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Text(
            'Pli en cours',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: gameState.currentTrick.map((card) {
              return CardWidget(
                card: card,
                width: 90,
                height: 150,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentPlayerInfo() {
    final currentPlayer = gameState.currentPlayer;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue, width: 2),
      ),
      child: Text(
        gameState.phase == GamePhase.bidding
            ? '${currentPlayer.name} doit parier'
            : 'Tour de ${currentPlayer.name}',
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}