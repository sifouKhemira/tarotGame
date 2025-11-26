import 'package:tarot_africain/domain/entities/player.dart';

enum GamePhase { setup, bidding, playing, scoring, gameOver }

class GameState {
  final List players;
  final int dealerIndex;
  final int currentPlayerIndex;
  final GamePhase phase;
  final int currentRound; // 1-5 (5 cartes, 4, 3, 2, 1)
  final List currentTrick;
  final List bids;
  final bool isLastCardBlind; // Tour 5: carte sur le front

  GameState({
    required this.players,
    this.dealerIndex = 0,
    this.currentPlayerIndex = 0,
    this.phase = GamePhase.setup,
    this.currentRound = 1,
    this.currentTrick = const [],
    this.bids = const [],
    this.isLastCardBlind = false,
  });

  int get cardsPerRound => 6 - currentRound; // Round 1: 5 cartes, ..., Round 5: 1 carte
  bool get isGameOver => players.any((p) => p.score <= 0);
  Player get currentPlayer => players[currentPlayerIndex];
  Player get winner => players.reduce((a, b) => a.score > b.score ? a : b);
}
