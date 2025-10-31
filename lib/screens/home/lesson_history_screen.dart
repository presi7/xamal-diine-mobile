import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/lesson_provider.dart';
import 'lesson_detail_screen.dart';

class LessonHistoryScreen extends StatefulWidget {
  const LessonHistoryScreen({Key? key}) : super(key: key);

  @override
  State<LessonHistoryScreen> createState() => _LessonHistoryScreenState();
}

class _LessonHistoryScreenState extends State<LessonHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<LessonProvider>(context, listen: false).fetchLessonHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique des leçons'),
        backgroundColor: const Color(0xFF2D5F4F),
      ),
      body: Consumer<LessonProvider>(
        builder: (context, lessonProvider, child) {
          if (lessonProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (lessonProvider.historyLessons.isEmpty) {
            return const Center(
              child: Text('Aucune leçon disponible'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: lessonProvider.historyLessons.length,
            itemBuilder: (context, index) {
              final lesson = lessonProvider.historyLessons[index];
              return InkWell(
                onTap: () {
                  print('➡️ Tap sur leçon historique id=${lesson.id}');
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LessonHistoryDetailScreen(lesson: lesson),
                    ),
                  );
                },
                child: Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFF2D5F4F),
                      child: const Icon(Icons.book, color: Colors.white),
                    ),
                    title: Text(
                      lesson.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      _formatDate(lesson.publishDate),
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
