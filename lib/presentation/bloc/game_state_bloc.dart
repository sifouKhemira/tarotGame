import 'package:equatable/equatable.dart';
import '../../domain/entities/game_state.dart';

abstract class GameBlocState extends Equatable {
  const GameBlocState();

  @override
  List get props => [];
}

class GameInitial extends GameBlocState {
  const GameInitial();
}

class GameLoading extends GameBlocState {
  const GameLoading();
}

class GameLoaded extends GameBlocState {
  final GameState gameState;

  const GameLoaded(this.gameState);

  @override
  List get props => [gameState];
}

class GameError extends GameBlocState {
  final String message;

  const GameError(this.message);

  @override
  List get props => [message];
}