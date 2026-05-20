import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/game_provider.dart';

// ---------------------------------------------------------------------------
// FlipTriviaCard – 3D card-flip widget
// ---------------------------------------------------------------------------
class FlipTriviaCard extends StatefulWidget {
  final Question question;
  final void Function(String answer) onAnswer;

  const FlipTriviaCard({
    super.key,
    required this.question,
    required this.onAnswer,
  });

  @override
  State<FlipTriviaCard> createState() => _FlipTriviaCardState();
}

class _FlipTriviaCardState extends State<FlipTriviaCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;
  bool _showFront = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animation = Tween<double>(begin: 0, end: pi).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _animation.addListener(() {
      final isNowFront = _animation.value < pi / 2;
      if (isNowFront != _showFront) {
        setState(() => _showFront = isNowFront);
      }
    });
  }

  @override
  void didUpdateWidget(covariant FlipTriviaCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.question.id != widget.question.id) {
      _controller.reset();
      _showFront = true;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _flip() {
    if (_controller.isAnimating) return;
    if (_showFront) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final angle = _animation.value;
        final displayAngle = _showFront ? angle : angle - pi;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(displayAngle),
          child: _showFront ? _buildFront() : _buildBack(),
        );
      },
    );
  }

  Widget _buildFront() {
    return GestureDetector(
      onTap: _flip,
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Difficulty: ${widget.question.difficulty}",
                  style: const TextStyle(color: Colors.grey, fontSize: 14)),
              const SizedBox(height: 20),
              Text(widget.question.text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 30),
              const Text("Tap to Reveal Answers",
                  style: TextStyle(color: Colors.greenAccent, fontSize: 16, fontStyle: FontStyle.italic)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBack() {
    return GestureDetector(
      onTap: _flip,
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.question.text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18, color: Colors.white70)),
              const SizedBox(height: 20),
              ...widget.question.options.map((option) => Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () => widget.onAnswer(option),
                  child: Text(option, style: const TextStyle(fontSize: 16)),
                ),
              )),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// GlowingShieldLock – a single glowing lock on the Ghost Wall
// ---------------------------------------------------------------------------
class GlowingShieldLock extends StatelessWidget {
  final String lockType;
  final void Function(Tile tile) onSmash;

  const GlowingShieldLock({
    super.key,
    required this.lockType,
    required this.onSmash,
  });

  IconData _iconForType(String type) {
    switch (type) {
      case 'Nation':
        return Icons.flag;
      case 'Player':
        return Icons.person;
      case 'Year':
        return Icons.calendar_today;
      default:
        return Icons.lock;
    }
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'Nation':
        return Colors.blueAccent;
      case 'Player':
        return Colors.purpleAccent;
      case 'Year':
        return Colors.orangeAccent;
      default:
        return Colors.redAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _colorForType(lockType);

    return DragTarget<Tile>(
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.isNotEmpty;
        final glowColor = isHovering ? Colors.greenAccent : color;
        final glowSpread = isHovering ? 12.0 : 6.0;
        final glowBlur = isHovering ? 20.0 : 12.0;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 8),
          width: 90,
          height: 110,
          decoration: BoxDecoration(
            color: Colors.grey[900],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: glowColor, width: isHovering ? 3 : 2),
            boxShadow: [
              BoxShadow(
                color: glowColor.withValues(alpha: 0.6),
                spreadRadius: glowSpread,
                blurRadius: glowBlur,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.shield, size: 32, color: glowColor),
              const SizedBox(height: 6),
              Icon(_iconForType(lockType), size: 20, color: Colors.white70),
              const SizedBox(height: 4),
              Text(lockType,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: glowColor)),
            ],
          ),
        );
      },
      onAcceptWithDetails: (details) => onSmash(details.data),
    );
  }
}

// ---------------------------------------------------------------------------
// TakeTheShotButton – pulsing green button after wall shatter
// ---------------------------------------------------------------------------
class TakeTheShotButton extends StatefulWidget {
  final VoidCallback onPressed;
  const TakeTheShotButton({super.key, required this.onPressed});

