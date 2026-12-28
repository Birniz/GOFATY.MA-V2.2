import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';

class GofatyApiException implements Exception {
  const GofatyApiException(this.message, [this.statusCode]);
  final String message;
  final int? statusCode;
  @override
  String toString() => message;
}

class GofatyApi {
  GofatyApi({HttpClient? client}) : _client = client ?? HttpClient();
  final HttpClient _client;
  static const baseUrl = String.fromEnvironment(
    'GOFATY_API_BASE_URL', defaultValue: '');

  Uri _uri(String path) {
    if (baseUrl.isEmpty) {
      throw const GofatyApiException(
        'Adresse API non configurée. Définissez GOFATY_API_BASE_URL pour votre environnement.');
    }
    return Uri.parse(baseUrl).resolve(path);
  }

  Future<dynamic> get(String path) async {
    try {
      final request = await _client.getUrl(_uri(path));
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final response = await request.close().timeout(const Duration(seconds: 20));
      final body = await utf8.decoder.bind(response).join();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw GofatyApiException('Erreur serveur: ${response.statusCode}',
          response.statusCode);
      }
      return jsonDecode(body);
    } on SocketException {
      throw const GofatyApiException('Serveur inaccessible. Vérifiez votre connexion.');
    } on HttpException {
      throw const GofatyApiException('Connexion interrompue. Réessayez.');
    } on FormatException {
      throw const GofatyApiException('Réponse serveur invalide.');
    } catch (e) {
      if (e is GofatyApiException) rethrow;
      debugPrint('Gofaty API error: $e');
      throw const GofatyApiException('Une erreur est survenue. Réessayez.');
    }
  }

  Future<List<Map<String, dynamic>>> list(String path) async {
    final data = await get(path);
    if (data is! List) throw const GofatyApiException('Format de données invalide.');
    return data.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<List<Map<String, dynamic>>> products() => list('api/products');
  Future<List<Map<String, dynamic>>> categories() => list('api/categories');
  Future<List<Map<String, dynamic>>> zones() => list('api/zones');
  Future<Map<String, dynamic>> adminSummary() async {
    final d = await get('api/admin/summary');
    if (d is! Map) throw const GofatyApiException('Résumé administrateur invalide.');
    return Map<String, dynamic>.from(d);
  }
  Future<List<Map<String, dynamic>>> adminOrders() => list('api/admin/orders');
}
