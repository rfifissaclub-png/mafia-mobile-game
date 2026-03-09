import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'nearby_config.dart';

const String _key = 'nearby_config';

final nearbyConfigProvider = StateNotifierProvider<NearbyConfigNotifier, NearbyConfig>((ref) {
  return NearbyConfigNotifier();
});

class NearbyConfigNotifier extends StateNotifier<NearbyConfig> {
  NearbyConfigNotifier() : super(const NearbyConfig()) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        state = NearbyConfig.fromJson(
          jsonDecode(raw) as Map<String, dynamic>?,
        );
      } catch (_) {}
    }
  }

  Future<void> save(NearbyConfig config) async {
    state = config;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(config.toJson()));
  }
}
