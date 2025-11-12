import 'package:flutter/material.dart';
import 'package:fast_pedido/widgets/empty_state.dart';

class ReportDetailScreen extends StatefulWidget {
  const ReportDetailScreen({super.key});

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen> {
  bool _loading = false;
  bool _error = false;
  List<Map<String, String>> _rows = [];

  // Filtros simples (mock)
  int _periodIndex = 2; // 0: Hoy, 1: Semana, 2: Mes
  String? _cliente;
  String? _producto;
  String? _rangoFecha;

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
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    if (_error) return; // si se activó error por menú, respeta estado

    // Genera filas mock
    final List<Map<String, String>> data = List.generate(12, (i) {
      return {
        'fecha': '2025-10-${(i + 1).toString().padLeft(2, '0')}',
        'cliente': _cliente ?? 'Cliente ${(i % 5) + 1}',
        'producto': _producto ?? 'Producto ${(i % 7) + 1}',
        'monto': 'Bs. ${(120 + i * 13)}',
      };
    });

    setState(() {
      _rows = data;
      _loading = false;
    });
  }

  void _openBottom(
    String title,
    List<String> options,
    void Function(String) onSelect,
  ) {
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de reporte'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Simular estado',
            onSelected: (v) async {
              switch (v) {
                case 'loading':
                  setState(() {
                    _loading = true;
                    _error = false;
                  });
                  await Future.delayed(const Duration(milliseconds: 600));
                  if (!mounted) return;
                  setState(() {
                    _loading = false;
                  });
                  break;
                case 'error':
                  setState(() {
                    _error = true;
                    _loading = false;
                    _rows = [];
                  });
                  break;
                case 'empty':
                  setState(() {
                    _error = false;
                    _loading = false;
                    _rows = [];
                  });
                  break;
                default:
                  setState(() {
                    _error = false;
                  });
                  _fetch();
              }
            },
            itemBuilder: (ctx) => const [
              PopupMenuItem(value: 'loading', child: Text('Cargando')),
              PopupMenuItem(value: 'error', child: Text('Error')),
              PopupMenuItem(value: 'empty', child: Text('Vacío')),
              PopupMenuItem(value: 'normal', child: Text('Normal')),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 0, label: Text('Hoy')),
                    ButtonSegment(value: 1, label: Text('Semana')),
                    ButtonSegment(value: 2, label: Text('Mes')),
                  ],
                  selected: <int>{_periodIndex},
                  onSelectionChanged: (s) {
                    setState(() => _periodIndex = s.first);
                    _fetch();
                  },
                ),
                ActionChip(
                  label: Text(
                    _rangoFecha == null ? 'Fecha' : 'Fecha: $_rangoFecha',
                  ),
                  avatar: const Icon(Icons.date_range, size: 18),
                  onPressed: () {
                    _openBottom(
                      'Rango de fechas',
                      const ['Hoy', 'Últimos 7 días', 'Este mes'],
                      (val) {
                        setState(() => _rangoFecha = val);
                        _fetch();
                      },
                    );
                  },
                ),
                ActionChip(
                  label: Text(
                    _cliente == null ? 'Cliente' : 'Cliente: $_cliente',
                  ),
                  avatar: const Icon(Icons.person_outline, size: 18),
                  onPressed: () {
                    _openBottom(
                      'Cliente',
                      const ['Cliente 1', 'Cliente 2', 'Cliente 3'],
                      (val) {
                        setState(() => _cliente = val);
                        _fetch();
                      },
                    );
                  },
                ),
                ActionChip(
                  label: Text(
                    _producto == null ? 'Producto' : 'Producto: $_producto',
                  ),
                  avatar: const Icon(Icons.inventory_2_outlined, size: 18),
                  onPressed: () {
                    _openBottom(
                      'Producto',
                      const ['Producto 1', 'Producto 2', 'Producto 3'],
                      (val) {
                        setState(() => _producto = val);
                        _fetch();
                      },
                    );
                  },
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: _loading ? null : _fetch,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refrescar'),
                ),
              ],
            ),

            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(
                  _rows.isEmpty
                      ? 'Sin datos para mostrar'
                      : 'Mostrando ${_rows.length} registros • Total aproximado Bs. ${_rows.fold<int>(0, (p, e) => p + int.tryParse(e['monto']!.replaceAll(RegExp(r'[^0-9]'), ''))!).toString()}',
                ),
                subtitle: Text(
                  [
                    if (_rangoFecha != null) 'Fecha: $_rangoFecha',
                    if (_cliente != null) 'Cliente: $_cliente',
                    if (_producto != null) 'Producto: $_producto',
                  ].join(' • '),
                ),
              ),
            ),

            const SizedBox(height: 8),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error
                  ? const EmptyState(
                      message: 'No se pudo cargar el reporte',
                      icon: Icons.error_outline,
                    )
                  : _rows.isEmpty
                  ? const EmptyState(
                      message:
                          'No hay resultados para los filtros seleccionados',
                    )
                  : _buildTable(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTable() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Fecha')),
          DataColumn(label: Text('Cliente')),
          DataColumn(label: Text('Producto')),
          DataColumn(label: Text('Monto')),
        ],
        rows: _rows
            .map(
              (r) => DataRow(
                cells: [
                  DataCell(Text(r['fecha']!)),
                  DataCell(Text(r['cliente']!)),
                  DataCell(Text(r['producto']!)),
                  DataCell(Text(r['monto']!)),
                ],
              ),
            )
            .toList(),
      ),
    );
  }
}
