class ReportsMock {
  static const suggestions = ['Por cliente', 'Por producto', 'Por fecha'];

  static List<Map<String, String>> generateResults(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    // Devuelve lista fija con variaciones simples (mock)
    return [
      {
        'title': 'Ventas ${q.isEmpty ? 'octubre' : q} por producto',
        'subtitle': '15 ítems',
        'amount': 'Bs. 12.340',
      },
      {
        'title': 'Ventas por cliente VIP',
        'subtitle': '8 clientes',
        'amount': 'Bs. 5.870',
      },
      {
        'title': 'Top 10 productos del mes',
        'subtitle': 'Ranking actualizado',
        'amount': 'Bs. 18.420',
      },
    ];
  }
}
