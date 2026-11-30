import 'package:flutter/material.dart';
import 'package:flutter_tp2/models/rdv.dart';

class CardReserv extends StatelessWidget {
  final Rdv reservationUser;
  const CardReserv({super.key, required this.reservationUser});

  String _formatDate(DateTime? date) {
    if (date == null) return 'Non définie';
    final jour = date.day.toString().padLeft(2, '0');
    final mois = date.month.toString().padLeft(2, '0');
    final annee = date.year.toString();
    return '$jour/$mois/$annee';
  }

  // Méthode pour formater l'heure au format "HH:mm"
  String _formatHeure(DateTime? heure) {
    if (heure == null) return 'Non définie';
    final h = heure.hour.toString().padLeft(2, '0');
    final m = heure.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              reservationUser.prestation?.isNotEmpty == true
                  ? reservationUser.prestation!
                  : 'Prestation non précisée',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Date: ${_formatDate(reservationUser.datedebut)}'),
            Text('Heure: ${_formatHeure(reservationUser.heuredebut)}'),
          ],
        ),
      ),
    );
  }
}
