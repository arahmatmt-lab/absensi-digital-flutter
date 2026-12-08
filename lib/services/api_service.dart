import 'dart:convert';
import 'package:http/http.dart' as http;

/// Koneksi ke Google Apps Script (backend yang sama dengan versi web).
/// Ganti URL ini jika kamu deploy ulang Apps Script.
const String kApiUrl =
    'https://script.google.com/macros/s/AKfycbyXASGZIG-gtZn0EG3RLTKmxGXUchOcfqx72fszD3NAbOqiEI9srMs4WtayFLPZ7yPt/exec';

class ApiService {
  static const _timeout = Duration(seconds: 30);
  static const Map<String, dynamic> _netError = {
    'success': false,
    'message': 'Tidak bisa menghubungi server. Cek koneksi internet.',
  };

  static Future<Map<String, dynamic>> get(Map<String, String> params) async {
    try {
      final uri = Uri.parse(kApiUrl).replace(queryParameters: params);
      final res = await http.get(uri).timeout(_timeout);
      return _decode(res);
    } catch (_) {
      return Map<String, dynamic>.from(_netError);
    }
  }

  static Future<Map<String, dynamic>> post(Map<String, dynamic> body) async {
    final client = http.Client();
    try {
      // Apps Script membalas POST dengan redirect (302) ke URL hasil.
      // Redirect diikuti manual dengan GET.
      final req = http.Request('POST', Uri.parse(kApiUrl))
        ..followRedirects = false
        ..headers['Content-Type'] = 'text/plain;charset=utf-8'
        ..body = jsonEncode(body);
      final streamed = await client.send(req).timeout(_timeout);
      var res = await http.Response.fromStream(streamed);

      var hops = 0;
      while ({301, 302, 303, 307, 308}.contains(res.statusCode) && hops < 5) {
        final loc = res.headers['location'];
        if (loc == null) break;
        res = await http.get(Uri.parse(loc)).timeout(_timeout);
        hops++;
      }
      return _decode(res);
    } catch (_) {
      return Map<String, dynamic>.from(_netError);
    } finally {
      client.close();
    }
  }

  static Map<String, dynamic> _decode(http.Response res) {
    try {
      final data = jsonDecode(utf8.decode(res.bodyBytes));
      if (data is Map<String, dynamic>) return data;
    } catch (_) {}
    return Map<String, dynamic>.from(_netError);
  }
}
