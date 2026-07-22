import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/saving_goal.dart';
import '../services/transaction_provider.dart';
import '../utlis/formatter.dart';

class SavingGoalScreen extends StatefulWidget {
  const SavingGoalScreen({super.key});

  @override
  State<SavingGoalScreen> createState() => _SavingGoalScreenState();
}

class _SavingGoalScreenState extends State<SavingGoalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _targetController = TextEditingController();
  final _terkumpulController = TextEditingController(text: '0');
  DateTime? _deadline;

  @override
  void dispose() {
    _namaController.dispose();
    _targetController.dispose();
    _terkumpulController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Saving Goals')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildForm(provider),
            const SizedBox(height: 16),
            Expanded(
              child: provider.savingGoals.isEmpty
                  ? const Center(child: Text('Belum ada saving goal'))
                  : ListView.separated(
                      itemCount: provider.savingGoals.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final goal = provider.savingGoals[index];
                        return _buildGoalCard(provider, goal);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm(TransactionProvider provider) {
    return Form(
      key: _formKey,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama Tujuan',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama tujuan wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _targetController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Target Nominal (Rp)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Target wajib diisi';
                  }
                  final target = double.tryParse(value);
                  if (target == null || target <= 0) {
                    return 'Target harus lebih dari 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _terkumpulController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Dana Terkumpul (Rp)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Dana terkumpul wajib diisi';
                  }
                  final terkumpul = double.tryParse(value);
                  if (terkumpul == null || terkumpul < 0) {
                    return 'Dana terkumpul minimal 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Deadline (opsional)'),
                subtitle: Text(
                  _deadline != null
                      ? formatTanggal(_deadline!)
                      : 'Belum dipilih',
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: _pilihDeadline,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _simpanGoal,
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah Saving Goal'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGoalCard(TransactionProvider provider, SavingGoal goal) {
    final persen = (goal.progress * 100).toStringAsFixed(1);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    goal.namaTujuan,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    if (goal.id != null) {
                      provider.removeSavingGoal(goal.id!);
                    }
                  },
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            Text('Terkumpul: ${formatRupiah(goal.terkumpul)}'),
            Text('Target: ${formatRupiah(goal.targetNominal)}'),
            if (goal.deadline != null)
              Text('Deadline: ${formatTanggal(goal.deadline!)}'),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: goal.progress, minHeight: 10),
            const SizedBox(height: 6),
            Text('$persen% tercapai'),
          ],
        ),
      ),
    );
  }

  Future<void> _pilihDeadline() async {
    final sekarang = DateTime.now();
    final dipilih = await showDatePicker(
      context: context,
      initialDate: _deadline ?? sekarang,
      firstDate: sekarang,
      lastDate: DateTime(2100),
    );

    if (dipilih != null) {
      setState(() => _deadline = dipilih);
    }
  }

  Future<void> _simpanGoal() async {
    if (!_formKey.currentState!.validate()) return;

    final goal = SavingGoal(
      namaTujuan: _namaController.text.trim(),
      targetNominal: double.parse(_targetController.text),
      terkumpul: double.parse(_terkumpulController.text),
      deadline: _deadline,
    );

    await context.read<TransactionProvider>().addSavingGoal(goal);

    _namaController.clear();
    _targetController.clear();
    _terkumpulController.text = '0';
    setState(() => _deadline = null);
  }
}
