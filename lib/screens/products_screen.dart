import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'login_screen.dart';

// Componentes visuales del catálogo
import '../widgets/catalog/catalog_app_bar.dart';
import '../widgets/catalog/product_grid.dart';
import '../widgets/catalog/catalog_error_view.dart';
import '../widgets/catalog/catalog_empty_view.dart';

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
  static const String baseUrl = 'http://localhost:8090';

  late Future<List<dynamic>> _productsFuture;

  @override
  void initState() {
    super.initState();
    _productsFuture = fetchProducts();
  }

  // Obtener productos desde Spring Boot
  Future<List<dynamic>> fetchProducts() async {
    final response = await http
        .get(Uri.parse('$baseUrl/products/all'))
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al cargar los productos');
    }
  }

  // Volver a cargar los productos
  void _retryProducts() {
    setState(() {
      _productsFuture = fetchProducts();
    });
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      // Barra superior personalizada
      appBar: CatalogAppBar(
        onLogout: _logout,
      ),

      // Obtener y mostrar productos
      body: FutureBuilder<List<dynamic>>(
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
  return CatalogErrorView(
    onRetry: _retryProducts,
  );
}

          final products = snapshot.data ?? [];

          // Catálogo vacío
          if (products.isEmpty) {
  return const CatalogEmptyView();
}

          // Cuadrícula de productos
          return ProductGrid(
            products: products,
          );
        },
      ),
    );
  }
}