  @override
  State<TakeTheShotButton> createState() => _TakeTheShotButtonState();
}

class _TakeTheShotButtonState extends State<TakeTheShotButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
      lowerBound: 0.8,
      upperBound: 1.0,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulse.value,
          child: Container(
            width: double.infinity,
            height: 120,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [Color(0xFF00E676), Color(0xFF00C853)],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.greenAccent.withValues(alpha: 0.6),
                  spreadRadius: 8,
                  blurRadius: 24,
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: widget.onPressed,
                child: const Center(
                  child: Text(
                    "⚽  TAKE THE SHOT",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// GameScreen
// ---------------------------------------------------------------------------
class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = Provider.of<GameProvider>(context);

    if (game.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (game.score >= game.targetScore) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("YOU WIN!",
                  style: TextStyle(fontSize: 50, color: Colors.greenAccent)),
              Text("Final Score: ${game.score}"),
              ElevatedButton(
                onPressed: () {
                  game.resetGame();
                  Navigator.pop(context);
                },
                child: const Text("Play Again"),
              )
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("Score: ${game.score} / ${game.targetScore}"),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // ── Trivia phase ──
            if (game.currentQuestion != null)
              Expanded(
                child: FlipTriviaCard(
                  key: ValueKey(game.currentQuestion!.id),
                  question: game.currentQuestion!,
                  onAnswer: (answer) => game.answerQuestion(answer),
                ),
              )
            else
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(game.feedbackMessage,
                        style: const TextStyle(fontSize: 18, color: Colors.amber)),
                    const SizedBox(height: 20),
                    const Text("Select Difficulty for Next Question:"),
                    Wrap(
                      spacing: 10,
                      children: ['Easy', 'Medium', 'Hard']
                          .map((diff) => ActionChip(
                                label: Text(diff),
                                onPressed: () => game.startTurn(diff),
                              ))
                          .toList(),
                    )
                  ],
                ),
              ),

            const Divider(height: 32, thickness: 2),

            // ── Ghost Wall ──
            if (game.isWallShattered)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: TakeTheShotButton(onPressed: () => game.takeTheShot()),
              )
            else ...[
              const Text("👻 Ghost Wall",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              SizedBox(
                height: 110,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: game.currentWallLocks
                      .map((lock) => GlowingShieldLock(
                            lockType: lock,
                            onSmash: (tile) => game.smashLock(tile, lock),
                          ))
                      .toList(),
                ),
              ),
            ],

            const SizedBox(height: 16),

            // ── Tile Rack ──
            const Text("Your Tile Rack",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            SizedBox(
              height: 100,
              child: game.playerRack.isEmpty
                  ? const Center(
                      child: Text("Answer questions to earn tiles",
                          style: TextStyle(color: Colors.white38)))
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: game.playerRack.length,
                      itemBuilder: (context, index) {
                        final tile = game.playerRack[index];
                        return Draggable<Tile>(
                          data: tile,
                          feedback: Material(
                            color: Colors.transparent,
                            child: Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: Colors.greenAccent.withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.greenAccent.withValues(alpha: 0.5),
                                    blurRadius: 12,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(tile.type,
                                      style: const TextStyle(
                                          fontSize: 10, color: Colors.black54)),
                                  Text(tile.name,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black)),
                                ],
                              ),
                            ),
                          ),
                          childWhenDragging: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: 80,
                            decoration: BoxDecoration(
                              color: Colors.grey[900],
                              border: Border.all(color: Colors.grey[700]!, width: 2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: 80,
                            decoration: BoxDecoration(
                              color: Colors.grey[800],
                              border: Border.all(color: Colors.grey, width: 2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(tile.type,
                                    style: const TextStyle(
                                        fontSize: 10, color: Colors.white54)),
                                Text(tile.name,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
