import 'package:flutter/material.dart';

class CatalogAppBar extends StatelessWidget
    implements PreferredSizeWidget {

  final VoidCallback onLogout;
  final VoidCallback onSettings;

  const CatalogAppBar({
    super.key,
    required this.onLogout,
    required this.onSettings,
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
          onPressed: onSettings,
          icon: const Icon(
            Icons.settings,
            color: Colors.black87,
          ),
          tooltip: 'Configuración',
        ),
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