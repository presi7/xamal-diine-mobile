import 'package:flutter/material.dart';
import '../models/lesson_model.dart';
import '../services/api_service.dart';
import '../constants/api_constants.dart';

class LessonProvider with ChangeNotifier {
  Lesson? _todayLesson;
  List<Lesson> _historyLessons = [];
  bool _isLoading = false;
  String? _error;
  Lesson? get todayLesson => _todayLesson;
  List<Lesson> get historyLessons => _historyLessons;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchTodayLesson() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.get(ApiConstants.lessonToday);
      print(' Réponse API leçon du jour: $response');

      if (response['success'] == true) {
        print('Données de la leçon: ${response['data']}');
        print('Audio URL reçu: ${response['data']['audio_url']}');
        print('📝 CONTENU REÇU DU BACKEND: ${response['data']['content']}');
        print('📝 TITRE REÇU DU BACKEND: ${response['data']['title']}');
        _todayLesson = Lesson.fromJson(response['data']);
        print('Audio URL dans le modèle: ${_todayLesson?.audioUrl}');
        print('📝 CONTENU DANS LE MODÈLE: ${_todayLesson?.content}');
      } else {
        _error = response['message'];
        _todayLesson = null;
      }
    } catch (e) {
      print('Erreur fetchTodayLesson: $e');
      _error = e.toString();
      _todayLesson = null;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchLessonHistory() async {
    _isLoading = true;
    _error = null;

    try {
      final response = await ApiService.get(ApiConstants.lessonHistory);

      if (response['success'] == true) {
        final data = response['data'];
        if (data['data'] != null) {
          _historyLessons = (data['data'] as List)
              .map((json) => Lesson.fromJson(json))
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

  Future<void> markAsRead(int lessonId) async {
    try {
      await ApiService.post(ApiConstants.markLessonRead(lessonId), {});

      if (_todayLesson?.id == lessonId) {
        _todayLesson?.isRead = true;
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> markAsListened(int lessonId) async {
    try {
      await ApiService.post(ApiConstants.markLessonListened(lessonId), {});

      if (_todayLesson?.id == lessonId) {
        _todayLesson?.isListened = true;
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}