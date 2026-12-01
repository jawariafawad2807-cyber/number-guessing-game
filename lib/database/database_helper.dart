
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/guess.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  DatabaseHelper._init();

  Future<void> insertGuess(Guess guess) async {
    final prefs = await SharedPreferences.getInstance();

    List<String> savedGuesses =
        prefs.getStringList('guesses') ?? [];

    final newGuess = Guess(
      id: savedGuesses.length + 1,
      number: guess.number,
      result: guess.result,
    );

    savedGuesses.add(jsonEncode(newGuess.toMap()));

    await prefs.setStringList('guesses', savedGuesses);
  }

  Future<List<Guess>> getGuesses() async {
    final prefs = await SharedPreferences.getInstance();

    List<String> savedGuesses =
        prefs.getStringList('guesses') ?? [];

    return savedGuesses.map((item) {
      final map = jsonDecode(item);

      return Guess(
        id: map['id'] as int,
        number: map['number'] as int,
        result: map['result'] as String,
      );
    }).toList();
  }
}
