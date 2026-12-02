import 'package:flutter/material.dart';

class CatalogAppBar extends StatelessWidget
    implements PreferredSizeWidget {

  final VoidCallback onLogout;
  final VoidCallback onSettings;
  final VoidCallback onChat;

  const CatalogAppBar({
    super.key,
    required this.onLogout,
    required this.onSettings,
    required this.onChat,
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
          onPressed: onChat,
          icon: const Icon(
            Icons.smart_toy_outlined,
            color: Color(0xFF287A55),
          ),
          tooltip: 'Asistente de compras',
        ),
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