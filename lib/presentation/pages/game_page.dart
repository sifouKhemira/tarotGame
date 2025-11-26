import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/game_bloc.dart';
import '../../domain/entities/game_state.dart';
import '../bloc/game_event.dart';
import '../bloc/game_state_bloc.dart';
import '../widgets/bid_dialog.dart';
import '../widgets/card_widget.dart';
import '../widgets/game_board.dart';
import '../widgets/score_board_widget.dart';

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Tarot Africain')),
      // Ensure explicit types are here
      body: BlocBuilder<GameBloc, GameBlocState>(
        builder: (context, state) {
          // 1. Handle Initial (waiting for start) OR Loading
          if (state is GameInitial || state is GameLoading) {
            return Center(child: CircularProgressIndicator());
          }

          // 2. Handle Loaded (Game Active)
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
                      context.read<GameBloc>().add(PlayCardEvent(card));
                    },
                  ),
              ],
            );
          }

          // 3. Handle Error explicitly to see the message
          if (state is GameError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
                  SizedBox(height: 16),
                  Text(
                    'Erreur: ${state.message}',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text("Retour"),
                  )
                ],
              ),
            );
          }

          // Fallback for any unhandled state
          return Center(child: Text("État inconnu: $state"));
        },
      ),
    );
  }
}
