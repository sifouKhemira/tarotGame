import '../repositories/game_repository.dart';

class StartGame {
  final GameRepository repository;

  StartGame(this.repository);

  Future call(int numberOfPlayers) async {
    return await repository.initializeGame(numberOfPlayers);
  }
}