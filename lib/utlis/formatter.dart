import 'package:intl/intl.dart';

/// Kumpulan fungsi bantu untuk memformat data agar mudah dibaca pengguna.
/// File ini SUDAH LENGKAP — pelajari sebagai contoh pemakaian package `intl`.

/// Mengubah angka menjadi format Rupiah, contoh: 50000 -> "Rp 50.000"
String formatRupiah(double angka) {
  final formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  return formatter.format(angka);
}

/// Mengubah DateTime menjadi format tanggal Indonesia,
/// contoh: 2026-07-20 -> "20 Juli 2026"
String formatTanggal(DateTime tanggal) {
  return DateFormat('dd MMMM yyyy', 'id_ID').format(tanggal);
}

/// Mengubah DateTime menjadi format tanggal pendek,
/// contoh: 2026-07-20 -> "20/07/2026"
String formatTanggalPendek(DateTime tanggal) {
  return DateFormat('dd/MM/yyyy').format(tanggal);
}
