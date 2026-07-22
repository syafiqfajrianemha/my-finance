import 'package:flutter/material.dart';
import 'package:my_finance/utlis/formatter.dart';
import '../models/transaction.dart';
import '../models/category.dart';

/// Widget reusable untuk menampilkan satu baris transaksi di dalam list.
/// SUDAH LENGKAP — pelajari sebagai contoh membuat custom widget (Bab 5).
class TransactionTile extends StatelessWidget {
  final Transaction transaction;
  final Category? category;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.category,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.tipe == TransactionType.income;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: isIncome
            ? Colors.green.withValues(alpha: 0.15)
            : Colors.red.withValues(alpha: 0.15),
        child: Icon(
          isIncome ? Icons.arrow_upward : Icons.arrow_downward,
          color: isIncome ? Colors.green : Colors.red,
        ),
      ),
      title: Text(category?.nama ?? 'Tanpa Kategori'),
      subtitle: Text(
        transaction.catatan?.isNotEmpty == true
            ? '${formatTanggalPendek(transaction.tanggal)} • ${transaction.catatan}'
            : formatTanggalPendek(transaction.tanggal),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${isIncome ? '+' : '-'} ${formatRupiah(transaction.jumlah)}',
            style: TextStyle(
              color: isIncome ? Colors.green : Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (onDelete != null)
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 20),
              onPressed: onDelete,
            ),
        ],
      ),
      onTap: onTap,
    );
  }
}
