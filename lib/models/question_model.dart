class Question {
  final int id;
  final int userId;
  final String questionText;
  final String? audioUrl;
  final int? audioDuration;
  final String status;
  final DateTime createdAt;
  final Answer? answer;

  Question({
    required this.id,
    required this.userId,
    required this.questionText,
    this.audioUrl,
    this.audioDuration,
    required this.status,
    required this.createdAt,
    this.answer,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'],
      userId: json['user_id'],
      questionText: json['question_text'],
      audioUrl: json['audio_url'],
      audioDuration: json['audio_duration'],
      status: json['status'],
      createdAt: DateTime.parse(json['created_at']),
      answer: json['answer'] != null ? Answer.fromJson(json['answer']) : null,
    );
  }
}

class Answer {
  final int id;
  final int questionId;
  final String answerText;
  final String? audioUrl;
  final int? audioDuration;
  final bool isRead;
  final DateTime createdAt;

  Answer({
    required this.id,
    required this.questionId,
    required this.answerText,
    this.audioUrl,
    this.audioDuration,
    required this.isRead,
    required this.createdAt,
  });

  factory Answer.fromJson(Map<String, dynamic> json) {
    return Answer(
      id: json['id'],
      questionId: json['question_id'],
      answerText: json['answer_text'],
      audioUrl: json['audio_url'],
      audioDuration: json['audio_duration'],
      isRead: json['is_read'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
