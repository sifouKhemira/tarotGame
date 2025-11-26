import 'package:flutter/material.dart';

import '../../domain/entities/game_state.dart';

class ScoreBoard extends StatelessWidget {
  final GameState gameState;

  const ScoreBoard({Key? key, required this.gameState}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: gameState.players.map((player) {
          final isCurrentPlayer = player.id == gameState.currentPlayer.id;
          final hasBid = gameState.phase == GamePhase.playing ||
              gameState.phase == GamePhase.scoring;

          return Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isCurrentPlayer
                    ? Colors.blue.withOpacity(0.3)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isCurrentPlayer ? Colors.blue : Colors.white30,
                  width: 2,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    player.name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isCurrentPlayer
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${player.score} pts',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: player.score <= 3
                          ? Colors.red
                          : Colors.lightGreenAccent,
                    ),
                  ),
                  if (hasBid && player.currentBid >= 0) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Pari: ${player.currentBid}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                    Text(
                      'Plis: ${player.tricksWon}',
                      style: TextStyle(
                        fontSize: 12,
                        color: player.tricksWon == player.currentBid
                            ? Colors.lightGreenAccent
                            : Colors.orangeAccent,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}