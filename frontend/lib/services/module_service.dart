import 'api_client.dart';

class ApiModule {
  const ApiModule({
    required this.id,
    required this.name,
    this.summary,
    required this.lectureCount,
  });

  final String id;
  final String name;
  final String? summary;
  final int lectureCount;

  factory ApiModule.fromJson(Map<String, dynamic> j) => ApiModule(
        id: j['id'] as String,
        name: j['name'] as String,
        summary: j['summary'] as String?,
        lectureCount: (j['_count'] as Map<String, dynamic>?)?['lectures'] as int? ?? 0,
      );
}

class ApiLecture {
  const ApiLecture({
    required this.id,
    required this.name,
    required this.topics,
  });

  final String id;
  final String name;
  final List<ApiTopic> topics;

  factory ApiLecture.fromJson(Map<String, dynamic> j) => ApiLecture(
        id: j['id'] as String,
        name: j['name'] as String,
        topics: (j['topics'] as List<dynamic>? ?? [])
            .map((t) => ApiTopic.fromJson(t as Map<String, dynamic>))
            .toList(),
      );
}

class ApiTopic {
  const ApiTopic({required this.id, required this.name});
  final String id;
  final String name;

  factory ApiTopic.fromJson(Map<String, dynamic> j) =>
      ApiTopic(id: j['id'] as String, name: j['name'] as String);
}

class ModuleService {
  static Future<List<ApiModule>> getByUser(String userId) async {
    final data = await ApiClient.get('/modules/user/$userId');
    return (data as List<dynamic>)
        .map((m) => ApiModule.fromJson(m as Map<String, dynamic>))
        .toList();
  }

  static Future<ApiModule> getOne(String moduleId) async {
    final data = await ApiClient.get('/modules/$moduleId');
    return ApiModule.fromJson(data as Map<String, dynamic>);
  }

  static Future<List<ApiLecture>> getLectures(String moduleId) async {
    final data = await ApiClient.get('/lectures/$moduleId');
    return (data as List<dynamic>)
        .map((l) => ApiLecture.fromJson(l as Map<String, dynamic>))
        .toList();
  }

  static Future<ApiModule> create(String userId, String name) async {
    final data = await ApiClient.post('/modules', {'userId': userId, 'name': name});
    return ApiModule.fromJson(data as Map<String, dynamic>);
  }
}
