import 'package:flutter/material.dart';
import '../../models/service_model.dart';
import '../../services/oustaz_service.dart';
import 'list_screen.dart';

class OuztaazCategoriesScreen extends StatefulWidget {
  const OuztaazCategoriesScreen({super.key});

  @override
  State<OuztaazCategoriesScreen> createState() => _OuztaazCategoriesScreenState();
}

class _OuztaazCategoriesScreenState extends State<OuztaazCategoriesScreen> {
  final _api = OustazServiceApi();
  late Future<List<ServiceModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = _api.fetchServices();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trouver un ouztaaz')),
      body: FutureBuilder<List<ServiceModel>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erreur: ${snapshot.error}'));
          }
          final services = snapshot.data ?? [];
          if (services.isEmpty) {
            return const Center(child: Text('Aucun service disponible'));
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.1,
            ),
            itemCount: services.length,
            itemBuilder: (_, i) {
              final s = services[i];
              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => OuztaazListScreen(service: s),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(16),
                child: Ink(
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text(
                        s.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF2D5F4F),
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
