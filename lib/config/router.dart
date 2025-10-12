import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gestion_inventarios_soserti/controladores/auth_controller.dart';
import 'package:gestion_inventarios_soserti/vistas/auth/auth_gate.dart';
import 'package:gestion_inventarios_soserti/vistas/auth/login_vista.dart';
import 'package:gestion_inventarios_soserti/vistas/home/main_scaffold.dart';
import 'package:gestion_inventarios_soserti/vistas/home/panel_vista.dart';
import 'package:gestion_inventarios_soserti/vistas/movimientos/movimientos_vista.dart';
import 'package:gestion_inventarios_soserti/vistas/productos/productos_vista.dart';
import 'package:gestion_inventarios_soserti/vistas/ia/asistente_ia_vista.dart';
import 'package:gestion_inventarios_soserti/vistas/productos/producto_detalle_vista.dart';
import 'package:gestion_inventarios_soserti/vistas/splash_vista.dart';

GoRouter createRouter(AuthController authController) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: authController,
    redirect: (BuildContext context, GoRouterState state) {
      final bool loggedIn = authController.logueado;
      final String location = state.uri.toString();

      final bool isLoginRoute = location == '/login';
      final bool isSplash = location == '/';

      if (!loggedIn && !isLoginRoute && !isSplash) {
        return '/login';
      }

      if (loggedIn && (isLoginRoute || isSplash)) {
        return '/app/panel';
      }

      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashVista(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginVista(),
      ),
      GoRoute(
        path: '/auth_gate',
        builder: (context, state) => const AuthGate(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          final int currentIndex = switch (state.matchedLocation) {
            var s when s.startsWith('/app/panel') => 0,
            var s when s.startsWith('/app/inventario') => 1,
            var s when s.startsWith('/app/historial') => 2,
            var s when s.startsWith('/app/asistente') => 3,
            _ => 0,
          };
          return MainScaffold(
            currentIndex: currentIndex,
            child: child,
          );
        },
        routes: <RouteBase>[
          GoRoute(
            path: '/app/panel',
            builder: (context, state) => const PanelVista(),
          ),
          GoRoute(
            path: '/app/inventario',
            builder: (context, state) => const ProductosVista(),
            routes: [
              GoRoute(
                path: 'producto/:id',
                builder: (context, state) {
                  final String id = state.pathParameters['id']!;
                  return ProductoDetalleVista(productoId: id);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/app/historial',
            builder: (context, state) => const MovimientosVista(),
          ),
          GoRoute(
            path: '/app/asistente',
            builder: (context, state) => const AsistenteIAVista(),
          ),
        ],
      ),
    ],
  );
}
