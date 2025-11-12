import 'package:flutter/material.dart';
import 'package:fast_pedido/widgets/empty_state.dart';
import 'package:fast_pedido/data/sales_mock.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  final _controller = TextEditingController();
  bool _loading = false;
  bool _error = false;
  String? _estado;
  String? _rango;
  List<Map<String, String>> _ventas = [];

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _error = false;
    });
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    setState(() {
      _ventas = SalesMock.fetch(
        estado: _estado,
        rango: _rango,
        query: _controller.text,
      );
      _loading = false;
    });
  }

  void _openBottom(
    String title,
    List<String> options,
    void Function(String?) onSelect, {
    bool includeClear = true,
  }) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            if (includeClear)
              ListTile(
                leading: const Icon(Icons.clear),
                title: const Text('Quitar filtro'),
                onTap: () {
                  Navigator.pop(ctx);
                  onSelect(null);
                },
              ),
            for (final o in options)
              ListTile(
                title: Text(o),
                onTap: () {
                  Navigator.pop(ctx);
                  onSelect(o);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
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
                    hintText: 'Buscar por ID o cliente',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onSubmitted: (_) => _fetch(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Refrescar',
                onPressed: _fetch,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                avatar: const Icon(Icons.filter_alt_outlined, size: 18),
                label: Text(_estado == null ? 'Estado' : 'Estado: $_estado'),
                onPressed: () {
                  _openBottom('Estado', SalesMock.estados, (val) {
                    setState(() => _estado = val);
                    _fetch();
                  });
                },
              ),
              ActionChip(
                avatar: const Icon(Icons.date_range, size: 18),
                label: Text(_rango == null ? 'Fecha' : 'Fecha: $_rango'),
                onPressed: () {
                  _openBottom(
                    'Fecha',
                    const ['Hoy', 'Últimos 7 días', 'Este mes'],
                    (val) {
                      setState(() => _rango = val);
                      _fetch();
                    },
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error
                ? const EmptyState(
                    message: 'No se pudieron cargar las ventas',
                    icon: Icons.error_outline,
                  )
                : _ventas.isEmpty
                ? const EmptyState(message: 'Sin ventas con estos filtros')
                : ListView.separated(
                    itemCount: _ventas.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final v = _ventas[i];
                      return Card(
                        child: ListTile(
                          onTap: () => Navigator.pushNamed(
                            context,
                            '/venta/detalle',
                            arguments: v,
                          ),
                          leading: CircleAvatar(
                            child: Text(v['cliente']!.split(' ').last),
                          ),
                          title: Text('${v['id']} • ${v['total']}'),
                          subtitle: Text('${v['fecha']} • ${v['cliente']}'),
                          trailing: _EstadoBadge(estado: v['estado']!),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _EstadoBadge extends StatelessWidget {
  final String estado;
  const _EstadoBadge({required this.estado});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    Color bg;
    Color fg;
    switch (estado) {
      case 'Pagada':
        bg = Colors.green.withAlpha(31);
        fg = Colors.green.shade800;
        break;
      case 'Anulada':
        bg = Colors.red.withAlpha(31);
        fg = Colors.red.shade800;
        break;
      default:
        bg = colors.primaryContainer.withAlpha(102);
        fg = colors.onPrimaryContainer;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        estado,
        style: TextStyle(color: fg, fontWeight: FontWeight.w600),
      ),
    );
  }
}
