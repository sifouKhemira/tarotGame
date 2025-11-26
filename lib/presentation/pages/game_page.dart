import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/game_state.dart';
import '../bloc/game_event.dart';
import '../bloc/game_state_bloc.dart';
import '../widgets/bid_dialog.dart';
import '../widgets/card_widget.dart';
import '../widgets/game_board.dart';
import '../widgets/score_board_widget.dart';

class GamePage extends StatefulWidget {
  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Tarot Africain')),
      body: BlocBuilder(
        builder: (context, state) {
          if (state is GameLoading) {
            return Center(child: CircularProgressIndicator());
          }
          if (state is GameLoaded) {
            return Column(
              children: [
                ScoreBoard(gameState: state.gameState),
                Expanded(
                  child: GameBoard(gameState: state.gameState),
                ),
                if (state.gameState.phase == GamePhase.bidding)
                  BidControls(gameState: state.gameState),
                if (state.gameState.phase == GamePhase.playing)
                  PlayerHand(
                    cards: state.gameState.currentPlayer.hand,
                    onCardTap: (card) {
                      context.read().add(PlayCardEvent(card));
                    },
                  ),
              ],
            );
          }

          return Center(child: Text('Erreur'));
        },
      ),
    );
  }
}
