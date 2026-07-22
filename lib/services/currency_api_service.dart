import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/currency_rate.dart';

class CurrencyApiService {
  static const String _baseUrl = 'https://open.er-api.com/v6/latest';

  Future<CurrencyRate> getRates(String baseCurrency) async {
    final url = Uri.parse('$_baseUrl/$baseCurrency');
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);
        return CurrencyRate.fromJson(jsonData);
      } else {
        throw Exception('Gagal mengambil data kurs: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan koneksi: $e');
    }
  }

  Future<CurrencyRate?> getRatesSafely(String baseCurrency) async {
    try {
      return await getRates(baseCurrency);
    } on http.ClientException {
      return null;
    } on Exception {
      return null;
    }
  }
}
