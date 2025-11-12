class SalesMock {
  static const estados = ['Pendiente', 'Pagada', 'Anulada'];

  static List<Map<String, String>> fetch({
    String? estado,
    String? rango,
    String? query,
  }) {
    // Genera 15 ventas mock
    final base = List.generate(15, (i) {
      final day = (i + 1).toString().padLeft(2, '0');
      final total = 120 + i * 17;
      return {
        'id': 'VTA-${1000 + i}',
        'fecha': '2025-10-$day',
        'cliente': 'Cliente ${(i % 5) + 1}',
        'estado': estados[i % estados.length],
        'total': 'Bs. $total',
      };
    });

    Iterable<Map<String, String>> filtered = base;
    if (estado != null && estado.isNotEmpty) {
      filtered = filtered.where((v) => v['estado'] == estado);
    }
    if (query != null && query.trim().isNotEmpty) {
      final q = query.toLowerCase();
      filtered = filtered.where(
        (v) =>
            v['id']!.toLowerCase().contains(q) ||
            v['cliente']!.toLowerCase().contains(q),
      );
    }
    // rango ignorado en mock por simplicidad
    return filtered.take(15).toList();
  }
}
