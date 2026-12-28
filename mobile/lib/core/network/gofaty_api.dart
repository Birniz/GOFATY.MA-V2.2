import 'dart:convert';
import 'dart:io';

import '../config/app_config.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
  @override
  String toString() => message;
}

class GofatyApi {
  GofatyApi({HttpClient? client}) : _client = client ?? HttpClient();

  final HttpClient _client;

  Uri _uri(String path) => Uri.parse(AppConfig.apiBaseUrl).resolve(path);

  Future<dynamic> getJson(String path) async {
    final request = await _client.getUrl(_uri(path));
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    final response = await request.close().timeout(const Duration(seconds: 25));
    final body = await utf8.decoder.bind(response).join();
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(_messageFrom(body, response.statusCode),
          statusCode: response.statusCode);
    }
    try {
      return jsonDecode(body);
    } on FormatException {
      throw const ApiException('Le serveur a renvoyé une réponse illisible.');
    }
  }

  String _messageFrom(String body, int status) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return (decoded['detail'] ?? decoded['message'] ?? 'Erreur serveur')
            .toString();
      }
    } catch (_) {
      // Use the generic localized error below.
    }
    return 'Erreur de connexion ($status). Réessayez.';
  }

  Future<List<Map<String, dynamic>>> getList(String path) async {
    final data = await getJson(path);
    if (data is! List) {
      throw const ApiException('Format de données inattendu.');
    }
    return data.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<List<GofatyProduct>> products() async =>
      (await getList('api/products')).map(GofatyProduct.fromJson).toList();

  Future<List<GofatyCategory>> categories() async =>
      (await getList('api/categories')).map(GofatyCategory.fromJson).toList();

  Future<List<GofatyZone>> zones() async =>
      (await getList('api/zones')).map(GofatyZone.fromJson).toList();

  Future<Map<String, dynamic>> adminSummary() async {
    final data = await getJson('api/admin/summary');
    if (data is! Map) throw const ApiException('Résumé admin invalide.');
    return Map<String, dynamic>.from(data);
  }

  Future<List<Map<String, dynamic>>> adminOrders() =>
      getList('api/admin/orders');
}

class GofatyProduct {
  const GofatyProduct({
    required this.id,
    required this.name,
    required this.price,
    this.category,
    this.imageUrl,
    this.description,
  });

  final int id;
  final String name;
  final double price;
  final String? category;
  final String? imageUrl;
  final String? description;

  factory GofatyProduct.fromJson(Map<String, dynamic> json) => GofatyProduct(
        id: _asInt(json['id']),
        name: (json['name'] ?? 'Produit Gofaty').toString(),
        price: _asDouble(json['price']),
        category: json['category']?.toString(),
        imageUrl: (json['image_url'] ?? '').toString().isEmpty
            ? null
            : json['image_url'].toString(),
        description: json['sub']?.toString(),
      );
}

class GofatyCategory {
  const GofatyCategory(this.name, {this.imageUrl});
  final String name;
  final String? imageUrl;

  factory GofatyCategory.fromJson(Map<String, dynamic> json) =>
      GofatyCategory(
        (json['name'] ?? '').toString(),
        imageUrl: json['image_url']?.toString(),
      );
}

class GofatyZone {
  const GofatyZone({
    required this.id,
    required this.name,
    required this.deliveryFee,
    required this.minimumOrder,
  });

  final int id;
  final String name;
  final double deliveryFee;
  final double minimumOrder;

  factory GofatyZone.fromJson(Map<String, dynamic> json) => GofatyZone(
        id: _asInt(json['id']),
        name: (json['name'] ?? '').toString(),
        deliveryFee: _asDouble(json['delivery_fee']),
        minimumOrder: _asDouble(json['min_order']),
      );
}

int _asInt(dynamic value) => value is int ? value : int.tryParse('$value') ?? 0;
double _asDouble(dynamic value) =>
    value is num ? value.toDouble() : double.tryParse('$value') ?? 0;
