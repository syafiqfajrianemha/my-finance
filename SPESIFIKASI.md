## User Story

- Sebagai pengguna, saya ingin melihat daftar transaksi saya di halaman utama.
- Sebagai pengguna, saya ingin menambah transaksi baru (income/expense) dengan kategori, jumlah, dan tanggal.
- Sebagai pengguna, saya ingin melihat ringkasan saldo dan grafik pengeluaran per kategori.
- Sebagai pengguna, saya ingin melihat nilai tukar mata uang asing terkini (dari API publik).
- Sebagai pengguna, saya ingin data saya tersimpan otomatis meskipun aplikasi ditutup (lokal), dan bisa di-backup ke cloud.

## Work Breakdown

- Buat model Transaction & Category
- Buat DatabaseService untuk CRUD SQLite
- Buat HomeScreen menampilkan daftar transaksi
- Buat AddTransactionScreen dengan form input
- Buat SummaryScreen dengan grafik
- Buat CurrencyApiService untuk ambil data kurs
- Buat CloudSyncService untuk backup ke Firestore
- Tulis unit test untuk kalkulasi saldo
