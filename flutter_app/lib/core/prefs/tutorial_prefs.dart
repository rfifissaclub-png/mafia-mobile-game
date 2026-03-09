import 'package:shared_preferences/shared_preferences.dart';

const String _keyGameTutorialDone = 'game_tutorial_done';

/// True si l'utilisateur a déjà vu / fermé le tutoriel de première partie.
Future<bool> isGameTutorialDone() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(_keyGameTutorialDone) ?? false;
}

Future<void> setGameTutorialDone(bool value) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_keyGameTutorialDone, value);
}
