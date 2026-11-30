import 'package:flutter/material.dart';
import 'package:flutter_tp2/models/rdv.dart';
import 'package:flutter_tp2/services/api/gestionReservation/gestion_reservation.dart';
import 'package:flutter_tp2/widgets/card_reserv.dart';

class RdvApp extends StatefulWidget {
  const RdvApp({super.key});

  @override
  State<RdvApp> createState() => _RdvAppState();
}

class _RdvAppState extends State<RdvApp> {
  late Future<List<Rdv>> _futureReservations;
  int _filtreRdv = 0;
  String _recherche = '';

  @override
  void initState() {
    super.initState();
    _futureReservations = GestionReservation.listerReservations();
  }

  Future<void> _rafraichir() async {
    final future = GestionReservation.listerReservations();
    setState(() {
      _futureReservations = future;
    });
    await future;
  }

  List<Rdv> _filtrerReservations(List<Rdv> reservations) {
    final maintenant = DateTime.now();
    final aujourdHui = DateTime(
      maintenant.year,
      maintenant.month,
      maintenant.day,
    );
    final recherche = _recherche.trim().toLowerCase();

    return reservations.where((reservation) {
      final date = reservation.datedebut;
      final correspondDate = switch (_filtreRdv) {
        0 => true,
        1 =>
          date != null &&
              DateTime(date.year, date.month, date.day) == aujourdHui,
        2 =>
          date != null &&
              DateTime(date.year, date.month, date.day).isAfter(aujourdHui),
        3 =>
          date != null &&
              DateTime(date.year, date.month, date.day).isBefore(aujourdHui),
        _ => false,
      };

      final utilisateur = reservation.utilisateur;
      final texteRecherche = [
        reservation.prestation ?? '',
        utilisateur?.prenom ?? '',
        utilisateur?.nom ?? '',
      ].join(' ').toLowerCase();

      return correspondDate && texteRecherche.contains(recherche);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          const SizedBox(height: 8),
          const Text(
            'Tous les rendez-vous',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<int>(
            initialValue: _filtreRdv,
            decoration: const InputDecoration(
              labelText: 'Période',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            items: const [
              DropdownMenuItem(value: 0, child: Text('Tous les rendez-vous')),
              DropdownMenuItem(value: 1, child: Text("Aujourd'hui")),
              DropdownMenuItem(value: 2, child: Text('À venir')),
              DropdownMenuItem(value: 3, child: Text('Passés')),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _filtreRdv = value);
            },
          ),
          const SizedBox(height: 8),
          TextField(
            decoration: const InputDecoration(
              labelText: 'Rechercher une prestation ou un client',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (value) => setState(() => _recherche = value),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: FutureBuilder<List<Rdv>>(
              future: _futureReservations,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return RefreshIndicator(
                    onRefresh: _rafraichir,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        const SizedBox(height: 100),
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              'Impossible de charger les rendez-vous. '
                              '${snapshot.error}',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        Center(
                          child: TextButton.icon(
                            onPressed: _rafraichir,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Réessayer'),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final toutesReservations = snapshot.data ?? [];
                final reservations = _filtrerReservations(toutesReservations);
                return RefreshIndicator(
                  onRefresh: _rafraichir,
                  child: reservations.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            const SizedBox(height: 120),
                            Center(
                              child: Text(
                                toutesReservations.isEmpty
                                    ? 'Aucun rendez-vous'
                                    : 'Aucun rendez-vous ne correspond aux filtres',
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: reservations.length,
                          itemBuilder: (context, index) {
                            return CardReserv(
                              reservationUser: reservations[index],
                            );
                          },
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
