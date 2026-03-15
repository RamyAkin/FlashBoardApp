import 'api_client.dart';

class ApiCard {
  const ApiCard({
    required this.id,
    required this.front,
    required this.back,
    required this.state,
    this.lectureId,
    this.topicId,
    this.nextReview,
  });

  final String id;
  final String front;
  final String back;
  final String state; // NEW | LEARNING | REVIEW | LAPSED
  final String? lectureId;
  final String? topicId;
  final String? nextReview;

  factory ApiCard.fromJson(Map<String, dynamic> j) => ApiCard(
        id: j['id'] as String,
        front: j['front'] as String,
        back: j['back'] as String,
        state: j['state'] as String? ?? 'NEW',
        lectureId: j['lectureId'] as String?,
        topicId: j['topicId'] as String?,
        nextReview: j['nextReview'] as String?,
      );
}

/// Rating values matching backend: 1=Again, 2=Hard, 3=Good, 4=Easy
enum ReviewRating { again(1), hard(2), good(3), easy(4);
  const ReviewRating(this.value);
  final int value;
}

class CardService {
  static Future<List<ApiCard>> getByModule(String moduleId) async {
    final data = await ApiClient.get('/cards/module/$moduleId');
    return (data as List<dynamic>)
        .map((c) => ApiCard.fromJson(c as Map<String, dynamic>))
        .toList();
  }

  static Future<List<ApiCard>> getReviewQueue(String userId, {String? moduleId}) async {
    final path = moduleId != null
        ? '/review-queue/$userId/module/$moduleId'
        : '/review-queue/$userId';
    final data = await ApiClient.get(path);
    return (data as List<dynamic>)
        .map((c) => ApiCard.fromJson(c as Map<String, dynamic>))
        .toList();
  }

  static Future<void> submitReview(String cardId, ReviewRating rating) async {
    await ApiClient.post('/review', {'cardId': cardId, 'rating': rating.value});
  }
}
