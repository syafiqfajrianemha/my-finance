/// Jenis transaksi: pemasukan atau pengeluaran.
enum TransactionType {
  income(label: 'Pemasukan', isPositive: true),
  expense(label: 'Pengeluaran', isPositive: false);

  final String label;
  final bool isPositive;
  const TransactionType({required this.label, required this.isPositive});
}

/// Model data untuk satu transaksi keuangan.
///
/// Pola `fromJson`/`toJson` sudah dicontohkan lengkap (lihat [Category]
/// untuk referensi). Bagian [copyWith] sengaja dikosongkan — ini LATIHAN
/// Bab 4 (OOP): lengkapi sendiri method-nya.
class Transaction {
  final int? id;
  final double jumlah;
  final int categoryId;
  final TransactionType tipe;
  final DateTime tanggal;
  final String? catatan;

  Transaction({
    this.id,
    required this.jumlah,
    required this.categoryId,
    required this.tipe,
    required this.tanggal,
    this.catatan,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as int?,
      jumlah: (json['jumlah'] as num).toDouble(),
      categoryId: json['category_id'] as int,
      tipe: json['tipe'] == 'income'
          ? TransactionType.income
          : TransactionType.expense,
      tanggal: DateTime.parse(json['tanggal'] as String),
      catatan: json['catatan'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'jumlah': jumlah,
      'category_id': categoryId,
      'tipe': tipe == TransactionType.income ? 'income' : 'expense',
      'tanggal': tanggal.toIso8601String(),
      'catatan': catatan,
    };
  }

  // ============================================================
  // TODO (Latihan Bab 4 - OOP): Lengkapi method copyWith() di bawah ini.
  //
  // Tujuan: membuat SALINAN objek Transaction dengan sebagian field
  // diubah, tanpa perlu menulis ulang seluruh field satu per satu.
  // Ini sangat berguna nanti saat fitur EDIT transaksi (Bab 6) dan
  // saat insert ke database (id baru didapat SETELAH insert berhasil).
  //
  // Contoh pemakaian yang seharusnya bisa jalan setelah kamu lengkapi:
  //   final transaksiBaru = transaksiLama.copyWith(id: 5);
  //
  // Petunjuk: setiap parameter bersifat opsional (pakai '?'), dan jika
  // tidak diisi maka nilai lama tetap dipakai (gunakan operator '??').
  // ============================================================
  Transaction copyWith({
    int? id,
    double? jumlah,
    int? categoryId,
    TransactionType? tipe,
    DateTime? tanggal,
    String? catatan,
  }) {
    return Transaction(
      id: id ?? this.id,
      jumlah: jumlah ?? this.jumlah,
      categoryId: categoryId ?? this.categoryId,
      tipe: tipe ?? this.tipe,
      tanggal: tanggal ?? this.tanggal,
      catatan: catatan ?? this.catatan,
    );
  }

  @override
  String toString() =>
      'Transaction(id: $id, jumlah: $jumlah, tipe: ${tipe.label}, tanggal: $tanggal)';
}
