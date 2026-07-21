/// Model data untuk kategori transaksi (misal: Makanan, Transport, Gaji).
///
/// Class ini adalah CONTOH LENGKAP — pelajari pola `fromJson`/`toJson`
/// di sini sebelum mengerjakan model [Transaction] yang perlu dilengkapi.
class Category {
  final int? id;
  final String nama;
  final String icon; // nama icon, misal: "restaurant", "directions_car"

  Category({
    this.id,
    required this.nama,
    required this.icon,
  });

  /// Mengubah data dari database (Map) menjadi objek Category.
  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as int?,
      nama: json['nama'] as String,
      icon: json['icon'] as String,
    );
  }

  /// Mengubah objek Category menjadi Map, siap disimpan ke database.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'icon': icon,
    };
  }

  @override
  String toString() => 'Category(id: $id, nama: $nama, icon: $icon)';
}

/// Daftar kategori bawaan (default) yang akan dimasukkan saat database
/// pertama kali dibuat. Silakan tambah/ubah sesuai kebutuhan.
List<Category> daftarKategoriDefault() {
  return [
    Category(nama: 'Gaji', icon: 'work'),
    Category(nama: 'Makanan', icon: 'restaurant'),
    Category(nama: 'Transport', icon: 'directions_car'),
    Category(nama: 'Hiburan', icon: 'movie'),
    Category(nama: 'Tagihan', icon: 'receipt_long'),
    Category(nama: 'Lainnya', icon: 'category'),
  ];
}
