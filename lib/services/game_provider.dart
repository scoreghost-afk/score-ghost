import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/models.dart';

class GameProvider extends ChangeNotifier {
  List<Question> allQuestions = [];
  List<Tile> allTiles = [];

  int score = 0;
  final int targetScore = 300;
  List<Tile> playerRack = [];

  Question? currentQuestion;
  bool isLoading = true;
  String feedbackMessage = "";

  // Ghost Wall
  List<String> currentWallLocks = ['Nation', 'Player', 'Year'];
  bool isWallShattered = false;

  GameProvider() {
    loadLocalData();
  }

  Future<void> loadLocalData() async {
    final qData = await rootBundle.loadString('assets/data/questions.json');
    final tData = await rootBundle.loadString('assets/data/tiles.json');

    allQuestions = (json.decode(qData) as List).map((i) => Question.fromJson(i)).toList();
    allTiles = (json.decode(tData) as List).map((i) => Tile.fromJson(i)).toList();

    isLoading = false;
    notifyListeners();
  }

  void startTurn(String difficulty) {
    final availableQs = allQuestions.where((q) => q.difficulty == difficulty).toList();
    if (availableQs.isNotEmpty) {
      currentQuestion = availableQs[Random().nextInt(availableQs.length)];
    }
    feedbackMessage = "";
    notifyListeners();
  }

  void answerQuestion(String answer) {
    if (currentQuestion == null) return;

    if (answer == currentQuestion!.correctAnswer) {
      feedbackMessage = "Correct! You earned a tile.";
      rewardTile(currentQuestion!.difficulty);
    } else {
      feedbackMessage = "Wrong!";
      if (currentQuestion!.difficulty == 'Hard') {
        if (playerRack.isNotEmpty) playerRack.removeAt(Random().nextInt(playerRack.length));
      }
    }
    currentQuestion = null;
    notifyListeners();
  }

  void rewardTile(String difficulty) {
    playerRack.add(allTiles[Random().nextInt(allTiles.length)]);
  }

  // Ghost Wall – drag a tile onto a matching lock to smash it
  void smashLock(Tile droppedTile, String targetLockType) {
    if (droppedTile.type == targetLockType) {
      currentWallLocks.remove(targetLockType);
      playerRack.remove(droppedTile);
      feedbackMessage = "Lock smashed: $targetLockType!";

      if (currentWallLocks.isEmpty) {
        isWallShattered = true;
        feedbackMessage = "Wall Shattered! Take the shot!";
      }
    } else {
      feedbackMessage = "Wrong tile type! Need a $targetLockType tile.";
    }
    notifyListeners();
  }

  // Score and reset the wall for next level
  void takeTheShot() {
    score += 100;
    feedbackMessage = "GOAL! +100 pts";
    currentWallLocks = ['Nation', 'Player', 'Year'];
    isWallShattered = false;
    notifyListeners();
  }

  void resetGame() {
    score = 0;
    playerRack.clear();
    currentQuestion = null;
    feedbackMessage = "";
    currentWallLocks = ['Nation', 'Player', 'Year'];
    isWallShattered = false;
    notifyListeners();
  }
}
