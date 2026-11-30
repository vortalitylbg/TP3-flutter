import 'package:flutter_tp2/models/rdv.dart';
import 'dart:convert';



class GestionReservation {
  static Future<List<Rdv>> listerReservations() async {
    // Récupération du token de l'utilisateur pour l'authentification
    
  // Construction de l'URL de l'API pour récupérer les réservations de l'utilisateur
    // Décodage de la réponse JSON de l'API
    final decoded = json.decode(response.body);

    List<dynamic> listeBrute = [];
    // Vérification si la réponse est une liste
    if (decoded is List) {      
      listeBrute = decoded;
    } 
    // Convertion des données en objets Rdv
    return listeBrute
      .whereType<Map<String, dynamic>>()
      .map(Rdv.fromJson)
      .toList();
  } catch (_) {
    return [];
  }
  

}