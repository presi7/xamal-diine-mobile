import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:http/http.dart' as http;
import '../../providers/auth_provider.dart';
import '../../providers/lesson_provider.dart';
import 'lesson_history_screen.dart';
import 'questions_screen.dart';
import 'answers_screen.dart';
import '../ouztaaz/categories_screen.dart';

class LessonDetailScreen extends StatelessWidget {
  const LessonDetailScreen({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail de la leçon'),
        backgroundColor: const Color(0xFF2D5F4F),
      ),
      body: const Center(
        child: Text('Écran de détails à implémenter'),
      ),
    );
  }
}

class LessonTodayScreen extends StatefulWidget {
  const LessonTodayScreen({Key? key}) : super(key: key);

  @override
  State<LessonTodayScreen> createState() => _LessonTodayScreenState();
}

class _LessonTodayScreenState extends State<LessonTodayScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  Timer? _highlightTimer;
  int _currentWordIndex = -1;
  List<String> _tokens = [];
  List<bool> _isWordToken = [];
  int _wordCount = 0;
  bool _isAudioLoaded = false;
  double _volume = 1.0; // Volume par défaut à 100%

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<LessonProvider>(context, listen: false).fetchTodayLesson();
      Provider.of<LessonProvider>(context, listen: false).fetchLessonHistory();
    });

    // Configuration initiale de l'AudioPlayer
    _configureAudioPlayer();

    // Écouter les changements d'état du lecteur audio
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
        });
        print('🎵 État du lecteur: $state');
      }
    });

    _audioPlayer.onDurationChanged.listen((newDuration) {
      if (mounted) {
        setState(() {
          _duration = newDuration;
        });
        print('🎵 Durée audio: ${_formatDuration(newDuration)}');
      }
    });

    _audioPlayer.onPositionChanged.listen((newPosition) {
      if (mounted) {
        setState(() {
          _position = newPosition;
        });
      }
    });

    // Écouter les erreurs audio
    _audioPlayer.onPlayerComplete.listen((event) {
      print('🎵 Lecture terminée');
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _position = Duration.zero;
        });
        _stopTextHighlighting();
      }
    });
  }

  void _configureAudioPlayer() async {
    try {
      // Configurer le volume à 100%
      await _audioPlayer.setVolume(1.0);
      // Configurer la balance (centré)
      await _audioPlayer.setBalance(0.0);
      // Configurer la vitesse de lecture
      await _audioPlayer.setPlaybackRate(1.0);
      print('🎵 Configuration audio appliquée - Volume: 100%');
    } catch (e) {
      print('🎵 Erreur configuration audio: $e');
    }
  }

  @override
  void dispose() {
    _highlightTimer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  Widget _buildHomeHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2D5F4F).withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Lumière du Savoir',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D5F4F),
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Apprendre au quotidien et poser vos questions',
            style: TextStyle(fontSize: 14, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    Widget buildAction({required IconData icon, required String label, required VoidCallback onTap}) {
      return Expanded(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Ink(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: const Color(0xFF2D5F4F)),
                const SizedBox(height: 8),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        buildAction(
          icon: Icons.school,
          label: 'Trouver un ouztaaz',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const OuztaazCategoriesScreen()),
            );
          },
        ),
        const SizedBox(width: 12),
        buildAction(
          icon: Icons.question_answer,
          label: 'Questions',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const QuestionsScreen()),
            );
          },
        ),
        const SizedBox(width: 12),
        buildAction(
          icon: Icons.mark_chat_unread,
          label: 'Réponses',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AnswersScreen()),
            );
          },
        ),
      ],
    );
  }

  void _startTextHighlighting() {
    if (_wordCount == 0 || _duration.inSeconds == 0) return;
    _highlightTimer?.cancel();
    final millisecondsPerWord = _duration.inMilliseconds / _wordCount;
    _highlightTimer = Timer.periodic(
      Duration(milliseconds: millisecondsPerWord.round()),
      (timer) {
        if (_currentWordIndex < _wordCount - 1 && _isPlaying) {
          setState(() {
            _currentWordIndex++;
          });
        } else if (!_isPlaying) {
          timer.cancel();
        }
      },
    );
  }

  void _stopTextHighlighting() {
    _highlightTimer?.cancel();
    setState(() {
      _currentWordIndex = -1;
    });
  }

  void _updateHighlightFromPosition() {
    if (_wordCount == 0 || _duration.inSeconds == 0) return;
    final progress = _position.inMilliseconds / _duration.inMilliseconds;
    final newIndex = (progress * _wordCount).floor();
    if (newIndex != _currentWordIndex && newIndex < _wordCount) {
      setState(() {
        _currentWordIndex = newIndex;
      });
    }
  }

  void _prepareTokens(String content) {
    final matches = RegExp(r'\s+|\S+').allMatches(content);
    _tokens = matches.map((m) => m.group(0)!).toList();
    _isWordToken = _tokens.map((t) => !RegExp(r'^\s+$').hasMatch(t)).toList();
    _wordCount = _isWordToken.where((b) => b).length;
  }

  Future<String?> _validateAudioUrl(String url) async {
    try {
      final uri = Uri.parse(url);
      http.Response? headLike;
      try {
        final resp = await http.head(uri).timeout(const Duration(seconds: 8));
        headLike = resp;
        print('🔎 HEAD ${resp.statusCode} ct=${resp.headers['content-type']}');
      } catch (e) {
        print('🔎 HEAD échoué: $e');
      }

      if (headLike == null || headLike.statusCode >= 400 || (headLike.headers['content-type'] ?? '').isEmpty) {
        // Essayer un GET partiel très léger
        try {
          final respGet = await http.get(uri, headers: {'Range': 'bytes=0-1'}).timeout(const Duration(seconds: 8));
          headLike = respGet;
          print('🔎 GET range ${respGet.statusCode} ct=${respGet.headers['content-type']}');
        } catch (e) {
          print('🔎 GET range échoué: $e');
        }
      }

      if (headLike == null) return 'Aucune réponse du serveur';
      if (headLike.statusCode < 200 || headLike.statusCode >= 400) return 'HTTP ${headLike.statusCode}';

      final ct = headLike.headers['content-type'] ?? '';
      if (!(ct.startsWith('audio') || ct.contains('mp4') || ct.contains('mpeg'))) {
        return 'Type de contenu non audio: $ct';
      }
      return null;
    } catch (e) {
      return 'Erreur réseau: $e';
    }
  }

  Future<void> _playPauseAudio(String? audioUrl, String content) async {
    print('🎵 Tentative de lecture audio');
    print('🎵 Audio URL: $audioUrl');
    print('🎵 Audio URL est null: ${audioUrl == null}');
    print('🎵 Audio URL est vide: ${audioUrl?.isEmpty}');
    
    if (audioUrl == null || audioUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aucun fichier audio disponible'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      final validationError = await _validateAudioUrl(audioUrl);
      if (validationError != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Audio indisponible (${validationError}). Vérifie que 10.0.2.2:8000 est accessible et que le serveur renvoie un Content-Type audio et Accept-Ranges.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      if (_isPlaying) {
        await _audioPlayer.pause();
        _stopTextHighlighting();
        print('🎵 Audio mis en pause');
      } else {
        if (!_isAudioLoaded) {
          // Préparer les tokens pour la mise en évidence tout en préservant la mise en forme
          _prepareTokens(content);
          setState(() {
            _currentWordIndex = -1;
          });
          
          // S'assurer que le volume est bien configuré avant la lecture
          await _audioPlayer.setVolume(1.0);
          
          print('🎵 Chargement et lecture de l\'audio...');
          await _audioPlayer.play(UrlSource(audioUrl));
          _isAudioLoaded = true;
          print('🎵 Audio chargé et lecture démarrée');
        } else {
          // S'assurer que le volume est bien configuré avant de reprendre
          await _audioPlayer.setVolume(1.0);
          await _audioPlayer.resume();
          print('🎵 Reprise de l\'audio');
        }
        _startTextHighlighting();
      }
    } catch (e) {
      print('🎵 Erreur lors de la lecture audio: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur de lecture audio: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _stopAudio() async {
    await _audioPlayer.stop();
    _stopTextHighlighting();
    setState(() {
      _position = Duration.zero;
      _currentWordIndex = -1;
      _isAudioLoaded = false;
    });
  }

  Future<void> _seekRelative(int seconds) async {
    final newPosition = _position + Duration(seconds: seconds);
    if (newPosition >= Duration.zero && newPosition <= _duration) {
      await _audioPlayer.seek(newPosition);
      _updateHighlightFromPosition();
    }
  }

  List<TextSpan> _buildHighlightedText(String content) {
    if (_tokens.isEmpty) {
      _prepareTokens(content);
    }
    List<TextSpan> spans = [];
    int wordIndex = 0;
    for (int i = 0; i < _tokens.length; i++) {
      final token = _tokens[i];
      final isWord = _isWordToken[i];
      final isHighlighted = isWord && wordIndex == _currentWordIndex;
      spans.add(
        TextSpan(
          text: token,
          style: TextStyle(
            backgroundColor: isHighlighted
                ? const Color(0xFFFFEB3B).withOpacity(0.6)
                : Colors.transparent,
            fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      );
      if (isWord) {
        wordIndex++;
      }
    }
    return spans;
  }

  Widget _buildLessonHistoryView(LessonProvider lessonProvider) {
    final historyLessons = lessonProvider.historyLessons;
    
    if (historyLessons.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.book_outlined,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            const Text(
              'Aucune leçon disponible\npour aujourd\'hui',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            const Text(
              'Aucun historique de leçons disponible',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête pour l'historique
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF2D5F4F).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.history,
                  color: const Color(0xFF2D5F4F),
                  size: 24,
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Historique des leçons',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D5F4F),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  color: const Color(0xFF2D5F4F),
                  onPressed: () {
                    lessonProvider.fetchLessonHistory();
                    lessonProvider.fetchTodayLesson();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Liste des leçons historiques
          ...historyLessons.map((historyLesson) => _buildHistoryLessonCard(historyLesson)).toList(),
        ],
      ),
    );
  }

  Widget _buildHistoryLessonCard(dynamic lesson) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => LessonHistoryDetailScreen(lesson: lesson),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          lesson.title,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2D5F4F),
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios,
                        color: Color(0xFF2D5F4F),
                        size: 16,
                      ),
                    ],
                  ),
                const Divider(height: 32),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.6,
                      color: Colors.black87,
                    ),
                    children: _buildHighlightedText(lesson.content),
                  ),
                ),
                if (lesson.source != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    '— ${lesson.source}',
                    style: TextStyle(
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                // Contrôles audio pour les leçons historiques
                if (lesson.audioUrl != null) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2D5F4F).withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        // Contrôle de volume
                        Row(
                          children: [
                            const Icon(Icons.volume_down, color: Color(0xFF2D5F4F)),
                            Expanded(
                              child: Slider(
                                value: _volume,
                                min: 0.0,
                                max: 1.0,
                                divisions: 10,
                                onChanged: (value) async {
                                  setState(() {
                                    _volume = value;
                                  });
                                  await _audioPlayer.setVolume(value);
                                  print('🎵 Volume ajusté à: ${(value * 100).round()}%');
                                },
                                activeColor: const Color(0xFF2D5F4F),
                              ),
                            ),
                            const Icon(Icons.volume_up, color: Color(0xFF2D5F4F)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.replay_10),
                              iconSize: 32,
                              color: const Color(0xFF2D5F4F),
                              onPressed: _isAudioLoaded ? () => _seekRelative(-10) : null,
                            ),
                            const SizedBox(width: 16),
                            Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFF2D5F4F),
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                icon: Icon(
                                  _isPlaying ? Icons.pause : Icons.play_arrow,
                                  color: Colors.white,
                                ),
                                iconSize: 36,
                                onPressed: () => _playPauseAudio(lesson.audioUrl, lesson.content),
                              ),
                            ),
                            const SizedBox(width: 16),
                            IconButton(
                              icon: const Icon(Icons.stop),
                              iconSize: 32,
                              color: const Color(0xFF2D5F4F),
                              onPressed: _isAudioLoaded ? _stopAudio : null,
                            ),
                            const SizedBox(width: 16),
                            IconButton(
                              icon: const Icon(Icons.forward_10),
                              iconSize: 32,
                              color: const Color(0xFF2D5F4F),
                              onPressed: _isAudioLoaded ? () => _seekRelative(10) : null,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (_isAudioLoaded) ...[
                    const SizedBox(height: 16),
                    Column(
                      children: [
                        Slider(
                          value: _position.inSeconds.toDouble(),
                          max: _duration.inSeconds > 0 ? _duration.inSeconds.toDouble() : 1.0,
                          onChanged: (value) async {
                            final position = Duration(seconds: value.toInt());
                            await _audioPlayer.seek(position);
                            _updateHighlightFromPosition();
                          },
                          activeColor: const Color(0xFF2D5F4F),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(_formatDuration(_position)),
                              Text(_formatDuration(_duration)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ] else ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.volume_off, color: Colors.grey),
                        SizedBox(width: 12),
                        Text(
                          'Aucun fichier audio disponible',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
    );
  }

  void _navigateToLessonDetails(dynamic lesson) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LessonHistoryDetailScreen(lesson: lesson),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Leçon du jour'),
        backgroundColor: const Color(0xFF2D5F4F),
      ),
      body: Consumer<LessonProvider>(
        builder: (context, lessonProvider, child) {
          if (lessonProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final lesson = lessonProvider.todayLesson;
          if (lesson == null) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHomeHeader(),
                  const SizedBox(height: 12),
                  _buildQuickActions(context),
                  const SizedBox(height: 16),
                  Expanded(child: _buildLessonHistoryView(lessonProvider)),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHomeHeader(),
                const SizedBox(height: 12),
                _buildQuickActions(context),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lesson.title,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D5F4F),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _formatDate(lesson.publishDate),
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      const Divider(height: 32),
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.6,
                            color: Colors.black87,
                          ),
                          children: _buildHighlightedText(lesson.content),
                        ),
                      ),
                      if (lesson.source != null) ...[
                        const SizedBox(height: 16),
                        Text(
                          '— ${lesson.source}',
                          style: TextStyle(
                            fontSize: 14,
                            fontStyle: FontStyle.italic,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      // Contrôles audio
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2D5F4F).withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            // Contrôle de volume
                            Row(
                              children: [
                                const Icon(Icons.volume_down, color: Color(0xFF2D5F4F)),
                                Expanded(
                                  child: Slider(
                                    value: _volume,
                                    min: 0.0,
                                    max: 1.0,
                                    divisions: 10,
                                    onChanged: (value) async {
                                      setState(() {
                                        _volume = value;
                                      });
                                      await _audioPlayer.setVolume(value);
                                      print('🎵 Volume ajusté à: ${(value * 100).round()}%');
                                    },
                                    activeColor: const Color(0xFF2D5F4F),
                                  ),
                                ),
                                const Icon(Icons.volume_up, color: Color(0xFF2D5F4F)),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.replay_10),
                                  iconSize: 32,
                                  color: const Color(0xFF2D5F4F),
                                  onPressed: _isAudioLoaded ? () => _seekRelative(-10) : null,
                                ),
                                const SizedBox(width: 16),
                                Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2D5F4F),
                                    shape: BoxShape.circle,
                                  ),
                                  child: IconButton(
                                    icon: Icon(
                                      _isPlaying ? Icons.pause : Icons.play_arrow,
                                      color: Colors.white,
                                    ),
                                    iconSize: 36,
                                    onPressed: () => _playPauseAudio(lesson.audioUrl, lesson.content),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                IconButton(
                                  icon: const Icon(Icons.stop),
                                  iconSize: 32,
                                  color: const Color(0xFF2D5F4F),
                                  onPressed: _isAudioLoaded ? _stopAudio : null,
                                ),
                                const SizedBox(width: 16),
                                IconButton(
                                  icon: const Icon(Icons.forward_10),
                                  iconSize: 32,
                                  color: const Color(0xFF2D5F4F),
                                  onPressed: _isAudioLoaded ? () => _seekRelative(10) : null,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (_isAudioLoaded) ...[
                        const SizedBox(height: 16),
                        Column(
                          children: [
                            Slider(
                              value: _position.inSeconds.toDouble(),
                              max: _duration.inSeconds > 0 ? _duration.inSeconds.toDouble() : 1.0,
                              onChanged: (value) async {
                                final position = Duration(seconds: value.toInt());
                                await _audioPlayer.seek(position);
                                _updateHighlightFromPosition();
                              },
                              activeColor: const Color(0xFF2D5F4F),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(_formatDuration(_position)),
                                  Text(_formatDuration(_duration)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LessonHistoryScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.history),
                  label: const Text('Voir l\'historique'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF2D5F4F),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
      'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
}

class LessonHistoryDetailScreen extends StatefulWidget {
  final dynamic lesson;

  const LessonHistoryDetailScreen({Key? key, required this.lesson}) : super(key: key);

  @override
  State<LessonHistoryDetailScreen> createState() => _LessonHistoryDetailScreenState();
}

class _LessonHistoryDetailScreenState extends State<LessonHistoryDetailScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  Timer? _highlightTimer;
  int _currentWordIndex = -1;
  List<String> _tokens = [];
  List<bool> _isWordToken = [];
  int _wordCount = 0;
  bool _isAudioLoaded = false;
  double _volume = 1.0;

  @override
  void initState() {
    super.initState();
    _configureAudioPlayer();

    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
        });
        print('🎵 État du lecteur: $state');
      }
    });

    _audioPlayer.onDurationChanged.listen((newDuration) {
      if (mounted) {
        setState(() {
          _duration = newDuration;
        });
        print('🎵 Durée audio: ${_formatDuration(newDuration)}');
      }
    });

    _audioPlayer.onPositionChanged.listen((newPosition) {
      if (mounted) {
        setState(() {
          _position = newPosition;
        });
      }
    });

    _audioPlayer.onPlayerComplete.listen((event) {
      print('🎵 Lecture terminée');
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _position = Duration.zero;
        });
        _stopTextHighlighting();
      }
    });
  }

  @override
  void dispose() {
    _highlightTimer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _configureAudioPlayer() async {
    try {
      await _audioPlayer.setVolume(1.0);
      await _audioPlayer.setBalance(0.0);
      await _audioPlayer.setPlaybackRate(1.0);
      print('🎵 Configuration audio appliquée - Volume: 100%');
    } catch (e) {
      print('🎵 Erreur configuration audio: $e');
    }
  }

  void _startTextHighlighting() {
    if (_wordCount == 0 || _duration.inSeconds == 0) return;
    _highlightTimer?.cancel();
    final millisecondsPerWord = _duration.inMilliseconds / _wordCount;
    
    _highlightTimer = Timer.periodic(
      Duration(milliseconds: millisecondsPerWord.round()),
      (timer) {
        if (_currentWordIndex < _wordCount - 1 && _isPlaying) {
          setState(() {
            _currentWordIndex++;
          });
        } else if (!_isPlaying) {
          timer.cancel();
        }
      },
    );
  }

  void _stopTextHighlighting() {
    _highlightTimer?.cancel();
    setState(() {
      _currentWordIndex = -1;
    });
  }

  void _updateHighlightFromPosition() {
    if (_wordCount == 0 || _duration.inSeconds == 0) return;
    final progress = _position.inMilliseconds / _duration.inMilliseconds;
    final newIndex = (progress * _wordCount).floor();
    if (newIndex != _currentWordIndex && newIndex < _wordCount) {
      setState(() {
        _currentWordIndex = newIndex;
      });
    }
  }

  void _prepareTokens(String content) {
    final matches = RegExp(r'\s+|\S+').allMatches(content);
    _tokens = matches.map((m) => m.group(0)!).toList();
    _isWordToken = _tokens.map((t) => !RegExp(r'^\s+$').hasMatch(t)).toList();
    _wordCount = _isWordToken.where((b) => b).length;
  }

  Future<void> _playPauseAudio(String? audioUrl, String content) async {
    print('🎵 Tentative de lecture audio');
    print('🎵 Audio URL: $audioUrl');
    
    if (audioUrl == null || audioUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aucun fichier audio disponible'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      if (_isPlaying) {
        await _audioPlayer.pause();
        _stopTextHighlighting();
        print('🎵 Audio mis en pause');
      } else {
        if (!_isAudioLoaded) {
          _prepareTokens(content);
          setState(() {
            _currentWordIndex = -1;
          });
          
          await _audioPlayer.setVolume(1.0);
          print('🎵 Chargement et lecture de l\'audio...');
          await _audioPlayer.play(UrlSource(audioUrl));
          _isAudioLoaded = true;
          print('🎵 Audio chargé et lecture démarrée');
        } else {
          await _audioPlayer.setVolume(1.0);
          await _audioPlayer.resume();
          print('🎵 Reprise de l\'audio');
        }
        _startTextHighlighting();
      }
    } catch (e) {
      print('🎵 Erreur lors de la lecture audio: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur de lecture audio: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _stopAudio() async {
    await _audioPlayer.stop();
    _stopTextHighlighting();
    setState(() {
      _position = Duration.zero;
      _currentWordIndex = -1;
      _isAudioLoaded = false;
    });
  }

  Future<void> _seekRelative(int seconds) async {
    final newPosition = _position + Duration(seconds: seconds);
    if (newPosition >= Duration.zero && newPosition <= _duration) {
      await _audioPlayer.seek(newPosition);
      _updateHighlightFromPosition();
    }
  }

  List<TextSpan> _buildHighlightedText(String content) {
    if (_tokens.isEmpty) {
      _prepareTokens(content);
    }
    List<TextSpan> spans = [];
    int wordIndex = 0;
    for (int i = 0; i < _tokens.length; i++) {
      final token = _tokens[i];
      final isWord = _isWordToken[i];
      final isHighlighted = isWord && wordIndex == _currentWordIndex;
      spans.add(
        TextSpan(
          text: token,
          style: TextStyle(
            backgroundColor: isHighlighted
                ? const Color(0xFFFFEB3B).withOpacity(0.6)
                : Colors.transparent,
            fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      );
      if (isWord) {
        wordIndex++;
      }
    }
    return spans;
  }

  String _formatDate(DateTime date) {
    final months = [
      'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
      'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail de la leçon'),
        backgroundColor: const Color(0xFF2D5F4F),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.lesson.title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D5F4F),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formatDate(widget.lesson.publishDate),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const Divider(height: 32),
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.6,
                        color: Colors.black87,
                      ),
                      children: _buildHighlightedText(widget.lesson.content),
                    ),
                  ),
                  if (widget.lesson.source != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      '— ${widget.lesson.source}',
                      style: TextStyle(
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  // Contrôles audio
                  if (widget.lesson.audioUrl != null) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2D5F4F).withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          // Contrôle de volume
                          Row(
                            children: [
                              const Icon(Icons.volume_down, color: Color(0xFF2D5F4F)),
                              Expanded(
                                child: Slider(
                                  value: _volume,
                                  min: 0.0,
                                  max: 1.0,
                                  divisions: 10,
                                  onChanged: (value) async {
                                    setState(() {
                                      _volume = value;
                                    });
                                    await _audioPlayer.setVolume(value);
                                    print('🎵 Volume ajusté à: ${(value * 100).round()}%');
                                  },
                                  activeColor: const Color(0xFF2D5F4F),
                                ),
                              ),
                              const Icon(Icons.volume_up, color: Color(0xFF2D5F4F)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.replay_10),
                                iconSize: 32,
                                color: const Color(0xFF2D5F4F),
                                onPressed: _isAudioLoaded ? () => _seekRelative(-10) : null,
                              ),
                              const SizedBox(width: 16),
                              Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2D5F4F),
                                  shape: BoxShape.circle,
                                ),
                                child: IconButton(
                                  icon: Icon(
                                    _isPlaying ? Icons.pause : Icons.play_arrow,
                                    color: Colors.white,
                                  ),
                                  iconSize: 36,
                                  onPressed: () => _playPauseAudio(widget.lesson.audioUrl, widget.lesson.content),
                                ),
                              ),
                              const SizedBox(width: 16),
                              IconButton(
                                icon: const Icon(Icons.stop),
                                iconSize: 32,
                                color: const Color(0xFF2D5F4F),
                                onPressed: _isAudioLoaded ? _stopAudio : null,
                              ),
                              const SizedBox(width: 16),
                              IconButton(
                                icon: const Icon(Icons.forward_10),
                                iconSize: 32,
                                color: const Color(0xFF2D5F4F),
                                onPressed: _isAudioLoaded ? () => _seekRelative(10) : null,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (_isAudioLoaded) ...[
                      const SizedBox(height: 16),
                      Column(
                        children: [
                          Slider(
                            value: _position.inSeconds.toDouble(),
                            max: _duration.inSeconds > 0 ? _duration.inSeconds.toDouble() : 1.0,
                            onChanged: (value) async {
                              final position = Duration(seconds: value.toInt());
                              await _audioPlayer.seek(position);
                              _updateHighlightFromPosition();
                            },
                            activeColor: const Color(0xFF2D5F4F),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(_formatDuration(_position)),
                                Text(_formatDuration(_duration)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.volume_off, color: Colors.grey),
                          SizedBox(width: 12),
                          Text(
                            'Aucun fichier audio disponible',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}