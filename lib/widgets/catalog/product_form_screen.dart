import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ProductFormScreen extends StatefulWidget {
  final String baseUrl;
  final Map<String, dynamic>? product;

  const ProductFormScreen({
    super.key,
    required this.baseUrl,
    this.product,
  });

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _imageUrlController = TextEditingController();

  late Future<List<dynamic>> _categoriesFuture;

  int? _selectedCategoryId;
  bool _active = true;
  bool _saving = false;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();

    // Cargar los datos si estamos editando.
    if (_isEditing) {
      final product = widget.product!;

      _nameController.text = product['name']?.toString() ?? '';
      _priceController.text = product['price']?.toString() ?? '';
      _stockController.text = product['stock']?.toString() ?? '';
      _imageUrlController.text = product['imageUrl']?.toString() ?? '';

      _selectedCategoryId =
          int.tryParse(product['categoryId'].toString());

      _active = product['active'] == true;
    }

    _categoriesFuture = fetchCategories();
  }

  // Obtener categorías activas desde Spring Boot.
  Future<List<dynamic>> fetchCategories() async {
    final response = await http
        .get(Uri.parse('${widget.baseUrl}/categories'))
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data is List) {
        if (data.isNotEmpty && _selectedCategoryId == null) {
          _selectedCategoryId = int.tryParse(
            data.first['categoryId'].toString(),
          );
        }

        return data;
      }
    }

    throw Exception('No se pudieron cargar las categorías.');
  }

  // Registrar o actualizar producto.
  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona una categoría.'),
        ),
      );
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      final productData = {
        'name': _nameController.text.trim(),
        'categoryId': _selectedCategoryId,
        'price': double.parse(_priceController.text.trim()),
        'stock': int.parse(_stockController.text.trim()),
        'active': _active,
        'imageUrl': _imageUrlController.text.trim().isEmpty
            ? null
            : _imageUrlController.text.trim(),
      };

      final response = _isEditing
          ? await http
              .put(
                Uri.parse(
                  '${widget.baseUrl}/products/${widget.product!['productId']}',
                ),
                headers: {
                  'Content-Type': 'application/json',
                },
                body: jsonEncode(productData),
              )
              .timeout(const Duration(seconds: 15))
          : await http
              .post(
                Uri.parse('${widget.baseUrl}/products'),
                headers: {
                  'Content-Type': 'application/json',
                },
                body: jsonEncode(productData),
              )
              .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (!mounted) return;

        Navigator.pop(context, true);
      } else {
        throw Exception(
          'Error al ${_isEditing ? 'actualizar' : 'registrar'} '
          'el producto: ${response.statusCode}\n${response.body}',
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Editar producto' : 'Nuevo producto',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: Colors.black87,
        ),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _categoriesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('No se pudieron cargar las categorías.'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _categoriesFuture = fetchCategories();
                      });
                    },
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          final categories = snapshot.data ?? [];

          if (categories.isEmpty) {
            return const Center(
              child: Text('No hay categorías disponibles.'),
            );
          }

          final selectedId = categories.any(
            (category) =>
                category['categoryId'] == _selectedCategoryId,
          )
              ? _selectedCategoryId
              : categories.first['categoryId'] as int;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Nombre.
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre del producto',
                      prefixIcon: Icon(Icons.shopping_bag_outlined),
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Ingresa el nombre del producto.';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 18),

                  // Categoría.
                  DropdownButtonFormField<int>(
                    initialValue: selectedId,
                    decoration: const InputDecoration(
                      labelText: 'Categoría',
                      prefixIcon: Icon(Icons.category_outlined),
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    items: categories.map((category) {
                      return DropdownMenuItem<int>(
                        value: category['categoryId'] as int,
                        child: Text(category['category'].toString()),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedCategoryId = value;
                      });
                    },
                  ),

                  const SizedBox(height: 18),

                  // Precio.
                  TextFormField(
                    controller: _priceController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Precio',
                      prefixIcon: Icon(Icons.attach_money),
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (value) {
                      final price = double.tryParse(value ?? '');

                      if (price == null || price <= 0) {
                        return 'Ingresa un precio válido.';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 18),

                  // Stock.
                  TextFormField(
                    controller: _stockController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Existencias',
                      prefixIcon: Icon(Icons.inventory_2_outlined),
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (value) {
                      final stock = int.tryParse(value ?? '');

                      if (stock == null || stock < 0) {
                        return 'Ingresa una cantidad válida.';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 18),

                  // Imagen.
                  TextFormField(
                    controller: _imageUrlController,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'URL de imagen (opcional)',
                      prefixIcon: Icon(Icons.image_outlined),
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Estado.
                  SwitchListTile(
                    title: const Text('Producto activo'),
                    subtitle: const Text(
                      'Indica si el producto está disponible.',
                    ),
                    value: _active,
                    activeThumbColor: const Color(0xFF287A55),
                    onChanged: (value) {
                      setState(() {
                        _active = value;
                      });
                    },
                  ),

                  const SizedBox(height: 24),

                  // Guardar.
                  ElevatedButton.icon(
                    onPressed: _saving ? null : _saveProduct,
                    icon: _saving
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save),
                    label: Text(
                      _saving
                          ? 'Guardando...'
                          : _isEditing
                              ? 'Actualizar producto'
                              : 'Guardar producto',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF287A55),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}