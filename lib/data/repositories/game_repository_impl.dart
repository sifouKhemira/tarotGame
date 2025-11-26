import 'dart:math';
import '../../domain/entities/card.dart';
import '../../domain/entities/player.dart';
import '../../domain/entities/game_state.dart';
import '../../domain/repositories/game_repository.dart';
import '../datasources/game_local_datasource.dart';

class GameRepositoryImpl implements GameRepository {
  final GameLocalDataSource localDataSource;
  final Random _random = Random();

  GameRepositoryImpl(this.localDataSource);

  @override
  Future initializeGame(int numberOfPlayers) async {
    // Valider le nombre de joueurs
    if (numberOfPlayers < 3 || numberOfPlayers > 4) {
      throw ArgumentError('Le nombre de joueurs doit être 3 ou 4');
    }

    // Créer les joueurs
    final players = _createPlayers(numberOfPlayers);

    // Distribuer les paquets de cartes ordinaires face visible
    _distributeOrdinaryCards(players);

    // Créer l'état initial
    GameState state = GameState(
      players: players,
      dealerIndex: 0,
      currentPlayerIndex: 1, // Le joueur à gauche du donneur commence
      phase: GamePhase.bidding,
      currentRound: 1,
      bids: [],
      currentTrick: [],
      isLastCardBlind: false,
    );

    // Distribuer les cartes pour le premier tour (5 cartes)
    state = await dealCards(state);

    return state;
  }

  /// Crée la liste des joueurs
  List _createPlayers(int numberOfPlayers) {
    final players = [];

    // Joueur humain
    players.add(Player(
      id: 'player_0',
      name: 'Vous',
      type: PlayerType.human,
      score: 13, // On commence avec 13 points (roi)
    ));

    // Joueurs bots
    for (int i = 1; i < numberOfPlayers; i++) {
      players.add(Player(
        id: 'player_$i',
        name: 'Bot $i',
        type: PlayerType.bot,
        score: 13,
      ));
    }

    return players;
  }

  /// Distribue les paquets de cartes ordinaires à chaque joueur
  void _distributeOrdinaryCards(List players) {
    final suits = [CardSuit.clubs, CardSuit.spades, CardSuit.diamonds, CardSuit.hearts];

    for (int i = 0; i < players.length; i++) {
      final suit = suits[i];
      final ordinaryCards = [];

      // Créer le paquet trié par ordre décroissant (Roi, Dame, Cavalier, ..., 2, As)
      final ranks = [
        CardRank.king,    // 13
        CardRank.queen,   // 12
        CardRank.knight,  // 11
        CardRank.jack,    // 10
        CardRank.ten,     // 10
        CardRank.nine,    // 9
        CardRank.eight,   // 8
        CardRank.seven,   // 7
        CardRank.six,     // 6
        CardRank.five,    // 5
        CardRank.four,    // 4
        CardRank.three,   // 3
        CardRank.two,     // 2
        CardRank.ace,     // 1 (en dernier)
      ];

      int value = 13;
      for (final rank in ranks) {
        ordinaryCards.add(Card(
          suit: suit,
          rank: rank,
          value: value,
        ));
        value--;
        if (value == 10 && rank == CardRank.jack) value = 10; // Jack vaut 10
      }

      players[i] = players[i].copyWith(ordinaryCards: ordinaryCards);
    }
  }

  @override
  Future dealCards(GameState state) async {
    final cardsPerPlayer = state.cardsPerRound;
    final trumpDeck = _createTrumpDeck();

    // Mélanger le paquet d'atouts
    trumpDeck.shuffle(_random);

    // Distribuer les cartes à chaque joueur
    final updatedPlayers = [];
    int cardIndex = 0;

    for (final player in state.players) {
      final hand = trumpDeck.sublist(cardIndex, cardIndex + cardsPerPlayer);
      updatedPlayers.add(player.copyWith(
        hand: hand,
        tricksWon: 0,
        currentBid: 0,
      ));
      cardIndex += cardsPerPlayer;
    }

    return GameState(
      players: updatedPlayers,
      dealerIndex: state.dealerIndex,
      currentPlayerIndex: (state.dealerIndex + 1) % state.players.length,
      phase: GamePhase.bidding,
      currentRound: state.currentRound,
      bids: [],
      currentTrick: [],
      isLastCardBlind: state.currentRound == 5, // Dernier tour = carte sur le front
    );
  }

  /// Crée le paquet d'atouts (21 atouts + excuse)
  List _createTrumpDeck() {
    final deck = [];

    // Ajouter les 21 atouts
    for (int i = 1; i <= 21; i++) {
      deck.add(Card(
        suit: CardSuit.trump,
        rank: CardRank.values[CardRank.trump1.index + i - 1],
        value: i,
      ));
    }

    // Ajouter l'excuse (peut valoir 0 ou 22)
    deck.add(Card(
      suit: CardSuit.excuse,
      rank: CardRank.excuse,
      value: 0,
    ));

    return deck;
  }

