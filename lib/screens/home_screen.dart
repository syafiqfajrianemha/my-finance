import 'package:flutter/material.dart';
import 'package:my_finance/screens/add_transaction_screen.dart';
import 'package:my_finance/screens/saving_goal_screen.dart';
import 'package:my_finance/screens/currency_screen.dart';
import 'package:my_finance/services/transaction_provider.dart';
import 'package:my_finance/utlis/formatter.dart';
import 'package:my_finance/widgets/transaction_tile.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<StatefulWidget> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Memuat data transaksi & kategori saat halaman pertama kali dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TransactionProvider>().loadInitialData();
    });
  }

  @override
  Widget build(BuildContext context) {
    // buat untuk ke currency screen
    return Scaffold(
      appBar: AppBar(
        title: const Text('MyFinance'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Saving Goals',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SavingGoalScreen(),
                ),
              );
            },
            icon: const Icon(Icons.savings_outlined),
          ),
          IconButton(
            tooltip: 'Currency Rates',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CurrencyScreen()),
              );
            },
            icon: const Icon(Icons.currency_exchange),
          ),
        ],
      ),
      body: Consumer<TransactionProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              _buildSaldoCard(provider),
              Expanded(
                child: provider.transactions.isEmpty
                    ? const Center(child: Text('Belum ada transaksi'))
                    : ListView.builder(
                        itemCount: provider.transactions.length,
                        itemBuilder: (context, index) {
                          final trx = provider.transactions[index];
                          final kategori = provider.findCategoryById(
                            trx.categoryId,
                          );
                          return TransactionTile(
                            transaction: trx,
                            category: kategori,
                            onDelete: () {
                              if (trx.id != null) {
                                provider.removeTransaction(trx.id!);
                              }
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddTransactionScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSaldoCard(TransactionProvider provider) {
    // Catatan: baris di bawah ini akan melempar error sampai kamu
    // melengkapi getter totalSaldo di transaction_provider.dart
    String saldoText;
    try {
      saldoText = formatRupiah(provider.totalSaldo);
    } catch (_) {
      saldoText = 'Rp -- (lengkapi totalSaldo dulu)';
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Saldo Saat Ini',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            saldoText,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
