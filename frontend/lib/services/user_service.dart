import 'api_client.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.examDate,
    required this.dailyCardLimit,
  });

  final String id;
  final String name;
  final String email;
  final String? examDate;
  final int dailyCardLimit;

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
    id: j['id'] as String,
    name: j['name'] as String,
    email: j['email'] as String,
    examDate: j['examDate'] as String?,
    dailyCardLimit: j['dailyCardLimit'] as int? ?? 20,
  );
}

class UserService {
  // Everyone shares the demo account so all users see the seeded data.
  static const _demoEmail = 'demo@flashboard.ai';

  static Future<AppUser> upsert(String name) async {
    final data = await ApiClient.post('/users', {
      'name': name,
      'email': _demoEmail,
    });
    return AppUser.fromJson(data as Map<String, dynamic>);
  }

  static Future<AppUser> findByEmail(String email) async {
    final data = await ApiClient.get('/users/email/$email');
    return AppUser.fromJson(data as Map<String, dynamic>);
  }

  static Future<AppUser> findById(String id) async {
    final data = await ApiClient.get('/users/$id');
    return AppUser.fromJson(data as Map<String, dynamic>);
  }

  static Future<AppUser> update(
    String id, {
    String? examDate,
    int? dailyCardLimit,
    bool? leaderboardOpt,
  }) async {
    final body = <String, dynamic>{};
    if (examDate != null) body['examDate'] = examDate;
    if (dailyCardLimit != null) body['dailyCardLimit'] = dailyCardLimit;
    if (leaderboardOpt != null) body['leaderboardOpt'] = leaderboardOpt;
    final data = await ApiClient.patch('/users/$id', body);
    return AppUser.fromJson(data as Map<String, dynamic>);
  }
}
