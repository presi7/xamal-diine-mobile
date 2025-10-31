import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/oustaz_profile_model.dart';

class OuztaazDetailScreen extends StatelessWidget {
  final OustazProfileModel profile;
  const OuztaazDetailScreen({super.key, required this.profile});

  Future<void> _callPhone(BuildContext context) async {
    final phone = profile.phone?.trim();
    if (phone == null || phone.isEmpty) {
      _showSnack(context, 'Numéro indisponible');
      return;
    }
    try {
      final uri = Uri(scheme: 'tel', path: phone);
      if (await canLaunchUrl(uri)) {
        final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (!ok) _showSnack(context, 'Impossible d\'ouvrir l\'appel');
      } else {
        _showSnack(context, 'Aucune application d\'appel disponible');
      }
    } catch (e) {
      _showSnack(context, 'Erreur: $e');
    }
  }

  Future<void> _openWhatsApp(BuildContext context) async {
    final phone = profile.phone?.replaceAll(' ', '');
    if (phone == null || phone.isEmpty) {
      _showSnack(context, 'Numéro indisponible');
      return;
    }
    try {
      final text = Uri.encodeComponent('Salam, j\'ai vu votre profil.');
      final waUri = Uri.parse('https://wa.me/$phone?text=$text');
      if (await canLaunchUrl(waUri)) {
        final ok = await launchUrl(waUri, mode: LaunchMode.externalApplication);
        if (!ok) _showSnack(context, 'WhatsApp non disponible');
      } else {
        _showSnack(context, 'WhatsApp non disponible');
      }
    } catch (e) {
      _showSnack(context, 'Erreur: $e');
    }
  }

  void _showSnack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${profile.firstName} ${profile.lastName}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CircleAvatar(
                radius: 48,
                backgroundColor: Colors.grey.shade200,
                backgroundImage: (profile.photoUrl != null && profile.photoUrl!.isNotEmpty)
                    ? NetworkImage(profile.photoUrl!)
                    : null,
                child: (profile.photoUrl == null || profile.photoUrl!.isEmpty)
                    ? const Icon(Icons.person, size: 42)
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '${profile.firstName} ${profile.lastName}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if ((profile.city ?? '').isNotEmpty || (profile.address ?? '').isNotEmpty)
              Row(
                children: [
                  const Icon(Icons.location_on, size: 18, color: Colors.grey),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      [profile.city, profile.address].where((e) => (e ?? '').isNotEmpty).join(' • '),
                      style: const TextStyle(color: Colors.grey),
                    ),
                  )
                ],
              ),
            if ((profile.phone ?? '').isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.phone, size: 18, color: Colors.grey),
                  const SizedBox(width: 6),
                  Text(profile.phone!),
                ],
              ),
            ],
            const SizedBox(height: 16),
            const Text('Description', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(profile.description ?? '—'),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _callPhone(context),
                    icon: const Icon(Icons.call),
                    label: const Text('Appeler'),
                    style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _openWhatsApp(context),
                    icon: const Icon(Icons.chat),
                    label: const Text('WhatsApp'),
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
