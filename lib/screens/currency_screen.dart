import 'package:flutter/material.dart';

import '../models/currency_rate.dart';
import '../services/currency_api_service.dart';

class CurrencyScreen extends StatelessWidget {
  const CurrencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = CurrencyApiService();
    return Scaffold(
      appBar: AppBar(title: const Text('Kurs Mata Uang')),
      body: FutureBuilder<CurrencyRate>(
        future: service.getRates('IDR'),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            final rates = snapshot.data!.rates;
            return ListView(
              children: [
                ListTile(
                  title: const Text('USD'),
                  trailing: Text('${rates['USD']}'),
                ),
                ListTile(
                  title: const Text('EUR'),
                  trailing: Text('${rates['EUR']}'),
                ),
                ListTile(
                  title: const Text('JPY'),
                  trailing: Text('${rates['JPY']}'),
                ),
              ],
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}
