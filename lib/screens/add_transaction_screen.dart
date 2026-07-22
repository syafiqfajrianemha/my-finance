import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../services/transaction_provider.dart';

/// Halaman untuk menambah transaksi baru.
/// Form input SUDAH LENGKAP. Fungsi [_simpanTransaksi] sengaja
/// dikosongkan sebagai LATIHAN Bab 4 & 6: menghubungkan form ke
/// Provider, lalu Provider menyimpan ke database.
class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _jumlahController = TextEditingController();
  final _catatanController = TextEditingController();

  TransactionType _tipeTerpilih = TransactionType.expense;
  int? _categoryIdTerpilih;
  DateTime _tanggalTerpilih = DateTime.now();

  @override
  void dispose() {
    _jumlahController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Transaksi')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Pilihan tipe: income / expense
              SegmentedButton<TransactionType>(
                segments: const [
                  ButtonSegment(
                    value: TransactionType.income,
                    label: Text('Pemasukan'),
                    icon: Icon(Icons.arrow_upward),
                  ),
                  ButtonSegment(
                    value: TransactionType.expense,
                    label: Text('Pengeluaran'),
                    icon: Icon(Icons.arrow_downward),
                  ),
                ],
                selected: {_tipeTerpilih},
                onSelectionChanged: (selection) {
                  setState(() => _tipeTerpilih = selection.first);
                },
              ),
              const SizedBox(height: 16),

              // Input jumlah
              TextFormField(
                controller: _jumlahController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Jumlah (Rp)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Jumlah wajib diisi';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Masukkan angka yang valid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Pilihan kategori
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                ),
                initialValue: _categoryIdTerpilih,
                items: provider.categories.map((kategori) {
                  return DropdownMenuItem(
                    value: kategori.id,
                    child: Text(kategori.nama),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _categoryIdTerpilih = value);
                },
                validator: (value) => value == null ? 'Pilih kategori' : null,
              ),
              const SizedBox(height: 16),

              // Pilihan tanggal
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Tanggal'),
                subtitle: Text(
                  '${_tanggalTerpilih.day}/${_tanggalTerpilih.month}/${_tanggalTerpilih.year}',
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final dipilih = await showDatePicker(
                    context: context,
                    initialDate: _tanggalTerpilih,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (dipilih != null) {
                    setState(() => _tanggalTerpilih = dipilih);
                  }
                },
              ),
              const SizedBox(height: 16),

              // Input catatan (opsional)
              TextFormField(
                controller: _catatanController,
                decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _simpanTransaksi,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Simpan Transaksi'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // TODO (Latihan Bab 4 & 6): Lengkapi fungsi _simpanTransaksi().
  //
  // Langkah yang perlu dilakukan:
  //   1. Validasi form dengan _formKey.currentState!.validate()
  //      Jika tidak valid, hentikan proses (return).
  //   2. Buat objek Transaction baru dari nilai-nilai form:
  //      - jumlah: parse dari _jumlahController.text (pakai double.parse)
  //      - categoryId: dari _categoryIdTerpilih
  //      - tipe: dari _tipeTerpilih
  //      - tanggal: dari _tanggalTerpilih
  //      - catatan: dari _catatanController.text
  //   3. Panggil context.read<TransactionProvider>().addTransaction(...)
  //      dengan objek Transaction yang baru dibuat (gunakan await)
  //   4. Setelah berhasil, tutup halaman ini dengan Navigator.pop(context)
  //
  // Ingat: addTransaction() sudah lengkap di TransactionProvider,
  // tapi dia memanggil DatabaseService.insertTransaction() yang
  // MASIH TODO — jadi pastikan Bab 6 sudah dikerjakan lebih dulu.
  // ============================================================
  Future<void> _simpanTransaksi() async {
    if (!_formKey.currentState!.validate()) return;

    final transaksiBaru = Transaction(
      jumlah: double.parse(_jumlahController.text),
      categoryId: _categoryIdTerpilih!,
      tipe: _tipeTerpilih,
      tanggal: _tanggalTerpilih,
      catatan: _catatanController.text,
    );

    await context.read<TransactionProvider>().addTransaction(transaksiBaru);

    if (mounted) {
      Navigator.pop(context);
    }
  }
}
