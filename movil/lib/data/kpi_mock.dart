class KpiMock {
  static Map<String, Map<String, String>> data = {
    'Hoy': {
      'Ventas hoy': 'Bs. 1.250',
      'Ventas mes': 'Bs. 12.340',
      'Top producto': 'Café 1kg',
      'Ticket prom.': 'Bs. 45,20',
    },
    'Semana': {
      'Ventas hoy': 'Bs. 6.800',
      'Ventas mes': 'Bs. 12.340',
      'Top producto': 'Azúcar 500g',
      'Ticket prom.': 'Bs. 42,10',
    },
    'Mes': {
      'Ventas hoy': 'Bs. 28.450',
      'Ventas mes': 'Bs. 28.450',
      'Top producto': 'Yerba 1kg',
      'Ticket prom.': 'Bs. 48,90',
    },
  };

  static Map<String, String> getKPIs(String period) =>
      data[period] ?? data['Hoy']!;
}
