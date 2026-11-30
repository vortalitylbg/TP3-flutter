import 'dart:convert';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_tp2/models/usr.dart';
import 'package:flutter_tp2/services/api/gestionToken/gestion_token.dart';
import 'package:flutter_tp2/services/config.dart';
import 'package:http/http.dart' as http;

class UsrApi {
  static String? currentToken;

  Map<String, dynamic>? _decodeBody(String body) {
    if (body.isEmpty) return null;

    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {
      return null;
    }

    return null;
  }

  Future<Map<String, dynamic>?> loginUser(String mail, String paswd) async {
    final url = Uri.parse('${AppConfig.apiBaseUrl}/mobile/login');

    try {
      final response = await http
          .post(
            url,
            headers: <String, String>{
              'Content-Type': 'application/json; charset=UTF-8',
              'Accept': 'application/json',
            },
            body: jsonEncode(<String, String>{
              'email': mail,
              'motpasse': paswd,
            }),
          )
          .timeout(const Duration(seconds: 45));

      final data = _decodeBody(response.body);

      if (response.statusCode == 200) {
        if (data != null && data['status'] == 'success') {
          final dynamic token =
              data['token'] ?? data['data']?['token'] ?? data['access_token'];
          if (token != null) {
            currentToken = token.toString();
          }

          return {
            'ok': true,
            'message': data['message'] ?? 'Connexion réussie',
            'user': data['data'],
            'token': token,
          };
        }

        return {
          'ok': false,
          'message': data?['message'] ?? 'Réponse API invalide.',
          'user': null,
          'token': null,
        };
      }

      if (response.statusCode == 401) {
        final backendMessage =
            data?['message'] ??
            data?['error'] ??
            data?['detail'] ??
            'Identifiants invalides ou accès non autorisé.';
        return {
          'ok': false,
          'message': backendMessage,
          'user': null,
          'token': null,
        };
      }

      if (response.statusCode == 422) {
        return {
          'ok': false,
          'message': data?['message'] ?? 'Identifiants incorrects',
          'user': null,
          'token': null,
        };
      }

      return {
        'ok': false,
        'message':
            data?['message'] ?? 'Erreur serveur (${response.statusCode})',
        'user': null,
        'token': null,
      };
    } catch (e) {
      debugPrint('Erreur loginUser: $e');
      return {
        'ok': false,
        'message': 'Erreur inattendue pendant la connexion API.',
        'user': null,
        'token': null,
      };
    }
  }

  static Future<Usr?> rechercheInfoUsr() async {
    final token = await GestionToken.getToken();
    if (token == null || token.isEmpty) {
      return null;
    }
    final response = await http.get(
      Uri.parse('${AppConfig.apiBaseUrl}/mobile/me'),
      headers: {'accept': 'application/json', 'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final raw = jsonDecode(response.body);
      return Usr.fromJson(raw);
    }
    return null;
  }

  Future<Map<String, dynamic>> verifyTwoFactorCode({
    required String email,
    required String code,
    String? token,
  }) async {
    final authToken = token ?? currentToken;
    final url = Uri.parse('${AppConfig.apiBaseUrl}/mobile/verify-2fa');

    try {
      final response = await http
          .post(
            url,
            headers: <String, String>{
              'Content-Type': 'application/json; charset=UTF-8',
              'Accept': 'application/json',
              if (authToken != null && authToken.isNotEmpty)
                'Authorization': 'Bearer $authToken',
            },
            body: jsonEncode({
              'email': email,
              'code': code,
              'otp': code,
              'two_factor_code': code,
              if (authToken != null && authToken.isNotEmpty) 'token': authToken,
            }),
          )
          .timeout(const Duration(seconds: 45));

      final data = _decodeBody(response.body);
      final resultToken =
          data?['token'] ?? data?['data']?['token'] ?? data?['access_token'];

      if (resultToken != null) {
        currentToken = resultToken.toString();
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        final verifiedToken = resultToken ?? authToken;
        if (verifiedToken != null && verifiedToken.isNotEmpty) {
          await GestionToken.saveToken(verifiedToken.toString());
        }

        return {
          'ok': true,
          'message': data?['message'] ?? 'Code de vérification validé.',
          'token': verifiedToken,
          'user': data?['data'] ?? data,
        };
      }

      return {
        'ok': false,
        'message':
            data?['message'] ??
            data?['error'] ??
            'Code de vérification invalide.',
        'token': resultToken ?? authToken,
      };
    } catch (e) {
      return {
        'ok': false,
        'message': 'Erreur inattendue lors de la validation du code 2FA.',
        'token': authToken,
      };
    }
  }

  static Future<Usr?> updateProfile({required String nomUsr}) async {
    final token = await GestionToken.getToken();
    if (token == null || token.isEmpty) {
      return null;
    }

    try {
      final response = await http.put(
        Uri.parse('${AppConfig.apiBaseUrl}/mobile/me'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'nom': nomUsr}),
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        debugPrint(
          'Échec de updateProfile (${response.statusCode}): ${response.body}',
        );
        return null;
      }

      if (response.body.isNotEmpty) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map) {
          final data = Map<String, dynamic>.from(decoded);
          final profile = data['utilisateur'] ?? data['user'] ?? data['data'];
          if (profile is Map) {
            return Usr.fromJson(Map<String, dynamic>.from(profile));
          }
          if (data.containsKey('nom') || data.containsKey('name')) {
            return Usr.fromJson(data);
          }
        }
      }

      return rechercheInfoUsr();
    } catch (e) {
      debugPrint('Erreur updateProfile: $e');
      return null;
    }
  }
}
