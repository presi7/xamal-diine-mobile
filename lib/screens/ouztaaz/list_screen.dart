import 'package:flutter/material.dart';
import '../../models/service_model.dart';
import '../../models/oustaz_profile_model.dart';
import '../../services/oustaz_service.dart';
import 'detail_screen.dart';

class OuztaazListScreen extends StatefulWidget {
  final ServiceModel service;
  const OuztaazListScreen({super.key, required this.service});

  @override
  State<OuztaazListScreen> createState() => _OuztaazListScreenState();
}

class _OuztaazListScreenState extends State<OuztaazListScreen> {
  final _api = OustazServiceApi();
  final _searchCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();

  Future<({List<OustazProfileModel> items, int? currentPage, int? lastPage})>? _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load({int page = 1}) {
    setState(() {
      _future = _api.fetchOustazByService(
        widget.service.id,
        city: _cityCtrl.text.trim().isEmpty ? null : _cityCtrl.text.trim(),
        q: _searchCtrl.text.trim().isEmpty ? null : _searchCtrl.text.trim(),
        page: page,
      );
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.service.name)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Rechercher (nom, description...)',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _load(),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 120,
                  child: TextField(
                    controller: _cityCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Ville',
                      prefixIcon: Icon(Icons.location_city),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _load(),
                  ),
                ),
                IconButton(
                  onPressed: () => _load(),
                  icon: const Icon(Icons.filter_alt),
                  tooltip: 'Filtrer',
                )
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<({List<OustazProfileModel> items, int? currentPage, int? lastPage})>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Erreur: ${snapshot.error}'));
                }
                final data = snapshot.data;
                final items = data?.items ?? [];
                if (items.isEmpty) {
                  return const Center(child: Text('Aucun profil trouvé'));
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final p = items[i];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.grey.shade200,
                          backgroundImage: p.photoUrl != null && p.photoUrl!.isNotEmpty
                              ? NetworkImage(p.photoUrl!)
                              : null,
                          child: (p.photoUrl == null || p.photoUrl!.isEmpty)
                              ? const Icon(Icons.person)
                              : null,
                        ),
                        title: Text('${p.firstName} ${p.lastName}'),
                        subtitle: Text([
                          if (p.city != null && p.city!.isNotEmpty) p.city!,
                          if (p.address != null && p.address!.isNotEmpty) p.address!,
                          if (p.description != null && p.description!.isNotEmpty) p.description!,
                        ].join('\n')),
                        isThreeLine: true,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => OuztaazDetailScreen(profile: p),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
