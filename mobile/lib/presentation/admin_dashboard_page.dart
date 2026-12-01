import 'dart:async';

import 'package:flutter/material.dart';

import '../application/auth_use_cases.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({required this.dashboard, super.key});
  final AdminDashboardUseCase dashboard;

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  late Future<Map<String, dynamic>> _sales;
  Timer? _refreshTimer;

  void _reload() {
    _sales = widget.dashboard.sales();
  }

  @override
  void initState() {
    super.initState();
    _reload();
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(_reload);
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Dashboard de ventas'),
      actions: [
        IconButton(
          onPressed: () => setState(_reload),
          icon: const Icon(Icons.refresh),
          tooltip: 'Actualizar ahora',
        ),
      ],
    ),
    body: FutureBuilder<Map<String, dynamic>>(
      future: _sales,
      builder: (context, snapshot) {
        if (snapshot.hasError)
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('${snapshot.error}', textAlign: TextAlign.center),
            ),
          );
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final data = snapshot.data!;
        final orders = (data['recentOrders'] as List? ?? const [])
            .whereType<Map>()
            .toList();
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ventas totales',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${data['salesTotal']} ${data['currency']}',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _metric(
                    context,
                    'Pedidos pagados',
                    '${data['orderCount']}',
                    Icons.receipt_long_outlined,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _metric(
                    context,
                    'Usuarios',
                    '${data['userCount']}',
                    Icons.people_outline,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Ventas recientes',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            if (orders.isEmpty)
              const Card(
                child: ListTile(title: Text('Aún no hay ventas confirmadas.')),
              ),
            for (final order in orders)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.shopping_bag_outlined),
                  title: Text('${order['name']} · ${order['partnerName']}'),
                  subtitle: Text('${order['createdAt']}'),
                  trailing: Text(
                    '${order['amountTotal']} ${order['currencyCode']}',
                  ),
                ),
              ),
            const SizedBox(height: 8),
            const Text('Se actualiza automáticamente cada 30 segundos.'),
          ],
        );
      },
    ),
  );

  Widget _metric(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 10),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(label),
        ],
      ),
    ),
  );
}
