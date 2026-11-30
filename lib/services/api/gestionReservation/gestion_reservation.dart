import 'dart:convert';

import 'package:flutter_tp2/models/rdv.dart';
import 'package:flutter_tp2/services/api/gestionToken/gestion_token.dart';
import 'package:flutter_tp2/services/config.dart';
import 'package:http/http.dart' as http;

class GestionReservation {
  static Future<List<Rdv>> listerReservations() async {
    final token = await GestionToken.getToken();
    if (token == null || token.isEmpty) {
      throw StateError('Aucun token. Veuillez vous connecter.');
    }

    final response = await http.get(
      Uri.parse('${AppConfig.apiBaseUrl}/mobile/rdv'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Erreur API (${response.statusCode}).');
    }

    final decoded = json.decode(response.body);
    if (decoded is! List) {
      throw const FormatException(
        'La réponse API des rendez-vous n’est pas une liste.',
      );
    }

    return decoded.whereType<Map<String, dynamic>>().map(Rdv.fromJson).toList();
  }
}
