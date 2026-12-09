import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'login_screen.dart';
import 'settings_screen.dart';

// Componentes visuales del catálogo
import '../widgets/catalog/catalog_app_bar.dart';
import '../widgets/catalog/catalog_empty_view.dart';
import '../widgets/catalog/catalog_error_view.dart';
import '../widgets/catalog/catalog_search_filter.dart';
import '../widgets/catalog/product_grid.dart';
import '../widgets/catalog/product_form_screen.dart';

//chatbot
import 'chatbot_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {

   // Conexión con Spring Boot para Chrome
    // 6.1 Parámetro clave: URL base de la API de Spring Boot (puerto 8090)
  // - Web / iOS Simulator / macOS: usar http://localhost:8090
  // - Emulador Android: cambiar localhost por 10.0.2.2 (http://10.0.2.2:8090)
  // - Celular físico: usar la IP de tu computadora (ej. http://192.168.1.X:8090)
 

 
 static const String baseUrl = 'http://192.168.20.86:8090';
  late Future<List<dynamic>> _productsFuture;

  // Controlador del buscador
  final TextEditingController _searchController =
      TextEditingController();

  // Categoría seleccionada
  String _selectedCategory = 'Todas';

  @override
  void initState() {
    super.initState();
    _productsFuture = fetchProducts();
  }

  // Obtener productos desde Spring Boot
  // Obtener productos desde Spring Boot
Future<List<dynamic>> fetchProducts() async {
  final url = Uri.parse('$baseUrl/products/all');

  debugPrint('====================================');
  debugPrint('CONECTANDO CON SPRING BOOT');
  debugPrint('URL: $url');

  try {
    final response = await http
        .get(url)
        .timeout(const Duration(seconds: 30));

    debugPrint('ESTADO HTTP: ${response.statusCode}');
    debugPrint('RESPUESTA: ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data is List) {
        debugPrint('PRODUCTOS RECIBIDOS: ${data.length}');
        return data;
      }

      throw Exception('La respuesta de la API no es una lista.');
    } else {
      throw Exception(
        'Error HTTP: ${response.statusCode}',
      );
    }
  } catch (e) {
    debugPrint('ERROR REAL DE CONEXIÓN: $e');
    rethrow;
  }
}

  // Obtener nombre de la categoría
  String _getCategoryName(dynamic product) {
    final category = product['category'];

    if (category is Map) {
      return (category['category'] ?? 'Sin categoría').toString();
    }

    return 'Sin categoría';
  }

  // Buscar productos y filtrar por categoría
  List<dynamic> _filterProducts(List<dynamic> products) {
  final searchText = _searchController.text.trim().toLowerCase();

  return products.where((product) {

    final name = (product['name'] ?? '')
        .toString()
        .toLowerCase();

    final categoryName = _getCategoryName(product);

    // Buscar únicamente nombres que comiencen con el texto ingresado
    final matchesSearch = name.startsWith(searchText);

    // Filtrar por categoría
    final matchesCategory =
        _selectedCategory == 'Todas' ||
        categoryName == _selectedCategory;

    return matchesSearch && matchesCategory;

  }).toList();
} 

  // Volver a cargar los productos
  void _retryProducts() {
    setState(() {
      _productsFuture = fetchProducts();
    });
  }

  // Abrir formulario para crear un producto
Future<void> _openProductForm() async {
  final result = await Navigator.push<bool>(
    context,
    MaterialPageRoute(
      builder: (_) => const ProductFormScreen(
        baseUrl: baseUrl,
      ),
    ),
  );

  // Actualizar catálogo si se creó el producto
  if (result == true && mounted) {
    setState(() {
      _productsFuture = fetchProducts();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Producto registrado correctamente.'),
        backgroundColor: Color(0xFF287A55),
      ),
    );
  }
}

// Abrir formulario para editar un producto.
Future<void> _editProduct(Map<String, dynamic> product) async {
  final result = await Navigator.push<bool>(
    context,
    MaterialPageRoute(
      builder: (_) => ProductFormScreen(
        baseUrl: baseUrl,
        product: product,
      ),
    ),
  );

  // Actualizar catálogo si se modificó el producto.
  if (result == true && mounted) {
    setState(() {
      _productsFuture = fetchProducts();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Producto actualizado correctamente.'),
        backgroundColor: Color(0xFF287A55),
      ),
    );
  }
}

  // Eliminar un producto desde Spring Boot.
  Future<void> _deleteProduct(Map<String, dynamic> product) async {
    final productId = product['productId'];

    try {
      final response = await http
          .delete(Uri.parse('$baseUrl/products/$productId'))
          .timeout(const Duration(seconds: 15));

      if (!mounted) return;

      if (response.statusCode == 200 ||
          response.statusCode == 204) {
        setState(() {
          _productsFuture = fetchProducts();
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Producto eliminado correctamente.'),
            backgroundColor: Color(0xFF287A55),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'No se pudo eliminar el producto. Código: ${response.statusCode}',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al eliminar el producto: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Cerrar sesión
  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  // Abrir pantalla de configuración
void _openSettings() {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const SettingsScreen(),
    ),
  );
}
// Abrir asistente de compras
void _openChatbot() {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const ChatbotScreen(
        baseUrl: baseUrl,
      ),
    ),
  );
}

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5E6),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openProductForm,
        backgroundColor: const Color(0xFF287A55),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo producto'),
      ),

      // Barra superior
      appBar: CatalogAppBar(
  onLogout: _logout,
  onSettings: _openSettings,
  onChat: _openChatbot,
),

      // Obtener productos
      body: Container(
  decoration: const BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFFFFD6E7),
        Color(0xFFE6DDFB),
        Color(0xFFD6F0FF),
        Color(0xFFD8F3DC),
      ],
    ),
  ),
  child: FutureBuilder<List<dynamic>>(
    future: _productsFuture,
        builder: (context, snapshot) {

          // Cargando
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Error de conexión
          if (snapshot.hasError) {
  debugPrint('ERROR AL CONECTAR CON SPRING BOOT: ${snapshot.error}');

  return CatalogErrorView(
    onRetry: _retryProducts,
  );
}

          final products = snapshot.data ?? [];

          // Catálogo vacío
          if (products.isEmpty) {
            return const CatalogEmptyView();
          }

          // Obtener categorías disponibles
          final categories = products
              .map((product) => _getCategoryName(product))
              .where((category) =>
                  category != 'Sin categoría' &&
                  category.isNotEmpty)
              .toSet()
              .toList()
            ..sort();

          // Evitar una categoría seleccionada inexistente
          final selectedCategory =
              categories.contains(_selectedCategory) ||
                      _selectedCategory == 'Todas'
                  ? _selectedCategory
                  : 'Todas';

          final filteredProducts = _filterProducts(products);

          return Column(
            children: [

              // Buscador y filtros
              CatalogSearchFilter(
                searchController: _searchController,
                categories: categories,
                selectedCategory: selectedCategory,

                onSearchChanged: (value) {
                  setState(() {});
                },

                onCategoryChanged: (category) {
                  setState(() {
                    _selectedCategory = category;
                  });
                },
              ),

              // Resultados
              Expanded(
                child: filteredProducts.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 60,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'No se encontraron productos',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Intenta con otra búsqueda o categoría.',
                              style: TextStyle(
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ProductGrid(
    products: filteredProducts,
    onEdit: _editProduct,
    onDelete: _deleteProduct,
  ),
              ),
            ],
                    );
        },
      ),
    ),
    ); 
  }
}