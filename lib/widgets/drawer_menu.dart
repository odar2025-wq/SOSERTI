import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../servicios/auth_service.dart';
import '../../servicios/theme_provider.dart';

class DrawerMenu extends StatelessWidget {
  const DrawerMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    final themeProvider = context.read<ThemeProvider>();
    final usuario = authService.usuario;

    // Fallback para datos de usuario por si acaso
    final nombreCompleto = usuario?.nombreCompleto ?? 'Usuario'; // CORREGIDO
    final correo = usuario?.correo ?? 'cargando...'; // CORREGIDO
    final urlFoto = usuario?.urlFoto ?? ''; // CORREGIDO

    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(nombreCompleto, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), // CORREGIDO
            accountEmail: Text(correo), // CORREGIDO
            currentAccountPicture: CircleAvatar(
              radius: 38,
              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              backgroundImage: urlFoto.isNotEmpty ? NetworkImage(urlFoto) : null, // CORREGIDO
              child: urlFoto.isEmpty  // CORREGIDO
                  ? Text(nombreCompleto.isNotEmpty ? nombreCompleto[0] : '?', style: const TextStyle(fontSize: 30)) // CORREGIDO
                  : null,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                ListTile(leading: const Icon(Icons.dashboard_outlined), title: const Text('Catálogo'), onTap: () => context.go('/catalogo')),
                ListTile(leading: const Icon(Icons.inventory_2_outlined), title: const Text('Inventario'), onTap: () => context.go('/inventario')),
                const Divider(),
                ListTile(leading: const Icon(Icons.person_outline), title: const Text('Mi Perfil'), onTap: () => context.go('/perfil')),
                ListTile(leading: const Icon(Icons.settings_outlined), title: const Text('Configuración'), onTap: () {}),
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Modo Oscuro'),
                Switch(
                  value: themeProvider.themeMode == ThemeMode.dark,
                  onChanged: (_) => themeProvider.toggleTheme(),
                ),
              ],
            ),
          ),
          ListTile(
            leading: Icon(Icons.logout, color: Colors.red[600]),
            title: Text('Cerrar Sesión', style: TextStyle(color: Colors.red[600])),
            onTap: () async {
              await authService.signOut();
               context.go('/login');
            },
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
