import 'api_client.dart';

class ApiQuestion {
  const ApiQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswers,
    required this.isMultiSelect,
    this.explanation,
  });

  final String id;
  final String question;
  final List<String> options;
  final List<int> correctAnswers;
  final bool isMultiSelect;
  final String? explanation;

  factory ApiQuestion.fromJson(Map<String, dynamic> j) => ApiQuestion(
        id: j['id'] as String,
        question: j['question'] as String,
        options: (j['options'] as List<dynamic>).cast<String>(),
        correctAnswers: (j['correctAnswers'] as List<dynamic>).cast<int>(),
        isMultiSelect: j['isMultiSelect'] as bool? ?? false,
        explanation: j['explanation'] as String?,
      );
}

class ApiQuiz {
  const ApiQuiz({
    required this.id,
    required this.name,
    required this.moduleId,
    required this.questions,
  });

  final String id;
  final String name;
  final String moduleId;
  final List<ApiQuestion> questions;

  factory ApiQuiz.fromJson(Map<String, dynamic> j) => ApiQuiz(
        id: j['id'] as String,
        name: j['name'] as String,
        moduleId: j['moduleId'] as String,
        questions: (j['questions'] as List<dynamic>? ?? [])
            .map((q) => ApiQuestion.fromJson(q as Map<String, dynamic>))
            .toList(),
      );
}

class QuizService {
  static Future<List<ApiQuiz>> getByModule(String moduleId) async {
    final data = await ApiClient.get('/quizzes/module/$moduleId');
    return (data as List<dynamic>)
        .map((q) => ApiQuiz.fromJson(q as Map<String, dynamic>))
        .toList();
  }

  static Future<ApiQuiz> getOne(String quizId) async {
    final data = await ApiClient.get('/quizzes/$quizId');
    return ApiQuiz.fromJson(data as Map<String, dynamic>);
  }
}
