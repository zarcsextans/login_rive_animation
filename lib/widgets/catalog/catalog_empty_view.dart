import 'package:flutter/material.dart';

class CatalogEmptyView extends StatelessWidget {
  const CatalogEmptyView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 70,
            color: Colors.grey,
          ),
          SizedBox(height: 15),
          Text(
            'No hay productos disponibles',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Los productos aparecerán aquí.',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}