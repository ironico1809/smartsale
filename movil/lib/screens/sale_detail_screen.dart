import 'package:flutter/material.dart';

class SaleDetailScreen extends StatelessWidget {
  const SaleDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final Map<String, String>? venta = args is Map<String, String>
        ? args
        : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de venta')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: ListTile(
                title: Text(
                  venta != null
                      ? '${venta['id']} • ${venta['total']}'
                      : 'Venta mock • Bs. 0',
                ),
                subtitle: Text(
                  venta != null
                      ? '${venta['fecha']} • ${venta['cliente']}'
                      : '2025-10-01 • Cliente X',
                ),
                trailing: Text(
                  venta?['estado'] ?? 'Pendiente',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text('Items', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.separated(
                itemCount: 5,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  return ListTile(
                    leading: const Icon(Icons.inventory_2_outlined),
                    title: Text('Producto ${i + 1}'),
                    subtitle: const Text('x2 • Bs. 50 c/u'),
                    trailing: const Text('Bs. 100'),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Descargando PDF (mock)')),
                      );
                    },
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text('PDF'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Volver'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
