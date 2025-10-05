import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../servicios/auth_service.dart';
import '../vistas/scaffold_con_navbar.dart';
import '../vistas/login_vista.dart';
import '../vistas/catalogo_vista.dart';
import '../vistas/perfil_vista.dart';
import '../vistas/inventario_vista.dart';
import '../vistas/productos/add_edit_producto_vista.dart';
import '../vistas/productos/historial_producto_vista.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createRouter(BuildContext context) {
  final authService = Provider.of<AuthService>(context, listen: false);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/inventario', // CORREGIDO: La ruta inicial es /inventario
    refreshListenable: authService,
    redirect: (context, state) {
      final isLoggedIn = authService.usuario != null;
      final isLoggingIn = state.matchedLocation == '/login';

      if (!isLoggedIn && !isLoggingIn) return '/login';
      // CORREGIDO: Redirigir a /inventario en lugar de /home
      if (isLoggedIn && isLoggingIn) return '/inventario'; 
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        name: 'login', // Añadido nombre para claridad
        builder: (context, state) => const LoginVista(),
      ),

      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => ScaffoldConNavBar(child: child),
        routes: [
          GoRoute(
            path: '/catalogo',
            name: 'catalogo', // Añadido nombre
            pageBuilder: (context, state) => const NoTransitionPage(child: CatalogoVista()),
          ),
          GoRoute(
            path: '/inventario',
            name: 'inventario', // Añadido nombre para la ruta principal
            pageBuilder: (context, state) => const NoTransitionPage(child: InventarioVista()),
          ),
          GoRoute(
            path: '/perfil',
            name: 'perfil', // Añadido nombre
            pageBuilder: (context, state) => const NoTransitionPage(child: PerfilVista()),
          ),
        ],
      ),

      // Rutas que se muestran por encima del Shell (sin NavBar)
      GoRoute(
        path: '/productos/nuevo',
        name: 'add-producto',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AddEditProductoVista(),
      ),
      GoRoute(
        path: '/productos/editar/:id',
        name: 'edit-producto',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) { 
          return AddEditProductoVista(productoId: state.pathParameters['id']!);
        },
      ),
      GoRoute(
        path: '/productos/historial/:id',
        name: 'historial-producto',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          return HistorialProductoVista(productoId: state.pathParameters['id']!);
        },
      ),
    ],
  );
}
