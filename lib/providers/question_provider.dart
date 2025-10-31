import 'package:flutter/material.dart';
import '../models/question_model.dart';
import '../services/api_service.dart';
import '../constants/api_constants.dart';

class QuestionProvider with ChangeNotifier {
  List<Question> _questions = [];
  List<Answer> _answers = [];
  bool _isLoading = false;
  String? _error;

  List<Question> get questions => _questions;
  List<Answer> get answers => _answers;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchQuestions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.get(ApiConstants.questions);

      if (response['success'] == true) {
        final data = response['data'];
        if (data['data'] != null) {
          _questions = (data['data'] as List)
              .map((json) => Question.fromJson(json))
              .toList();
        }
      } else {
        _error = response['message'];
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchAnswers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.get(ApiConstants.answers);

      if (response['success'] == true) {
        final data = response['data'];
        if (data['data'] != null) {
          _answers = (data['data'] as List)
              .map((json) => Answer.fromJson(json))
              .toList();
        }
      } else {
        _error = response['message'];
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> askQuestion(String questionText, {String? audioUrl}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.post(
        ApiConstants.questions,
        {
          'question_text': questionText,
          if (audioUrl != null) 'audio_url': audioUrl,
        },
      );

      if (response['success'] == true) {
        await fetchQuestions(); // Recharger la liste
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'];
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> markAnswerAsRead(int answerId) async {
    try {
      await ApiService.post(ApiConstants.markAnswerRead(answerId), {});

      final index = _answers.indexWhere((a) => a.id == answerId);
      if (index != -1) {
        // Créer une nouvelle instance avec isRead modifié
        _answers[index] = Answer(
          id: _answers[index].id,
          questionId: _answers[index].questionId,
          answerText: _answers[index].answerText,
          audioUrl: _answers[index].audioUrl,
          audioDuration: _answers[index].audioDuration,
          isRead: true,
          createdAt: _answers[index].createdAt,
        );
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  int get unreadAnswersCount => _answers.where((a) => !a.isRead).length;
}