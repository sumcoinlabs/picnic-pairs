import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'rules/pair_rules.dart';

class PicnicProgress {
  PicnicProgress({
    required this.completed,
    required this.bestMoves,
    required this.themeOwned,
    required this.adsEnabled,
    required this.board,
  });

  final bool completed;
  final int? bestMoves;
  final bool themeOwned;
  final bool adsEnabled;
  final PairBoard? board;
}

class PicnicProgressStore {
  Future<PicnicProgress> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('picnic.board');
    PairBoard? board;
    if (raw != null) {
      board = PairBoard.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
    }
    return PicnicProgress(
      completed: prefs.getBool('picnic.completed') ?? false,
      bestMoves: prefs.getInt('picnic.bestMoves'),
      themeOwned: prefs.getBool('picnic.themeOwned') ?? false,
      adsEnabled: prefs.getBool('picnic.adsEnabled') ?? false,
      board: board,
    );
  }

  Future<void> saveBoard(PairBoard board) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('picnic.board', jsonEncode(board.toJson()));
  }

  Future<void> markCompleted(int moves) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('picnic.completed', true);
    final best = prefs.getInt('picnic.bestMoves');
    if (best == null || moves < best) {
      await prefs.setInt('picnic.bestMoves', moves);
    }
    await prefs.remove('picnic.board');
  }

  Future<void> clearBoard() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('picnic.board');
  }

  /// True once the player pressed Continue on the first-launch age gate.
  Future<bool> hasAnsweredAgeGate() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('picnic.ageGateAnswered') ?? false;
  }

  /// The recorded "I am 16 or older" answer, or null before the gate.
  Future<bool?> isSixteenOrOlder() async {
    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool('picnic.ageGateAnswered') ?? false)) return null;
    return prefs.getBool('picnic.age16OrOlder') ?? true;
  }

  /// Records the age-gate checkbox. Unchecked is stored as not 16 or older.
  Future<void> saveAgeAnswer({required bool sixteenOrOlder}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('picnic.age16OrOlder', sixteenOrOlder);
    await prefs.setBool('picnic.ageGateAnswered', true);
  }

  Future<void> setThemeOwned(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('picnic.themeOwned', value);
  }

  Future<void> setAdsEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('picnic.adsEnabled', value);
  }
}
