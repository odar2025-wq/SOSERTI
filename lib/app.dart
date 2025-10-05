import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'servicios/theme_provider.dart';
import 'config/router.dart';
import 'config/theme.dart'; // Importamos la configuración del tema

class AppAgregada extends StatelessWidget {
  const AppAgregada({super.key});

  @override
  Widget build(BuildContext context) {
    final appRouter = createRouter(context);

    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp.router(
          title: 'SOSERTI Inventario',
          debugShowCheckedModeBanner: false,
          // Corregido: Usamos AppTheme para los temas
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themeMode, // El modo sí lo gestiona el provider
          routerConfig: appRouter,
        );
      },
    );
  }
}
