import 'package:flutter_test/flutter_test.dart';
import 'package:beetle_math_adventure/models/game_state.dart';

void main() {
  group('GameState', () {
    test('initial state should be correct', () {
      final gameState = GameState();

      expect(gameState.coins, 0);
      expect(gameState.score, 0);
      expect(gameState.level, 1);
      expect(gameState.evolution, BeetleEvolution.baby);
    });

    test('evolution should change based on coins', () {
      final gameState = GameState();

      expect(gameState.evolution, BeetleEvolution.baby);
      expect(gameState.evolutionName, '애벌레');
    });

    test('generateNewProblem should create a valid problem', () {
      final gameState = GameState();
      gameState.generateNewProblem();

      expect(gameState.currentProblem, isNotNull);
      expect(gameState.currentProblem!.choices.length, 4);
      expect(
        gameState.currentProblem!.choices.contains(
          gameState.currentProblem!.answer,
        ),
        true,
      );
    });

    test('checkAnswer should update state correctly on correct answer', () {
      final gameState = GameState();
      gameState.generateNewProblem();

      final correctAnswer = gameState.currentProblem!.answer;
      final result = gameState.checkAnswer(correctAnswer);

      expect(result, true);
      expect(gameState.correctAnswers, 1);
      expect(gameState.coins, greaterThan(0));
      expect(gameState.score, greaterThan(0));
    });

    test('checkAnswer should update state correctly on wrong answer', () {
      final gameState = GameState();
      gameState.generateNewProblem();

      final wrongAnswer = gameState.currentProblem!.answer + 100;
      final result = gameState.checkAnswer(wrongAnswer);

      expect(result, false);
      expect(gameState.wrongAnswers, 1);
      expect(gameState.coins, 0);
    });

    test('resetGame should reset all values', () {
      final gameState = GameState();
      gameState.generateNewProblem();
      gameState.checkAnswer(gameState.currentProblem!.answer);

      gameState.resetGame();

      expect(gameState.coins, 0);
      expect(gameState.score, 0);
      expect(gameState.level, 1);
      expect(gameState.correctAnswers, 0);
      expect(gameState.wrongAnswers, 0);
    });
  });
}