  @override
  Future recordBid(GameState state, String playerId, int bid) async {
    final playerIndex = state.players.indexWhere((p) => p.id == playerId);
    if (playerIndex == -1) {
      throw ArgumentError('Joueur non trouvé');
    }

    // Valider le pari
    if (bid < 0 || bid > state.cardsPerRound) {
      throw ArgumentError('Pari invalide');
    }

    // Vérifier la règle de la somme
    final updatedBids = [...state.bids, bid];
    final totalBids = updatedBids.fold<int>(0, (sum, b) => sum + b as int);
    final isLastPlayer = updatedBids.length == state.players.length;

    if (isLastPlayer && totalBids == state.cardsPerRound) {
      throw ArgumentError('La somme des paris ne peut pas égaler ${state.cardsPerRound}');
    }

    // Enregistrer le pari
    final updatedPlayers = List.from(state.players);
    updatedPlayers[playerIndex] = updatedPlayers[playerIndex].copyWith(
      currentBid: bid,
    );

    // Passer au joueur suivant ou à la phase de jeu
    final nextPlayerIndex = (state.currentPlayerIndex + 1) % state.players.length;
    final allBidsIn = updatedBids.length == state.players.length;

    return GameState(
      players: updatedPlayers,
      dealerIndex: state.dealerIndex,
      currentPlayerIndex: allBidsIn ? (state.dealerIndex + 1) % state.players.length : nextPlayerIndex,
      phase: allBidsIn ? GamePhase.playing : GamePhase.bidding,
      currentRound: state.currentRound,
      bids: updatedBids,
      currentTrick: [],
      isLastCardBlind: state.isLastCardBlind,
    );
  }

  @override
  Future playCard(GameState state, Card card) async {
    // Vérifier que la carte peut être jouée
    if (!canPlayCard(state, card)) {
      throw ArgumentError('Cette carte ne peut pas être jouée');
    }

    // Retirer la carte de la main du joueur
    final currentPlayer = state.currentPlayer;
    final updatedHand = currentPlayer.hand.where((c) => c != card).toList();

    final updatedPlayers = List.from(state.players);
    updatedPlayers[state.currentPlayerIndex] = currentPlayer.copyWith(
      hand: updatedHand,
    );

    // Ajouter la carte au pli actuel
    final updatedTrick = [...state.currentTrick, card];

    // Si le pli est complet
    if (updatedTrick.length == state.players.length) {
      return _completeTrick(state, updatedTrick, updatedPlayers);
    }

    // Passer au joueur suivant
    return GameState(
      players: updatedPlayers,
      dealerIndex: state.dealerIndex,
      currentPlayerIndex: (state.currentPlayerIndex + 1) % state.players.length,
      phase: GamePhase.playing,
      currentRound: state.currentRound,
      bids: state.bids,
      currentTrick: updatedTrick,
      isLastCardBlind: state.isLastCardBlind,
    );
  }

  /// Termine un pli et détermine le gagnant
  Future _completeTrick(
      GameState state,
      List trick,
      List players,
      ) async {
    // Déterminer qui a commencé le pli
    final leadPlayerIndex = (state.currentPlayerIndex - trick.length + 1 + state.players.length) % state.players.length;

    // Trouver le gagnant du pli
    final winnerOffset = getTrickWinner(trick, leadPlayerIndex);
    final absoluteWinnerIndex = (leadPlayerIndex + winnerOffset) % players.length;

    // Incrémenter les plis gagnés
    players[absoluteWinnerIndex] = players[absoluteWinnerIndex].copyWith(
      tricksWon: players[absoluteWinnerIndex].tricksWon + 1,
    );

    // Si tous les plis sont joués, passer au calcul des scores
    if (players[0].hand.isEmpty) {
      return await calculateScores(GameState(
        players: players,
        dealerIndex: state.dealerIndex,
        currentPlayerIndex: absoluteWinnerIndex,
        phase: GamePhase.scoring,
        currentRound: state.currentRound,
        bids: state.bids,
        currentTrick: [],
        isLastCardBlind: state.isLastCardBlind,
      ));
    }

    // Continuer avec le gagnant qui commence le prochain pli
    return GameState(
      players: players,
      dealerIndex: state.dealerIndex,
      currentPlayerIndex: absoluteWinnerIndex,
      phase: GamePhase.playing,
      currentRound: state.currentRound,
      bids: state.bids,
      currentTrick: [],
      isLastCardBlind: state.isLastCardBlind,
    );
  }

