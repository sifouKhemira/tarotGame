import 'dart:math';
import '../entities/card.dart';
import '../entities/game_state.dart';
import '../repositories/game_repository.dart';
import '../../presentation/bloc/game_bloc.dart';

class GetBotMove {
  final GameRepository repository;
  final Random _random = Random();

  GetBotMove(this.repository);

  Future call(GameState state, BotDifficulty difficulty) async {
    if (state.phase == GamePhase.bidding) {
      return await _calculateBotBid(state, difficulty);
    } else {
      return await _calculateBotCard(state, difficulty);
    }
  }

  // ========== GESTION DES PARIS ==========

  Future _calculateBotBid(GameState state, BotDifficulty difficulty) async {
    switch (difficulty) {
      case BotDifficulty.easy:
        return _randomBid(state);
      case BotDifficulty.medium:
        return _strategicBid(state);
      case BotDifficulty.hard:
        return _advancedBid(state);
    }
  }

  int _randomBid(GameState state) {
    final maxBid = state.cardsPerRound;
    int bid;

    do {
      bid = _random.nextInt(maxBid + 1);
    } while (!_isValidBid(state, bid));

    return bid;
  }

  int _strategicBid(GameState state) {
    // Compter les atouts forts
    final hand = state.currentPlayer.hand;
    int strongTrumps = hand.where((c) => c.isTrump && c.value > 15).length;

    // Estimation basique : 70% de chance de gagner avec un atout fort
    int estimatedTricks = (strongTrumps * 0.7).round();

    // Vérifier que le pari est valide
    if (!_isValidBid(state, estimatedTricks)) {
      // Essayer les paris voisins
      for (int i = 1; i <= state.cardsPerRound; i++) {
        if (_isValidBid(state, estimatedTricks + i)) {
          return estimatedTricks + i;
        }
        if (estimatedTricks - i >= 0 && _isValidBid(state, estimatedTricks - i)) {
          return estimatedTricks - i;
        }
      }
    }

    return estimatedTricks;
  }

  int _advancedBid(GameState state) {
    // TODO: Implémenter une stratégie avancée
    // Prendre en compte :
    // - Les cartes déjà jouées
    // - Les paris des autres joueurs
    // - La position (dernier à parier a un avantage)
    return _strategicBid(state);
  }

  bool _isValidBid(GameState state, int bid) {
    int totalBids = bid;
    for (final b in state.bids) {
      totalBids += b as int;
    }
    final isLastPlayer = state.bids.length == state.players.length - 1;

    return !isLastPlayer || totalBids != state.cardsPerRound;
  }

  // ========== GESTION DES CARTES À JOUER ==========

  Future _calculateBotCard(GameState state, BotDifficulty difficulty) async {
    switch (difficulty) {
      case BotDifficulty.easy:
        return _randomCard(state);
      case BotDifficulty.medium:
        return _strategicCard(state);
      case BotDifficulty.hard:
        return _advancedCard(state);
    }
  }

  Card _randomCard(GameState state) {
    final validCards = state.currentPlayer.hand
        .where((card) => repository.canPlayCard(state, card))
        .toList();

    if (validCards.isEmpty) {
      return state.currentPlayer.hand.first;
    }

    return validCards[_random.nextInt(validCards.length)];
  }

  Card _strategicCard(GameState state) {
    final validCards = state.currentPlayer.hand
        .where((card) => repository.canPlayCard(state, card))
        .toList();

    if (validCards.isEmpty) {
      return state.currentPlayer.hand.first;
    }

    final player = state.currentPlayer;
    final tricksNeeded = player.currentBid - player.tricksWon;
    final remainingRounds = state.cardsPerRound - state.currentTrick.length;

    if (tricksNeeded > 0) {
      // Besoin de gagner des plis : jouer la carte la plus forte
      validCards.sort((a, b) => b.value.compareTo(a.value));
      return validCards.first;
    } else if (tricksNeeded == 0 && remainingRounds > 0) {
      // Objectif atteint : jouer la carte la plus faible pour perdre
      validCards.sort((a, b) => a.value.compareTo(b.value));
      return validCards.first;
    } else {
      // Plus de plis à gagner : jouer moyen
      return validCards[validCards.length ~/ 2];
    }
  }

  Card _advancedCard(GameState state) {
    // TODO: Implémenter une stratégie avancée
    // Prendre en compte :
    // - Les cartes déjà jouées dans le pli actuel
    // - Qui peut encore gagner le pli
    // - Les atouts restants chez les adversaires
    // - La position dans l'ordre de jeu
    return _strategicCard(state);
  }
}