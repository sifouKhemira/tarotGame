import 'package:flutter/material.dart';
import '../../domain/entities/card.dart' as game_card;

abstract class GameEvent {}

class StartGameEvent extends GameEvent {
  final int numberOfPlayers;
  StartGameEvent(this.numberOfPlayers);
}

class MakeBidEvent extends GameEvent {
  final int bid;
  MakeBidEvent(this.bid);
}

class PlayCardEvent extends GameEvent {
  final game_card.Card card;
  PlayCardEvent(this.card);
}
class NextRoundEvent extends GameEvent {
   NextRoundEvent();
}

class RestartGameEvent extends GameEvent {
   RestartGameEvent();
}
class BotTurnEvent extends GameEvent {}