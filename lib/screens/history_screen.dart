
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/guess.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Guess> guesses = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future<void> loadHistory() async {
    final data = await DatabaseHelper.instance.getGuesses();

    if (!mounted) return;

    setState(() {
      guesses = data.reversed.toList();
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F0FF),

      appBar: AppBar(
        title: const Text('Guess History'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : guesses.isEmpty
              ? const Center(
                  child: Text(
                    'No Guess History Yet!',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: guesses.length,
                  itemBuilder: (context, index) {
                    final guess = guesses[index];

                    final isCorrect =
                        guess.result.toLowerCase().contains('correct');

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),

                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isCorrect
                              ? Colors.green
                              : Colors.deepPurple,
                          child: Text(
                            '${guess.number}',
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                          ),
                        ),

                        title: Text(
                          'Guess: ${guess.number}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        subtitle: Text(guess.result),

                        trailing: Icon(
                          isCorrect
                              ? Icons.check_circle
                              : Icons.history,
                          color: isCorrect
                              ? Colors.green
                              : Colors.deepPurple,
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
