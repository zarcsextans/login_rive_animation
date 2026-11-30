import 'package:flutter/material.dart';

class CatalogAppBar extends StatelessWidget
    implements PreferredSizeWidget {

  final VoidCallback onLogout;

  const CatalogAppBar({
    super.key,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      title: const Text(
        'Mi Tienda',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.black87,
          fontSize: 21,
        ),
      ),
      actions: [
        IconButton(
          onPressed: onLogout,
          icon: const Icon(
            Icons.logout,
            color: Colors.black87,
          ),
          tooltip: 'Cerrar sesión',
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}