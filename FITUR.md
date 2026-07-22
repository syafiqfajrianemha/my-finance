BAB 7 — MENGIMPLEMENTASIKAN MOBILE WEB SERVICE

7.1 Konsep

Web service memungkinkan aplikasi mobile mengambil atau mengirim data dari/ke server melalui
internet, biasanya dalam format REST API dengan pertukaran data JSON. Di Flutter, package paling umum
untuk ini adalah `http`.

7.2 Praktik: Mengambil Data Kurs Mata Uang

Kita akan menggunakan API publik gratis exchangerate-api untuk fitur "lihat kurs mata uang asing" di
MyFinance.

Model Response
// lib/models/currency_rate.dart
class CurrencyRate {
final String baseCurrency;
final Map<String, double> rates;
CurrencyRate({required this.baseCurrency, required this.rates});
factory CurrencyRate.fromJson(Map<String, dynamic> json) {
final ratesMap = json['rates'] as Map<String, dynamic>;
return CurrencyRate(
baseCurrency: json['base_code'],
rates: ratesMap.map((key, value) => MapEntry(key, (value as num).toDouble())),
);
}
}

Service Pemanggilan API
// lib/services/currency_api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/currency_rate.dart';
class CurrencyApiService {
static const String \_baseUrl = 'https://open.er-api.com/v6/latest';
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
}

Penjelasan alur: 61. Uri.parse() — membentuk alamat lengkap yang akan dipanggil 62. http.get() — mengirim permintaan (request) ke server, hasilnya berupa
Future<Response> 63. response.statusCode — kode status HTTP (200 berarti berhasil, 404/500 berarti ada
masalah) 64. jsonDecode() — mengubah teks JSON mentah menjadi Map yang bisa diproses Dart 65. CurrencyRate.fromJson() — mengubah Map menjadi objek yang mudah dipakai di aplikasi

7.3 Menampilkan Data di UI dengan FutureBuilder

FutureBuilder adalah widget khusus untuk menampilkan data yang datangnya asynchronous (butuh
waktu, misalnya dari internet). Widget ini otomatis menampilkan UI berbeda tergantung status: sedang
memuat, berhasil, atau gagal.

class CurrencyScreen extends StatelessWidget {
const CurrencyScreen({super.key});
@override
Widget build(BuildContext context) {

final service = CurrencyApiService();
return Scaffold(
appBar: AppBar(title: const Text('Kurs Mata Uang')),
body: FutureBuilder<CurrencyRate>(
future: service.getRates('IDR'),
builder: (context, snapshot) {
if (snapshot.connectionState == ConnectionState.waiting) {
return const Center(child: CircularProgressIndicator());
} else if (snapshot.hasError) {
return Center(child: Text('Error: ${snapshot.error}'));
} else if (snapshot.hasData) {
final rates = snapshot.data!.rates;
return ListView(
children: [
ListTile(title: const Text('USD'), trailing: Text('${rates['USD']}')),
ListTile(title: const Text('EUR'), trailing: Text('${rates['EUR']}')),
ListTile(title: const Text('JPY'), trailing: Text('${rates['JPY']}')),
],
);
}
return const SizedBox();
},
),
);
}
}

Penjelasan status `snapshot`:
Kondisi Artinya
connectionState ==
ConnectionState.waiting

Data masih dimuat, tampilkan loading indicator
snapshot.hasError Terjadi error, tampilkan pesan kesalahan
snapshot.hasData Data berhasil didapat, tampilkan isinya

7.4 Error Handling & Kondisi Jaringan

Aplikasi yang baik harus tangguh terhadap kegagalan jaringan — tidak boleh crash hanya karena tidak
ada koneksi internet.

Future<CurrencyRate?> getRatesSafely(String baseCurrency) async {
try {

return await getRates(baseCurrency);
} on http.ClientException {
print('Tidak ada koneksi internet');
return null;
} on Exception catch (e) {
print('Error lain: $e');
return null;
}
}

try-catch memungkinkan program menangkap error yang terjadi tanpa membuat aplikasi berhenti
mendadak (crash), lalu memberikan respons yang lebih baik ke pengguna (misalnya pesan "Periksa
koneksi internet Anda").

Latihan Praktik Bab 7: 66. Buat CurrencyApiService dan model CurrencyRate seperti contoh 67. Buat CurrencyScreen menggunakan FutureBuilder 68. Uji coba dengan mematikan WiFi/data seluler — pastikan aplikasi menampilkan pesan error
yang informatif, bukan crash 69. Diskusi: "Apa yang terjadi pada tampilan jika kita tidak menangani kondisi
snapshot.hasError?"
