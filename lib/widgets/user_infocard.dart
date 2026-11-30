import 'package:flutter/material.dart';
import 'package:flutter_tp2/widgets/info_ligne_user.dart';
import 'package:flutter_tp2/models/usr.dart';

class UserInfoCard extends StatelessWidget {
  final Usr user;
  final VoidCallback? onEdit;

  const UserInfoCard({super.key, required this.user, this.onEdit});

  String get _initials {
    final p = (user.prenom != null && user.prenom!.isNotEmpty)
        ? user.prenom!.substring(0, 1)
        : '';
    final n = (user.nom != null && user.nom!.isNotEmpty)
        ? user.nom!.substring(0, 1)
        : '';
    return (p + n).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              child: Text(_initials, style: const TextStyle(fontSize: 24)),
            ),
            const SizedBox(height: 12),
            InfoLigneUser(
              icone: Icons.person,
              label: 'Prénom',
              valeur: user.prenom ?? '',
            ),
            InfoLigneUser(
              icone: Icons.person_outline,
              label: 'Nom',
              valeur: user.nom ?? '',
            ),
            InfoLigneUser(
              icone: Icons.email_outlined,
              label: 'Email',
              valeur: user.email ?? '',
            ),
            InfoLigneUser(
              icone: Icons.badge_outlined,
              label: 'Rôle',
              valeur: user.role ?? '',
            ),
            InfoLigneUser(
              icone: Icons.tag,
              label: 'Identifiant',
              valeur: user.id?.toString() ?? '',
            ),
            FilledButton(onPressed: onEdit, child: const Text('Modifier')),
          ],
        ),
      ),
    );
  }
}
