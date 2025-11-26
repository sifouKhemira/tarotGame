import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/game_state.dart';
import '../bloc/game_bloc.dart';
import '../bloc/game_event.dart';

class BidControls extends StatelessWidget {
  final GameState gameState;

  const BidControls({Key? key, required this.gameState}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final maxBid = gameState.cardsPerRound;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Combien de plis pensez-vous remporter ?',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: List.generate(maxBid + 1, (index) {
              final isValid = _isValidBid(index);
              return ElevatedButton(
                onPressed: isValid
                    ? () {
                  context.read<GameBloc>().add(MakeBidEvent(index));
                }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isValid ? Colors.green : Colors.grey,
                  minimumSize: const Size(60, 60),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  '$index',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  bool _isValidBid(int bid) {
    int totalBids = bid;
    for (final b in gameState.bids) {
      totalBids += b as int;
    }
    final isLastPlayer = gameState.bids.length == gameState.players.length - 1;

    return !isLastPlayer || totalBids != gameState.cardsPerRound;
  }
}