import 'dart:convert';
import 'dart:io';

import '../application/auth_repository.dart';
import '../application/product_repository.dart';
import 'api_config.dart';

class ApiAdminCatalogRepository implements AdminCatalogRepository {
  ApiAdminCatalogRepository(this._auth, {String? baseUrl})
    : _baseUrl = normalizeApiBaseUrl(baseUrl ?? apiBaseUrl);

  final AuthRepository _auth;
  final String _baseUrl;

  @override
  Future<void> updateProduct({
    required int id,
    required String name,
    required String description,
    required double price,
    int? categoryId,
    String? image,
  }) async {
    final token = _auth.getAuthToken();
    if (token == null)
      throw const HttpException('Inicia sesión como administrador.');
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    try {
      final request = await client.putUrl(
        Uri.parse('$_baseUrl/api/products/$id'),
      );
      request.headers.contentType = ContentType.json;
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      request.write(
        jsonEncode({
          'name': name,
          'description': description,
          'price': price,
          'categoryId': categoryId,
          'image': image,
        }),
      );
      final response = await request.close().timeout(
        const Duration(seconds: 25),
      );
      final body = await response.transform(utf8.decoder).join();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        try {
          final problem = jsonDecode(body) as Map<String, dynamic>;
          throw HttpException(
            problem['detail'] as String? ??
                problem['title'] as String? ??
                'No se pudo actualizar el producto.',
          );
        } on FormatException {
          throw HttpException(
            'No se pudo actualizar el producto (${response.statusCode}).',
          );
        }
      }
    } finally {
      client.close(force: true);
    }
  }
}