  @override
  bool canPlayCard(GameState state, Card card) {
    // Si c'est la première carte du pli, toutes les cartes sont valides
    if (state.currentTrick.isEmpty) {
      return true;
    }

    final leadCard = state.currentTrick.first;
    final currentPlayer = state.currentPlayer;

    // L'excuse peut toujours être jouée
    if (card.isExcuse) {
      return true;
    }

    // Si l'atout est demandé
    if (leadCard.isTrump) {
      // On doit jouer un atout si on en a
      if (currentPlayer.hand.any((c) => c.isTrump && !c.isExcuse)) {
        return card.isTrump;
      }
      return true; // Sinon, n'importe quelle carte
    }

    // Si une couleur ordinaire est demandée
    // On doit suivre la couleur si possible
    if (currentPlayer.hand.any((c) => c.suit == leadCard.suit)) {
      return card.suit == leadCard.suit;
    }

    // Sinon, on peut jouer n'importe quoi
    return true;
  }

  @override
  int getTrickWinner(List trick, int leadPlayerIndex) {
    int winnerIndex = 0;
    Card winningCard = trick[0];

    for (int i = 1; i < trick.length; i++) {
      final currentCard = trick[i];

      // L'excuse perd toujours
      if (currentCard.isExcuse) continue;
      if (winningCard.isExcuse) {
        winningCard = currentCard;
        winnerIndex = i;
        continue;
      }

      // Comparer les cartes
      if (currentCard.isTrump && !winningCard.isTrump) {
        // L'atout bat une carte ordinaire
        winningCard = currentCard;
        winnerIndex = i;
      } else if (currentCard.isTrump && winningCard.isTrump) {
        // Le plus fort atout gagne
        if (currentCard.value > winningCard.value) {
          winningCard = currentCard;
          winnerIndex = i;
        }
      } else if (!currentCard.isTrump && !winningCard.isTrump) {
        // Entre cartes ordinaires, même couleur gagne
        if (currentCard.suit == trick[0].suit && winningCard.suit == trick[0].suit) {
          // Les deux suivent, comparer les valeurs
          if (currentCard.value > winningCard.value) {
            winningCard = currentCard;
            winnerIndex = i;
          }
        } else if (currentCard.suit == trick[0].suit) {
          // Celle qui suit gagne
          winningCard = currentCard;
          winnerIndex = i;
        }
      }
    }

    return winnerIndex;
  }

  @override
  Future calculateScores(GameState state) async {
    final updatedPlayers = [];

    for (int i = 0; i < state.players.length; i++) {
      final player = state.players[i];
      final bid = state.bids[i];
      final tricksWon = player.tricksWon;

      int newScore = player.score;

      if (tricksWon == bid) {
        // Contrat réussi : pas de pénalité
        // (certaines variantes donnent des points bonus, à vous de choisir)
      } else {
        // Contrat raté : pénalité = différence
        final penalty = (tricksWon - bid).abs() as int;
        newScore -= penalty;
      }

      updatedPlayers.add(player.copyWith(score: newScore));
    }

    // Vérifier si quelqu'un est à 0 ou moins
    final gameOver = updatedPlayers.any((p) => p.score <= 0);

    if (gameOver) {
      return GameState(
        players: updatedPlayers,
        dealerIndex: state.dealerIndex,
        currentPlayerIndex: state.currentPlayerIndex,
        phase: GamePhase.gameOver,
        currentRound: state.currentRound,
        bids: state.bids,
        currentTrick: [],
        isLastCardBlind: false,
      );
    }

    // Passer au tour suivant ou à la manche suivante
    if (state.currentRound < 5) {
      return await nextRound(GameState(
        players: updatedPlayers,
        dealerIndex: state.dealerIndex,
        currentPlayerIndex: state.currentPlayerIndex,
        phase: GamePhase.bidding,
        currentRound: state.currentRound,
        bids: state.bids,
        currentTrick: [],
        isLastCardBlind: false,
      ));
    } else {
      return await nextHand(GameState(
        players: updatedPlayers,
        dealerIndex: state.dealerIndex,
        currentPlayerIndex: state.currentPlayerIndex,
        phase: GamePhase.bidding,
        currentRound: state.currentRound,
        bids: state.bids,
        currentTrick: [],
        isLastCardBlind: false,
      ));
    }
  }

  @override
  Future nextRound(GameState state) async {
    final newState = GameState(
      players: state.players,
      dealerIndex: state.dealerIndex,
      currentPlayerIndex: (state.dealerIndex + 1) % state.players.length,
      phase: GamePhase.bidding,
      currentRound: state.currentRound + 1,
      bids: [],
      currentTrick: [],
      isLastCardBlind: state.currentRound + 1 == 5,
    );

    return await dealCards(newState);
  }

  @override
  Future nextHand(GameState state) async {
    final newDealerIndex = (state.dealerIndex + 1) % state.players.length;

    final newState = GameState(
      players: state.players,
      dealerIndex: newDealerIndex,
      currentPlayerIndex: (newDealerIndex + 1) % state.players.length,
      phase: GamePhase.bidding,
      currentRound: 1,
      bids: [],
      currentTrick: [],
      isLastCardBlind: false,
    );

    return await dealCards(newState);
  }
}