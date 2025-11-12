import 'package:flutter/material.dart';
import 'package:fast_pedido/widgets/empty_state.dart';
import 'package:fast_pedido/widgets/report_result_card.dart';
import 'package:fast_pedido/data/reports_mock.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final _controller = TextEditingController();
  bool _loading = false;
  bool _error = false;
  List<Map<String, String>> _results = [];

  void _generate() async {
    setState(() {
      _loading = true;
      _error = false;
    });
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    final q = _controller.text;
    setState(() {
      _results = ReportsMock.generateResults(q);
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    hintText: 'Ej: Ventas de octubre por producto',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onSubmitted: (_) => _generate(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Dictar reporte (mock)',
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Entrada por voz (mock)')),
                  );
                },
                icon: const Icon(Icons.mic_outlined),
              ),
              IconButton(
                tooltip: 'Últimos usados (mock)',
                onPressed: () {
                  setState(
                    () => _controller.text = 'Ventas octubre por producto',
                  );
                },
                icon: const Icon(Icons.history),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final s in ReportsMock.suggestions)
                ActionChip(
                  label: Text(s),
                  onPressed: () {
                    setState(() => _controller.text = s);
                  },
                ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _loading ? null : _generate,
              child: const Text('Generar'),
            ),
          ),
          const Divider(),

          // Estados
          if (_loading) ...[
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: CircularProgressIndicator(),
              ),
            ),
          ] else if (_error) ...[
            const EmptyState(
              message: 'No se pudo procesar',
              icon: Icons.error_outline,
            ),
          ] else if (_results.isEmpty) ...[
            const Expanded(
              child: EmptyState(message: 'Genera tu primer reporte'),
            ),
          ] else ...[
            Expanded(
              child: ListView.builder(
                itemCount: _results.length,
                itemBuilder: (context, i) {
                  final r = _results[i];
                  return ReportResultCard(
                    title: r['title']!,
                    subtitle: r['subtitle']!,
                    amount: r['amount']!,
                    onTap: () =>
                        Navigator.pushNamed(context, '/reporte/detalle'),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}
