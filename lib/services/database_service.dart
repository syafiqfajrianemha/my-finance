import 'package:sqflite/sqflite.dart' hide Transaction;
import 'package:path/path.dart';
import '../models/transaction.dart';
import '../models/category.dart';
import '../models/saving_goal.dart';

/// Service untuk mengelola akses database SQLite lokal.
///
/// Setup database (buka koneksi, buat tabel) SUDAH LENGKAP.
/// Fungsi CRUD (Create, Read, Update, Delete) sengaja dikosongkan
/// sebagai LATIHAN Bab 6 — ini bukti kompetensi wajib untuk
/// Unit "Menerapkan Akses Basis Data" (J.620100.021.02).
class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('myfinance.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        icon TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        jumlah REAL NOT NULL,
        category_id INTEGER NOT NULL,
        tipe TEXT NOT NULL,
        tanggal TEXT NOT NULL,
        catatan TEXT,
        FOREIGN KEY (category_id) REFERENCES categories (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE saving_goals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_tujuan TEXT NOT NULL,
        target_nominal REAL NOT NULL,
        terkumpul REAL NOT NULL,
        deadline TEXT
      )
    ''');

    // Isi kategori default agar aplikasi tidak kosong saat pertama dibuka
    final batch = db.batch();
    for (final kategori in daftarKategoriDefault()) {
      batch.insert('categories', kategori.toJson()..remove('id'));
    }
    await batch.commit(noResult: true);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS saving_goals (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          nama_tujuan TEXT NOT NULL,
          target_nominal REAL NOT NULL,
          terkumpul REAL NOT NULL,
          deadline TEXT
        )
      ''');
    }
  }

  // ============================================================
  // TODO (Latihan Bab 6 - Akses Basis Data): Lengkapi 4 fungsi CRUD
  // di bawah ini. Contoh pola query sudah ada di modul Bab 6.
  //
  // Ingat selalu gunakan parameterized query (where + whereArgs),
  // JANGAN menyisipkan variabel langsung ke string SQL — ini rawan
  // SQL Injection dan akan ditanyakan asesor saat wawancara.
  // ============================================================

  /// CREATE — menambah satu transaksi baru ke database.
  /// Harus mengembalikan id baru yang otomatis dibuat SQLite.
  Future<int> insertTransaction(Transaction transaction) async {
    final db = await instance.database;
    final map = transaction.toJson()..remove('id');
    return await db.insert("transactions", map);
  }

  /// READ — mengambil seluruh transaksi, diurutkan dari yang terbaru.
  Future<List<Transaction>> getAllTransactions() async {
    final db = await instance.database;
    final result = await db.query('transactions', orderBy: 'tanggal DESC');
    return result.map((json) => Transaction.fromJson(json)).toList();
  }

  /// UPDATE — memperbarui data transaksi yang sudah ada (berdasarkan id).
  Future<int> updateTransaction(Transaction transaction) async {
    final db = await instance.database;
    return await db.update(
      'transactions',
      transaction.toJson(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  /// DELETE — menghapus satu transaksi berdasarkan id.
  Future<int> deleteTransaction(int id) async {
    final db = await instance.database;
    return await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  // ------------------------------------------------------------
  // CRUD Saving Goal
  // ------------------------------------------------------------

  Future<int> insertSavingGoal(SavingGoal goal) async {
    final db = await instance.database;
    final map = goal.toJson()..remove('id');
    return await db.insert('saving_goals', map);
  }

  Future<List<SavingGoal>> getAllSavingGoals() async {
    final db = await instance.database;
    final result = await db.query('saving_goals', orderBy: 'id DESC');
    return result.map((json) => SavingGoal.fromJson(json)).toList();
  }

  Future<int> updateSavingGoal(SavingGoal goal) async {
    final db = await instance.database;
    return await db.update(
      'saving_goals',
      goal.toJson(),
      where: 'id = ?',
      whereArgs: [goal.id],
    );
  }

  Future<int> deleteSavingGoal(int id) async {
    final db = await instance.database;
    return await db.delete('saving_goals', where: 'id = ?', whereArgs: [id]);
  }

  // ------------------------------------------------------------
  // Fungsi kategori (SUDAH LENGKAP, tidak perlu diubah)
  // ------------------------------------------------------------

  Future<List<Category>> getAllCategories() async {
    final db = await instance.database;
    final result = await db.query('categories', orderBy: 'nama ASC');
    return result.map((json) => Category.fromJson(json)).toList();
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
