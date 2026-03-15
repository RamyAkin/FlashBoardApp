import 'api_client.dart';

class ChatService {
  static Future<String> send(String moduleId, String message) async {
    final data = await ApiClient.post('/chat', {
      'moduleId': moduleId,
      'message': message,
    });
    return (data as Map<String, dynamic>)['reply'] as String;
  }
}
