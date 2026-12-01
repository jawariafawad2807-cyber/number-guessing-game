
import 'dart:math';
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

  int secretNumber = Random().nextInt(100) + 1;
  int score = 0;
  String message = 'Enter a number between 1 and 100';
  bool gameWon = false;

  Future<void> checkGuess() async {
    final number = int.tryParse(controller.text.trim());

    if (number == null || number < 1 || number > 100) {
      setState(() {
        message = 'Please enter a number from 1 to 100!';
      });
      return;
    }

    if (gameWon) return;

    String result;

    if (number < secretNumber) {
      result = 'Too Low';
    } else if (number > secretNumber) {
      result = 'Too High';
    } else {
      result = 'Correct! You Won';
      gameWon = true;
    }

    score++;

    await DatabaseHelper.instance.insertGuess(
      Guess(
        number: number,
        result: result,
      ),
    );

    if (!mounted) return;

    setState(() {
      message = result;
      controller.clear();
    });
  }

  void newGame() {
    setState(() {
      secretNumber = Random().nextInt(100) + 1;
      score = 0;
      message = 'New game started! Guess again.';
      gameWon = false;
      controller.clear();
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F0FF),

      appBar: AppBar(
        title: const Text('Guess The Number'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(25),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.casino,
              size: 80,
              color: Colors.deepPurple,
            ),

            const SizedBox(height: 20),

            const Text(
              'Guess a number between 1 and 100',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 25),

            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              enabled: !gameWon,
              decoration: InputDecoration(
                hintText: 'Enter your guess',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: gameWon ? null : checkGuess,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Check Guess'),
              ),
            ),

            const SizedBox(height: 25),

            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),

            const SizedBox(height: 15),

            Text(
              'Your Score: $score',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            if (gameWon)
              ElevatedButton(
                onPressed: newGame,
                child: const Text('Play Again'),
              ),
          ],
        ),
      ),
    );
  }
}
