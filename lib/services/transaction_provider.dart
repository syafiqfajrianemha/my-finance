import 'package:flutter/foundation.dart' hide Category;
import '../models/transaction.dart';
import '../models/category.dart';
import '../models/saving_goal.dart';
import 'database_service.dart';

/// Provider untuk mengelola state (data) transaksi yang dipakai
/// bersama oleh banyak halaman/widget.
///
/// Kerangka provider SUDAH LENGKAP. Fungsi [totalSaldo] sengaja
/// dikosongkan sebagai LATIHAN Bab 3 (Dart Fundamental — Collection
/// & Higher-Order Function): gunakan .where() dan .fold().
class TransactionProvider with ChangeNotifier {
  final List<Transaction> _transactions = [];
  final List<Category> _categories = [];
  final List<SavingGoal> _savingGoals = [];

  List<Transaction> get transactions => List.unmodifiable(_transactions);
  List<Category> get categories => List.unmodifiable(_categories);
  List<SavingGoal> get savingGoals => List.unmodifiable(_savingGoals);

  /// Memuat seluruh data transaksi & kategori dari database.
  /// Panggil fungsi ini sekali saat aplikasi pertama dibuka.
  Future<void> loadInitialData() async {
    final trxData = await DatabaseService.instance.getAllTransactions();
    final catData = await DatabaseService.instance.getAllCategories();
    final goalsData = await DatabaseService.instance.getAllSavingGoals();

    _transactions.clear();
    _transactions.addAll(trxData);

    _categories.clear();
    _categories.addAll(catData);

    _savingGoals.clear();
    _savingGoals.addAll(goalsData);

    notifyListeners();
  }

  Future<void> addTransaction(Transaction transaction) async {
    final id = await DatabaseService.instance.insertTransaction(transaction);
    _transactions.add(transaction.copyWith(id: id));
    notifyListeners();
  }

  Future<void> removeTransaction(int id) async {
    await DatabaseService.instance.deleteTransaction(id);
    _transactions.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  Future<void> editTransaction(Transaction transaction) async {
    await DatabaseService.instance.updateTransaction(transaction);
    final index = _transactions.indexWhere((t) => t.id == transaction.id);
    if (index != -1) {
      _transactions[index] = transaction;
      notifyListeners();
    }
  }

  Future<void> addSavingGoal(SavingGoal goal) async {
    final id = await DatabaseService.instance.insertSavingGoal(goal);
    _savingGoals.insert(0, goal.copyWith(id: id));
    notifyListeners();
  }

  Future<void> editSavingGoal(SavingGoal goal) async {
    await DatabaseService.instance.updateSavingGoal(goal);
    final index = _savingGoals.indexWhere((g) => g.id == goal.id);
    if (index != -1) {
      _savingGoals[index] = goal;
      notifyListeners();
    }
  }

  Future<void> removeSavingGoal(int id) async {
    await DatabaseService.instance.deleteSavingGoal(id);
    _savingGoals.removeWhere((g) => g.id == id);
    notifyListeners();
  }

  Category? findCategoryById(int id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  // ============================================================
  // TODO (Latihan Bab 3 - Collection & Higher-Order Function):
  // Lengkapi getter totalSaldo di bawah ini.
  //
  // Rumus: totalSaldo = total semua transaksi INCOME
  //                    - total semua transaksi EXPENSE
  //
  // Petunjuk:
  //   1. Gunakan .where() untuk menyaring transaksi bertipe income
  //      dan menyaring transaksi bertipe expense secara terpisah
  //   2. Gunakan .fold() pada masing-masing hasil untuk menjumlahkan
  //      field 'jumlah'-nya
  //   3. Kembalikan (total income - total expense)
  //
  // Fungsi ini akan diuji lewat unit test di test/balance_test.dart —
  // jalankan `flutter test` untuk memeriksa apakah implementasimu benar.
  // ============================================================
  double get totalSaldo {
    final income = _transactions
        .where((t) => t.tipe == TransactionType.income)
        .fold(0.0, (a, b) => a + b.jumlah);
    final expense = _transactions
        .where((t) => t.tipe == TransactionType.expense)
        .fold(0.0, (a, b) => a + b.jumlah);
    return income - expense;
  }

  /// Total pengeluaran per kategori — berguna untuk grafik ringkasan (Bab 5).
  /// SUDAH LENGKAP sebagai contoh tambahan penggunaan .where() dan .fold().
  Map<int, double> get totalPengeluaranPerKategori {
    final Map<int, double> hasil = {};
    final pengeluaran = _transactions.where(
      (t) => t.tipe == TransactionType.expense,
    );
    for (final trx in pengeluaran) {
      hasil[trx.categoryId] = (hasil[trx.categoryId] ?? 0) + trx.jumlah;
    }
    return hasil;
  }
}
