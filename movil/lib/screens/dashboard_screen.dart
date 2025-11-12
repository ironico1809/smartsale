import 'package:flutter/material.dart';
import 'package:fast_pedido/screens/recommended_screen.dart';
import 'offers_screen.dart';
import 'package:fast_pedido/widgets/bottom_menu.dart';
import 'package:fast_pedido/widgets/product_card.dart';
import 'package:fast_pedido/widgets/kpi_card.dart';
import 'package:fast_pedido/widgets/empty_state.dart';
import 'package:fast_pedido/widgets/skeleton.dart';
import 'package:fast_pedido/data/products_data.dart';
import 'package:fast_pedido/data/kpi_mock.dart';
import 'package:fast_pedido/data/session_state.dart';
import 'package:fast_pedido/services/points_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String? _selectedCategory;
  Set<String> _favoriteProducts = {};
  Map<String, int> _productQuantities = {};
  final PointsService _pointsService = PointsService();
  String _period = 'Hoy';
  bool _loadingKPIs = false;
  bool _errorKPIs = false;
  bool _simulateEmpty = false; // permite forzar estado vacío

  // Calculamos dinámicamente el número de items en el carrito
  int get _cartItemCount {
    return _productQuantities.values.fold(0, (sum, quantity) => sum + quantity);
  }

  // Datos centralizados desde ProductsData
  List<Map<String, dynamic>> get categories => ProductsData.categories;
  Map<String, List<Map<String, dynamic>>> get productsByCategory =>
      ProductsData.productsByCategory;
  List<Map<String, dynamic>> get offers => ProductsData.offers;
  List<Map<String, dynamic>> get recommended => ProductsData.recommended;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 70,
        title: Row(
          children: [
            // 🔹 Logo + texto (se expande y evita overflow)
            Expanded(
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    height: 45,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.delivery_dining,
                          color: Colors.white,
                          size: 24,
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'SmartSales365',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        decoration: TextDecoration.underline,
                        decorationColor: Colors.red,
                        decorationThickness: 2.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // 🔹 Botón dinámico de sesión
            ElevatedButton(
              onPressed: () async {
                if (SessionState.isLoggedIn) {
                  Navigator.pushNamed(context, '/profile');
                } else {
                  // Cuando el login termine, refrescamos el dashboard
                  await Navigator.pushNamed(context, '/login');
                  setState(() {}); // 🔁 Refresca el botón al volver
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: SessionState.isLoggedIn
                    ? Colors.green
                    : Colors.red,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                minimumSize: const Size(0, 40),
              ),
              child: Text(
                SessionState.isLoggedIn ? 'Mi cuenta' : 'Sign in',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Barra de búsqueda
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Buscar por marca, cate...',
                          hintStyle: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 13,
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            color: Colors.grey[400],
                            size: 22,
                          ),
                          filled: true,
                          fillColor: Colors.transparent,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 0,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey[300]!, width: 1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.stars, color: Colors.grey[600], size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '${_pointsService.userPoints} pts',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // =====================
            // Sección de KPIs (mock)
            // =====================
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Resumen',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final p in ['Hoy', 'Semana', 'Mes'])
                        ChoiceChip(
                          label: Text(p),
                          selected: _period == p,
                          onSelected: (_) {
                            setState(() {
                              _period = p;
                              _loadingKPIs = true;
                            });
                            Future.delayed(
                              const Duration(milliseconds: 300),
                              () {
                                if (!mounted) return;
                                setState(() {
                                  _loadingKPIs = false;
                                  _errorKPIs = false; // mantener mock sin error
                                });
                              },
                            );
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Builder(
              builder: (context) {
                if (_loadingKPIs) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: GridView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1.7,
                          ),
                      children: const [
                        SkeletonBox(height: 90),
                        SkeletonBox(height: 90),
                        SkeletonBox(height: 90),
                        SkeletonBox(height: 90),
                      ],
                    ),
                  );
                }
                if (_errorKPIs) {
                  return const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: EmptyState(
                      message: 'Error al cargar métricas',
                      icon: Icons.error_outline,
                    ),
                  );
                }
                final kpis = _simulateEmpty
                    ? <String, String>{}
                    : KpiMock.getKPIs(_period);
                if (kpis.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: EmptyState(message: 'Sin datos disponibles'),
                  );
                }
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.7,
                        ),
                    children: [
                      KPICard(
                        title: 'Ventas hoy',
                        value: kpis['Ventas hoy']!,
                        icon: Icons.payments,
                      ),
                      KPICard(
                        title: 'Ventas mes',
                        value: kpis['Ventas mes']!,
                        icon: Icons.calendar_month,
                      ),
                      KPICard(
                        title: 'Top producto',
                        value: kpis['Top producto']!,
                        icon: Icons.coffee,
                        color: Colors.brown,
                      ),
                      KPICard(
                        title: 'Ticket prom.',
                        value: kpis['Ticket prom.']!,
                        icon: Icons.trending_up,
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                child: SizedBox(
                  height: 180,
                  child: Center(
                    child: Text(
                      'Gráfico (mock) - Histórico vs Predicción',
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            // Barra de acciones mock para simular estados
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _loadingKPIs = true;
                        _errorKPIs = false;
                        _simulateEmpty = false;
                      });
                      Future.delayed(const Duration(milliseconds: 500), () {
                        if (!mounted) return;
                        setState(() => _loadingKPIs = false);
                      });
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Cargar'),
                  ),
                  TextButton.icon(
                    onPressed: () => setState(() {
                      _errorKPIs = true;
                      _loadingKPIs = false;
                      _simulateEmpty = false;
                    }),
                    icon: const Icon(Icons.error_outline),
                    label: const Text('Error'),
                  ),
                  TextButton.icon(
                    onPressed: () => setState(() {
                      _simulateEmpty = true;
                      _loadingKPIs = false;
                      _errorKPIs = false;
                    }),
                    icon: const Icon(Icons.inbox_outlined),
                    label: const Text('Vacío'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Sección de Categorías
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: const Text(
                'Categoría',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 115,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final isSelected = _selectedCategory == category['name'];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategory = isSelected
                            ? null
                            : category['name'];
                      });
                    },
                    child: Container(
                      width: 95,
                      margin: const EdgeInsets.only(right: 14),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 90,
                            height: 90,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(
                                color: isSelected
                                    ? Colors.red
                                    : Colors.grey.shade300,
                                width: isSelected ? 3 : 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withAlpha(51),
                                  spreadRadius: 1,
                                  blurRadius: 5,
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: Padding(
                                padding: const EdgeInsets.all(4), // antes 12
                                child: Image.asset(
                                  category['image'],
                                  fit: BoxFit.cover, // cambia a cover
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            category['name'],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w600,
                              color: isSelected ? Colors.red : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 18),

            // Mostrar productos de categoría seleccionada o las secciones normales
            if (_selectedCategory != null)
              _buildCategoryProducts()
            else ...[
              // Sección de Ofertas
              _buildSectionHeader('Ofertas', () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const OffersScreen()),
                );
              }),
              const SizedBox(height: 12),
              SizedBox(
                height: 180,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: offers.length,
                  itemBuilder: (context, index) {
                    final product = offers[index];
                    final productId = '${product['name']}_${product['price']}';
                    final isFavorite = _favoriteProducts.contains(productId);
                    final quantity = _productQuantities[productId] ?? 0;

                    return ProductCard(
                      product: product,
                      fullWidth: false,
                      quantity: quantity,
                      isFavorite: isFavorite,
                      onAdd: () {
                        setState(() {
                          _productQuantities[productId] = quantity + 1;
                        });
                        _pointsService.updatePoints(
                          product['price'],
                          isAdding: true,
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${product['name']} agregado al carrito',
                            ),
                            duration: const Duration(seconds: 1),
                            backgroundColor: Colors.green,
                          ),
                        );
                      },
                      onRemove: () {
                        setState(() {
                          if (quantity > 1) {
                            _productQuantities[productId] = quantity - 1;
                          } else {
                            _productQuantities.remove(productId);
                          }
                        });
                        _pointsService.updatePoints(
                          product['price'],
                          isAdding: false,
                        );
                      },
                      onToggleFavorite: () {
                        setState(() {
                          if (isFavorite) {
                            _favoriteProducts.remove(productId);
                          } else {
                            _favoriteProducts.add(productId);
                          }
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isFavorite
                                  ? '${product['name']} eliminado de favoritos'
                                  : '${product['name']} agregado a favoritos',
                            ),
                            duration: const Duration(seconds: 1),
                            backgroundColor: isFavorite
                                ? Colors.orange
                                : Colors.green,
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),

              // Sección de Recomendados
              _buildSectionHeader('Recomendados', () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RecommendedScreen(
                      title: 'Recomendados',
                      products: recommended, // le pasas la lista completa
                    ),
                  ),
                );
              }),
              const SizedBox(height: 12),
              // 🔽 Solo mostramos una vista previa de 6 productos
              Builder(
                builder: (context) {
                  final recommendedPreview = recommended.take(6).toList();
                  return SizedBox(
                    height: 180,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: recommendedPreview.length,
                      itemBuilder: (context, index) {
                        final product = recommendedPreview[index];
                        final productId =
                            '${product['name']}_${product['price']}';
                        final isFavorite = _favoriteProducts.contains(
                          productId,
                        );
                        final quantity = _productQuantities[productId] ?? 0;

                        return ProductCard(
                          product: product,
                          fullWidth: false,
                          quantity: quantity,
                          isFavorite: isFavorite,
                          onAdd: () {
                            setState(() {
                              _productQuantities[productId] = quantity + 1;
                            });
                            _pointsService.updatePoints(
                              product['price'],
                              isAdding: true,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '${product['name']} agregado al carrito',
                                ),
                                duration: const Duration(seconds: 1),
                                backgroundColor: Colors.green,
                              ),
                            );
                          },
                          onRemove: () {
                            setState(() {
                              if (quantity > 1) {
                                _productQuantities[productId] = quantity - 1;
                              } else {
                                _productQuantities.remove(productId);
                              }
                            });
                            _pointsService.updatePoints(
                              product['price'],
                              isAdding: false,
                            );
                          },
                          onToggleFavorite: () {
                            setState(() {
                              if (isFavorite) {
                                _favoriteProducts.remove(productId);
                              } else {
                                _favoriteProducts.add(productId);
                              }
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isFavorite
                                      ? '${product['name']} eliminado de favoritos'
                                      : '${product['name']} agregado a favoritos',
                                ),
                                duration: const Duration(seconds: 1),
                                backgroundColor: isFavorite
                                    ? Colors.orange
                                    : Colors.green,
                              ),
                            );
                          },
                        );
                      },
                    ),
                  );
                },
              ),

              const SizedBox(height: 20),
            ],

            const SizedBox(height: 80),
          ],
        ),
      ),
      bottomNavigationBar: BottomMenu(
        cartBadge: _cartItemCount > 0 ? _cartItemCount : null,
        onFavorites: () {
          List<Map<String, dynamic>> dashboardFavoritesToSend = [];
          _collectFavoriteProducts(offers, dashboardFavoritesToSend);
          _collectFavoriteProducts(recommended, dashboardFavoritesToSend);

          if (_selectedCategory != null) {
            final products = productsByCategory[_selectedCategory] ?? [];
            _collectFavoriteProducts(products, dashboardFavoritesToSend);
          }

          Navigator.pushNamed(
            context,
            '/favorites',
            arguments: {
              'dashboardFavorites': _favoriteProducts.toList(),
              'dashboardFavoriteProducts': dashboardFavoritesToSend,
            },
          );
        },
        onDelivery: () => Navigator.pushNamed(context, '/orders'),
        onCart: () => _navigateToCart(),
        onProfile: () => Navigator.pushNamed(context, '/profile'),
        selected: '',
      ),
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback onSeeAll) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          GestureDetector(
            onTap: onSeeAll,
            child: Row(
              children: [
                Text(
                  'Ver todos',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.arrow_forward, size: 16, color: Colors.grey[600]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ProductCard widget handles product presentation; local builder removed.

  Widget _buildCategoryProducts() {
    final categoryName = _selectedCategory ?? '';
    final products = productsByCategory[_selectedCategory] ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            categoryName,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
        const SizedBox(height: 8),

        // ✅ CAMBIO AQUÍ: de ListView a GridView
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GridView.builder(
            shrinkWrap: true, // importante para evitar overflow
            physics:
                const NeverScrollableScrollPhysics(), // el scroll lo maneja el SingleChildScrollView padre
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // 👉 2 columnas
              crossAxisSpacing: 12, // separación horizontal
              mainAxisSpacing: 12, // separación vertical
              childAspectRatio: 0.75, // altura relativa de cada tarjeta
            ),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              final productId = '${product['name']}_${product['price']}';
              final isFavorite = _favoriteProducts.contains(productId);
              final quantity = _productQuantities[productId] ?? 0;

              return ProductCard(
                product: product,
                fullWidth:
                    true, // puede ser false si quieres tarjetas más compactas
                quantity: quantity,
                isFavorite: isFavorite,
                onAdd: () {
                  setState(() {
                    _productQuantities[productId] = quantity + 1;
                  });
                  _pointsService.updatePoints(product['price'], isAdding: true);
                },
                onRemove: () {
                  setState(() {
                    if (quantity > 1) {
                      _productQuantities[productId] = quantity - 1;
                    } else {
                      _productQuantities.remove(productId);
                    }
                  });
                  _pointsService.updatePoints(
                    product['price'],
                    isAdding: false,
                  );
                },
                onToggleFavorite: () {
                  setState(() {
                    if (isFavorite) {
                      _favoriteProducts.remove(productId);
                    } else {
                      _favoriteProducts.add(productId);
                    }
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isFavorite
                            ? '${product['name']} eliminado de favoritos'
                            : '${product['name']} agregado a favoritos',
                      ),
                      duration: const Duration(seconds: 1),
                      backgroundColor: isFavorite
                          ? Colors.orange
                          : Colors.green,
                    ),
                  );
                },
              );
            },
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  void _navigateToCart() {
    // Preparar los productos del dashboard para enviar al carrito
    List<Map<String, dynamic>> dashboardProducts = [];
    List<Map<String, dynamic>> dashboardFavoritesToSend = [];

    // Recopilar productos favoritos del dashboard con sus datos completos
    _collectFavoriteProducts(offers, dashboardFavoritesToSend);
    _collectFavoriteProducts(recommended, dashboardFavoritesToSend);

    if (_selectedCategory != null) {
      final products = productsByCategory[_selectedCategory] ?? [];
      _collectFavoriteProducts(products, dashboardFavoritesToSend);
    }

    // Revisar ofertas con cantidades
    for (var offer in offers) {
      final productId = '${offer['name']}_${offer['price']}';
      final quantity = _productQuantities[productId] ?? 0;
      if (quantity > 0) {
        dashboardProducts.add({
          'name': offer['name'],
          'pricePerUnit': offer['price'],
          'totalPrice': offer['price'],
          'image': offer['image'],
          'id': productId,
          'quantity': quantity,
        });
      }
    }

    // Revisar recomendados con cantidades
    for (var recommended in recommended) {
      final productId = '${recommended['name']}_${recommended['price']}';
      final quantity = _productQuantities[productId] ?? 0;
      if (quantity > 0) {
        dashboardProducts.add({
          'name': recommended['name'],
          'pricePerUnit': recommended['price'],
          'totalPrice': recommended['price'],
          'image': recommended['image'],
          'id': productId,
          'quantity': quantity,
        });
      }
    }

    // Revisar productos de categorías con cantidades
    if (_selectedCategory != null) {
      final products = productsByCategory[_selectedCategory] ?? [];
      for (var product in products) {
        final productId = '${product['name']}_${product['price']}';
        final quantity = _productQuantities[productId] ?? 0;
        if (quantity > 0) {
          dashboardProducts.add({
            'name': product['name'],
            'pricePerUnit': product['price'],
            'totalPrice': product['price'],
            'image': product['image'],
            'id': productId,
            'quantity': quantity,
          });
        }
      }
    }

    // Navegar al carrito y refrescar puntos al volver
    Navigator.pushNamed(
      context,
      '/cart',
      arguments: {
        'dashboardProducts': dashboardProducts,
        'dashboardFavoriteProducts': dashboardFavoritesToSend,
        'currentPoints': _pointsService.userPoints,
      },
    ).then((_) {
      setState(() {}); // Refresca puntos al regresar al Dashboard
    });

    // Limpiar las cantidades del dashboard después de enviar al carrito
    setState(() {
      _productQuantities.clear();
    });
  }

  void _collectFavoriteProducts(
    List<Map<String, dynamic>> productList,
    List<Map<String, dynamic>> favoritesToSend,
  ) {
    for (var product in productList) {
      final productId = '${product['name']}_${product['price']}';
      if (_favoriteProducts.contains(productId)) {
        favoritesToSend.add({
          'name': product['name'],
          'price': product['price'],
          'image': product['image'],
          'id': productId,
        });
      }
    }
  }
}
