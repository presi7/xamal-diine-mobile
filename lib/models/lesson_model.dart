class Lesson {
  final int id;
  final String title;
  final String content;
  final String? audioUrl;
  final int? audioDuration;
  final String? source;
  final String? category;
  final DateTime publishDate;
  final bool isPublished;
  bool? isRead;
  bool? isListened;

  Lesson({
    required this.id,
    required this.title,
    required this.content,
    this.audioUrl,
    this.audioDuration,
    this.source,
    this.category,
    required this.publishDate,
    required this.isPublished,
    this.isRead,
    this.isListened,
  });

  static String? _normalizeAudioUrl(String? url) {
    if (url == null) return null;
    String normalized = url;
    if (normalized.startsWith('http://127.0.0.1')) {
      normalized = normalized.replaceFirst('http://127.0.0.1', 'http://10.0.2.2');
    }
    if (normalized.startsWith('http://localhost')) {
      normalized = normalized.replaceFirst('http://localhost', 'http://10.0.2.2');
    }

    final uri = Uri.tryParse(normalized);
    if (uri == null) return normalized;

    final host = uri.host.isEmpty ? '10.0.2.2' : uri.host;
    final scheme = uri.scheme.isEmpty ? 'http' : uri.scheme;
    final isAlreadyRange = uri.path.startsWith('/api/media/audio/');

    if (isAlreadyRange) {
      return Uri(
        scheme: scheme,
        host: host,
        port: uri.hasPort ? uri.port : 8000,
        path: uri.path,
      ).toString();
    }

    final segments = uri.pathSegments;
    String? fileName;
    if (segments.isNotEmpty) {
      fileName = segments.last;
    }

    final looksLikeStorage = uri.path.contains('/storage/') || uri.path.contains('/audios/');
    final looksLikeAudioFile = fileName != null && (fileName.endsWith('.mp3') || fileName.endsWith('.mp4') || fileName.endsWith('.m4a') || fileName.endsWith('.aac'));

    if (looksLikeStorage && looksLikeAudioFile && fileName != null) {
      return Uri(
        scheme: scheme,
        host: host,
        port: uri.hasPort ? uri.port : 8000,
        path: '/api/media/audio/$fileName',
      ).toString();
    }

    return normalized;
  }

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      audioUrl: _normalizeAudioUrl(json['audio_url']),
      audioDuration: json['audio_duration'],
      source: json['source'],
      category: json['category'],
      publishDate: DateTime.parse(json['publish_date']),
      isPublished: json['is_published'] ?? false,
      isRead: json['is_read'],
      isListened: json['is_listened'],
    );
  }
}