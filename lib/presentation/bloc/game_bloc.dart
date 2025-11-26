import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/card.dart' as game_card;
import '../../domain/entities/player.dart';
import '../../domain/entities/game_state.dart';
import '../../domain/usecases/start_game.dart';
import '../../domain/usecases/make_bid.dart';
import '../../domain/usecases/play_card.dart';
import '../../domain/usecases/get_bot_move.dart';
import 'game_event.dart';
import 'game_state_bloc.dart';

enum BotDifficulty { easy, medium, hard }

class GameBloc extends Bloc<GameEvent, GameBlocState> {
  final StartGame startGame;
  final MakeBid makeBid;
  final PlayCard playCard;
  final GetBotMove getBotMove;

  GameBloc({
    required this.startGame,
    required this.makeBid,
    required this.playCard,
    required this.getBotMove,
  }) : super(const GameInitial()) {
    on(_onStartGame);
    on(_onMakeBid);
    on(_onPlayCard);
    on(_onBotTurn);
    on(_onNextRound);
    on(_onRestartGame);
  }

  Future _onStartGame(
      StartGameEvent event,
      Emitter emit,
      ) async {
    emit(const GameLoading());
    try {
      final gameState = await startGame(event.numberOfPlayers);
      emit(GameLoaded(gameState));

      // Si le premier joueur est un bot
      if (gameState.currentPlayer.type == PlayerType.bot) {
        add(BotTurnEvent());
      }
    } catch (e) {
      emit(GameError(e.toString()));
    }
  }

  Future _onMakeBid(
      MakeBidEvent event,
      Emitter emit,
      ) async {
    if (state is! GameLoaded) return;

    final currentState = (state as GameLoaded).gameState;

    try {
      final newState = await makeBid(
        currentState,
        currentState.currentPlayer.id,
        event.bid,
      );
      emit(GameLoaded(newState));

      // Si le prochain joueur est un bot et qu'on est encore en phase de paris
      if (newState.phase == GamePhase.bidding &&
          newState.currentPlayer.type == PlayerType.bot) {
        add( BotTurnEvent());
      } else if (newState.phase == GamePhase.playing &&
          newState.currentPlayer.type == PlayerType.bot) {
        // Si on passe en phase de jeu et c'est un bot
        add(BotTurnEvent());
      }
    } catch (e) {
      emit(GameError(e.toString()));
      // Retourner à l'état précédent après une courte pause
      await Future.delayed(const Duration(seconds: 2));
      emit(GameLoaded(currentState));
    }
  }

  Future _onPlayCard(
      PlayCardEvent event,
      Emitter emit,
      ) async {
    if (state is! GameLoaded) return;

    final currentState = (state as GameLoaded).gameState;

    try {
      final newState = await playCard(currentState, event.card);
      emit(GameLoaded(newState));

      // Si le prochain joueur est un bot
      if (newState.phase == GamePhase.playing &&
          newState.currentPlayer.type == PlayerType.bot) {
        add(BotTurnEvent());
      } else if (newState.phase == GamePhase.scoring) {
        // Attendre un peu avant de passer au tour suivant
        await Future.delayed(const Duration(seconds: 2));
        add( NextRoundEvent());
      }
    } catch (e) {
      emit(GameError(e.toString()));
      await Future.delayed(const Duration(seconds: 2));
      emit(GameLoaded(currentState));
    }
  }

  Future _onBotTurn(
      BotTurnEvent event,
      Emitter emit,
      ) async {
    if (state is! GameLoaded) return;

    final currentState = (state as GameLoaded).gameState;

    // Délai pour simuler la réflexion du bot
    await Future.delayed(const Duration(milliseconds: 800));

    try {
      final botMove = await getBotMove(currentState, BotDifficulty.easy);

      if (currentState.phase == GamePhase.bidding) {
        add(MakeBidEvent(botMove as int));
      } else if (currentState.phase == GamePhase.playing) {
        add(PlayCardEvent(botMove as game_card.Card));  // ← utilise l'alias
      }
    } catch (e) {
      emit(GameError('Erreur du bot: ${e.toString()}'));
      await Future.delayed(const Duration(seconds: 2));
      emit(GameLoaded(currentState));
    }
  }

  Future _onNextRound(
      NextRoundEvent event,
      Emitter emit,
      ) async {
    if (state is! GameLoaded) return;

    final currentState = (state as GameLoaded).gameState;
    emit(GameLoaded(currentState));

    // Si le premier joueur du nouveau tour est un bot
    if (currentState.currentPlayer.type == PlayerType.bot) {
      add(BotTurnEvent());
    }
  }

  Future _onRestartGame(
      RestartGameEvent event,
      Emitter emit,
      ) async {
    emit(const GameInitial());
  }
}