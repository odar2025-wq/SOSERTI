import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gestion_inventarios_soserti/controladores/auth_controller.dart';
import 'package:gestion_inventarios_soserti/controladores/producto_controller.dart';
import 'package:gestion_inventarios_soserti/controladores/tema_controller.dart';
import 'package:gestion_inventarios_soserti/modelos/producto_modelo.dart';
import 'package:gestion_inventarios_soserti/modelos/usuario_modelo.dart';
import 'package:gestion_inventarios_soserti/vistas/productos/producto_dialog.dart';

class MainScaffold extends StatelessWidget {
  final Widget child;
  final int currentIndex;

  const MainScaffold(
      {super.key, required this.child, required this.currentIndex});

  static const List<String> _titles = ['Panel', 'Inventario', 'Historial','Asistente IA'];
  static const List<String> _routes = ['/app/panel', '/app/inventario', '/app/historial', '/app/asistente'];

  void _onTap(BuildContext context, int index) {
    if (GoRouter.of(context).routeInformationProvider.value.uri.toString() != _routes[index]) {
      context.go(_routes[index]);
    }
  }

  Future<void> _mostrarProductoDialog(BuildContext context) async {
    final productoController = context.read<ProductoController>();
    final resultado = await showDialog<Producto>(
      context: context,
      builder: (context) => const ProductoDialog(),
    );
    if (resultado != null) {
      await productoController.addProducto(resultado);
    }
  }

  Widget _buildDrawerHeader(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final theme = Theme.of(context);

    if (currentUser == null) {
      return UserAccountsDrawerHeader(
        accountName: Text('Usuario Desconocido', style: TextStyle(color: theme.colorScheme.onPrimaryContainer)),
        accountEmail: Text('No ha iniciado sesión', style: TextStyle(color: theme.colorScheme.onPrimaryContainer)),
        currentAccountPicture: CircleAvatar(
          backgroundColor: Colors.grey,
          child: Text('U', style: TextStyle(fontSize: 40.0, color: theme.colorScheme.onPrimary)),
        ),
        decoration: BoxDecoration(color: theme.colorScheme.primaryContainer),
      );
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('usuarios').doc(currentUser.uid).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
          return UserAccountsDrawerHeader(
            accountName: Text(currentUser.displayName ?? currentUser.email?.split('@')[0] ?? 'Usuario', style: TextStyle(color: theme.colorScheme.onPrimaryContainer)),
            accountEmail: Text(currentUser.email ?? 'Sin correo', style: TextStyle(color: theme.colorScheme.onPrimaryContainer)),
            currentAccountPicture: CircleAvatar(
              backgroundColor: theme.colorScheme.primary,
              child: Text(
                currentUser.email?.substring(0, 1).toUpperCase() ?? 'U',
                style: TextStyle(fontSize: 40.0, color: theme.colorScheme.onPrimary),
              ),
            ),
            decoration: BoxDecoration(color: theme.colorScheme.primaryContainer),
          );
        }

        final usuario = Usuario.fromFirestore(snapshot.data!);
        return UserAccountsDrawerHeader(
          accountName: Text(usuario.nombre, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: theme.colorScheme.onPrimaryContainer)),
          accountEmail: Text(usuario.email, style: TextStyle(color: theme.colorScheme.onPrimaryContainer)),
          currentAccountPicture: CircleAvatar(
            backgroundImage: (usuario.fotoUrl != null && usuario.fotoUrl!.isNotEmpty) 
              ? NetworkImage(usuario.fotoUrl!) 
              : null,
            backgroundColor: theme.colorScheme.primary,
            child: (usuario.fotoUrl == null || usuario.fotoUrl!.isEmpty) 
              ? Text(
                  usuario.nombre.substring(0, 1).toUpperCase(),
                  style: TextStyle(fontSize: 40.0, color: theme.colorScheme.onPrimary),
                )
              : null,
          ),
          decoration: BoxDecoration(color: theme.colorScheme.primaryContainer),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final temaController = Provider.of<TemaController>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[currentIndex]),
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Tema Claro',
            icon: const Icon(Icons.wb_sunny_outlined),
            onPressed: () => temaController.setTheme(ThemeMode.light),
          ),
          IconButton(
            tooltip: 'Tema Oscuro',
            icon: const Icon(Icons.nightlight_round_outlined),
            onPressed: () => temaController.setTheme(ThemeMode.dark),
          ),
          IconButton(
            tooltip: 'Tema del Sistema',
            icon: const Icon(Icons.settings_system_daydream_outlined),
            onPressed: () => temaController.setTheme(ThemeMode.system),
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: Drawer(
        child: Column(
          children: [
            _buildDrawerHeader(context),
            ListTile(
              leading: const Icon(Icons.dashboard_outlined),
              title: const Text('Panel'),
              selected: currentIndex == 0,
              onTap: () {
                Navigator.pop(context);
                _onTap(context, 0);
              },
            ),
            ListTile(
              leading: const Icon(Icons.inventory_2_outlined),
              title: const Text('Inventario'),
              selected: currentIndex == 1,
              onTap: () {
                Navigator.pop(context);
                _onTap(context, 1);
              },
            ),
            ListTile(
              leading: const Icon(Icons.history_outlined),
              title: const Text('Historial'),
              selected: currentIndex == 2,
              onTap: () {
                Navigator.pop(context);
                _onTap(context, 2);
              },
            ),
            ListTile(
              leading: const Icon(Icons.bubble_chart_outlined),
              title: const Text('Asistente IA'),
              selected: currentIndex == 3,
              onTap: () {
                Navigator.pop(context);
                _onTap(context, 3);
              },
            ),
            const Spacer(),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Cerrar Sesión'),
              onTap: () {
                Navigator.pop(context);
                context.read<AuthController>().signOut();
              },
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) => _onTap(context, index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Theme.of(context).colorScheme.onSurfaceVariant,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_rounded),
            label: 'Panel',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2_rounded),
            label: 'Inventario',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_rounded),
            label: 'Historial',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bubble_chart_rounded),
            label: 'Asistente IA',
          ),
        ],
      ),
      floatingActionButton: currentIndex == 1
          ? FloatingActionButton(
              onPressed: () => _mostrarProductoDialog(context),
              tooltip: 'Nuevo Producto',
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
