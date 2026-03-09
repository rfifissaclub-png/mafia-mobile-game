import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

/// Client REST pour leaderboard, match history, profile, auth verify, voice token.
class ApiClient {
  ApiClient({this.baseUrl = ApiConfig.baseUrl, this.getAuthToken});

  final String baseUrl;
  /// Si fourni, le token est ajouté à chaque requête (Authorization: Bearer).
  final Future<String?> Function()? getAuthToken;

  Future<Map<String, dynamic>> _get(String path, {Map<String, String>? headers}) async {
    final h = <String, String>{'Content-Type': 'application/json', ...?headers};
    if (getAuthToken != null) {
      final token = await getAuthToken!();
      if (token != null && token.isNotEmpty) h['Authorization'] = 'Bearer $token';
    }
    final uri = Uri.parse('$baseUrl$path');
    final response = await http.get(uri, headers: h);
    if (response.statusCode >= 400) {
      throw ApiException(response.statusCode, response.body);
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<List<LeaderboardEntry>> getLeaderboard({int limit = 100, String? mode}) async {
    var path = '/leaderboard?limit=$limit';
    if (mode != null && mode.isNotEmpty) path += '&mode=$mode';
    final data = await _get(path);
    final list = data['leaderboard'] as List<dynamic>? ?? [];
    return list.map((e) => LeaderboardEntry.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<MatchHistoryEntry>> getMatchHistory(String userId, {int limit = 20}) async {
    final data = await _get('/leaderboard/history/$userId?limit=$limit');
    final list = data['history'] as List<dynamic>? ?? [];
    return list.map((e) => MatchHistoryEntry.fromJson(e as Map<String, dynamic>, userId: userId)).toList();
  }

  Future<Map<String, dynamic>> getProfile(String userId) async {
    return _get('/profile?userId=$userId');
  }

  /// Token pour rejoindre le canal vocal (Agora). Nécessite auth.
  Future<VoiceTokenResponse> getVoiceToken(String roomId) async {
    final data = await _post('/voice/token', {'roomId': roomId});
    return VoiceTokenResponse(
      token: data['token'] as String? ?? '',
      channel: data['channel'] as String? ?? roomId,
      uid: (data['uid'] as num?)?.toInt(),
    );
  }

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) async {
    final h = <String, String>{'Content-Type': 'application/json'};
    if (getAuthToken != null) {
      final token = await getAuthToken!();
      if (token != null && token.isNotEmpty) h['Authorization'] = 'Bearer $token';
    }
    final uri = Uri.parse('$baseUrl$path');
    final response = await http.post(uri, headers: h, body: jsonEncode(body));
    if (response.statusCode >= 400) throw ApiException(response.statusCode, response.body);
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}

class VoiceTokenResponse {
  VoiceTokenResponse({required this.token, required this.channel, this.uid});
  final String token;
  final String channel;
  final int? uid;
}

class ApiException implements Exception {
  ApiException(this.statusCode, this.body);
  final int statusCode;
  final String body;
}

class LeaderboardEntry {
  LeaderboardEntry({
    required this.rank,
    required this.userId,
    required this.rating,
    required this.gamesPlayed,
    this.displayName,
    this.wins,
  });

  final int rank;
  final String userId;
  final int rating;
  final int gamesPlayed;
  final String? displayName;
  final int? wins;

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      rank: (json['rank'] as num?)?.toInt() ?? 0,
      userId: json['userId'] as String? ?? '',
      rating: (json['rating'] as num?)?.toInt() ?? 1000,
      gamesPlayed: (json['gamesPlayed'] as num?)?.toInt() ?? 0,
      displayName: json['displayName'] as String?,
      wins: (json['wins'] as num?)?.toInt(),
    );
  }
}

class MatchHistoryEntry {
  MatchHistoryEntry({
    required this.id,
    required this.winnerCamp,
    required this.durationSeconds,
    this.roleId,
    this.isWinner,
  });

  final String id;
  final String winnerCamp;
  final int durationSeconds;
  final String? roleId;
  final bool? isWinner;

  factory MatchHistoryEntry.fromJson(Map<String, dynamic> json, {String? userId}) {
    Map<String, dynamic>? me;
    final participants = json['participants'] as List<dynamic>?;
    if (userId != null && participants != null) {
      for (final p in participants) {
        final m = p as Map<String, dynamic>;
        if (m['userId'] == userId) {
          me = m;
          break;
        }
      }
    }
    return MatchHistoryEntry(
      id: json['id'] as String? ?? '',
      winnerCamp: json['winnerCamp'] as String? ?? '',
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
      roleId: me?['roleId'] as String?,
      isWinner: me?['isWinner'] as bool?,
    );
  }
}
