
import 'dart:math';
import 'dart:async';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/guess.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final TextEditingController controller = TextEditingController();

  Timer? guessTimer;

  int secretNumber = Random().nextInt(100) + 1;
  int score = 0;
  int attemptsLeft = 10;

  String message = 'Make your first guess!';
  bool gameWon = false;
  bool gameOver = false;

  Color messageColor = const Color(0xFF5B45D6);

  void scheduleGuess(String value) {
    guessTimer?.cancel();

    if (value.trim().isEmpty || gameOver) return;

    guessTimer = Timer(const Duration(milliseconds: 900), () {
      if (mounted && !gameOver) {
        checkGuess();
      }
    });
  }

  Future<void> checkGuess() async {
    if (gameOver) return;

    final number = int.tryParse(controller.text.trim());

    if (number == null || number < 1 || number > 100) {
      setState(() {
        message = 'Please enter a number from 1 to 100!';
        messageColor = Colors.red;
      });
      return;
    }

    String result;

    attemptsLeft--;
    score++;

    if (number < secretNumber) {
      result = 'Too Low! Try a Higher Number';
      messageColor = Colors.orange;
    } else if (number > secretNumber) {
      result = 'Too High! Try a Lower Number';
      messageColor = Colors.orange;
    } else {
      result = 'Correct! You Won!';
      gameWon = true;
      gameOver = true;
      messageColor = Colors.green;
    }

    if (attemptsLeft == 0 && !gameWon) {
      gameOver = true;
      result = 'Game Over! Number was $secretNumber';
      messageColor = Colors.red;
    }

    await DatabaseHelper.instance.insertGuess(
      Guess(number: number, result: result),
    );

    if (!mounted) return;

    setState(() {
      message = result;
      controller.clear();
    });
  }

  void newGame() {
    guessTimer?.cancel();

    setState(() {
      secretNumber = Random().nextInt(100) + 1;
      score = 0;
      attemptsLeft = 10;
      gameWon = false;
      gameOver = false;
      message = 'New game started! Good luck!';
      messageColor = const Color(0xFF5B45D6);
      controller.clear();
    });
  }

  @override
  void dispose() {
    guessTimer?.cancel();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F1FF),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 30,
                  horizontal: 20,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF6547E8),
                      Color(0xFF38218F),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.deepPurple.withOpacity(0.25),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.casino_rounded,
                      size: 65,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'NUMBER GUESSING',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Challenge Your Brain!',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.deepPurple.withOpacity(0.08),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      'Guess The Secret Number',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF30205F),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Choose a number between 1 and 100',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(height: 25),

                    Row(
                      children: [
                        Expanded(
                          child: _infoCard(
                            Icons.favorite_rounded,
                            '$attemptsLeft',
                            'Chances Left',
                            Colors.orange,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _infoCard(
                            Icons.emoji_events_rounded,
                            '$score',
                            'Attempts Used',
                            Colors.deepPurple,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Game Progress',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF30205F),
                          ),
                        ),
                        Text(
                          '${10 - attemptsLeft}/10',
                          style: const TextStyle(
                            color: Colors.deepPurple,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(
                        value: score / 10,
                        minHeight: 12,
                        backgroundColor: const Color(0xFFEAE6FA),
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(
                          Color(0xFF6547E8),
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    TextField(
                      controller: controller,
                      keyboardType: TextInputType.number,
                      enabled: !gameOver,
                      onChanged: scheduleGuess,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF38218F),
                      ),
                      decoration: InputDecoration(
                        hintText: 'Enter Your Number',
                        filled: true,
                        fillColor: const Color(0xFFF5F3FF),
                        prefixIcon: const Icon(
                          Icons.edit_rounded,
                          color: Colors.deepPurple,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: messageColor.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            gameWon
                                ? Icons.emoji_events_rounded
                                : gameOver
                                    ? Icons.sentiment_dissatisfied_rounded
                                    : Icons.lightbulb_rounded,
                            color: messageColor,
                            size: 35,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            message,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: messageColor,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton.icon(
                        onPressed: newGame,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text(
                          'NEW GAME',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF6547E8),
                          side: const BorderSide(
                            color: Color(0xFF6547E8),
                            width: 2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Good Luck! Have Fun!',
                style: TextStyle(
                  color: Color(0xFF6547E8),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoCard(
    IconData icon,
    String value,
    String label,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 17),
      decoration: BoxDecoration(
        color: color.withOpacity(0.09),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}
