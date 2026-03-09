import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'tutorial_prefs.dart';

/// Indique si le tutoriel de première partie a été vu / fermé.
final gameTutorialDoneProvider = FutureProvider<bool>((ref) => isGameTutorialDone());
