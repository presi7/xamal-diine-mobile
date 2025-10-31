class ApiConstants {
  // Changez cette URL selon votre configuration
  static const String baseUrl = 'http://10.0.2.2:8000/api'; // Pour émulateur Android
  // static const String baseUrl = 'http://localhost:8000/api'; // Pour iOS Simulator
  // static const String baseUrl = 'http://VOTRE_IP:8000/api'; // Pour device physique

  // Auth endpoints
  static const String login = '$baseUrl/login';
  static const String register = '$baseUrl/register';
  static const String logout = '$baseUrl/logout';

  // Lesson endpoints
  static const String lessonToday = '$baseUrl/lessons/today';
  static const String lessonHistory = '$baseUrl/lessons/history';
  static String lessonById(int id) => '$baseUrl/lessons/$id';
  static String markLessonRead(int id) => '$baseUrl/lessons/$id/mark-read';
  static String markLessonListened(int id) => '$baseUrl/lessons/$id/mark-listened';

  // Question endpoints
  static const String questions = '$baseUrl/questions';
  static String questionById(int id) => '$baseUrl/questions/$id';

  // Answer endpoints
  static const String answers = '$baseUrl/answers';
  static String answerById(int id) => '$baseUrl/answers/$id';
  static String markAnswerRead(int id) => '$baseUrl/answers/$id/mark-read';

  // Profile endpoints
  static const String profile = '$baseUrl/profile';

  // Services & Oustaz endpoints (Laravel)
  static const String services = '$baseUrl/services';
  static String oustazByService(int serviceId) => '$baseUrl/services/$serviceId/oustaz';
}