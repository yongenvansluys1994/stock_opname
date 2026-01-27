import 'dart:convert';
import 'package:http/http.dart' as http;

/// Simple client for licensing endpoints.
/// Uses Laravel License API (self-hosted)
class LicenseApiClient {
  // Use Laravel license server (self-hosted)
  final String baseUrl;
  final http.Client _http;

  LicenseApiClient({String? baseUrl, http.Client? httpClient})
    : baseUrl =
          baseUrl ??
          'https://stokopname.yb-backend.my.id/api/license', // Laravel API
      _http = httpClient ?? http.Client();

  Future<Map<String, dynamic>> fetchJwks() async {
    final res = await _http.get(Uri.parse('$baseUrl/jwks.json'));
    _ensureOk(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<String> activate({
    required String licenseKey,
    required String deviceId,
    String? accountId,
  }) async {
    final res = await _http.post(
      Uri.parse('$baseUrl/activate'), // Laravel route: /api/license/activate
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'licenseKey': licenseKey,
        'deviceId': deviceId,
        if (accountId != null) 'accountId': accountId,
      }),
    );
    _ensureOk(res);
    final map = jsonDecode(res.body) as Map<String, dynamic>;
    return map['token'] as String;
  }

  Future<String> refresh({required String bearerToken}) async {
    final res = await _http.post(
      Uri.parse('$baseUrl/refresh'), // Laravel route: /api/license/refresh
      headers: {
        'Authorization': 'Bearer $bearerToken',
        'Content-Type': 'application/json',
      },
    );
    _ensureOk(res);
    final map = jsonDecode(res.body) as Map<String, dynamic>;
    return map['token'] as String;
  }

  Future<void> deactivate({required String bearerToken}) async {
    final res = await _http.post(
      Uri.parse(
        '$baseUrl/deactivate',
      ), // Laravel route: /api/license/deactivate
      headers: {
        'Authorization': 'Bearer $bearerToken',
        'Content-Type': 'application/json',
      },
    );
    _ensureOk(res);
  }

  Future<String> trial({required String deviceId, int? durationDays}) async {
    final res = await _http.post(
      Uri.parse('$baseUrl/trial'), // Laravel route: /api/license/trial
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'deviceId': deviceId,
        if (durationDays != null) 'durationDays': durationDays,
      }),
    );
    _ensureOk(res);
    final map = jsonDecode(res.body) as Map<String, dynamic>;
    return map['token'] as String;
  }

  void _ensureOk(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('HTTP ${res.statusCode}: ${res.body}');
    }
  }
}
