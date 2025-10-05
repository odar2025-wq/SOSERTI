import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'dart:developer' as developer;

import 'firebase_options.dart';
import 'config/router.dart';
import 'servicios/auth_service.dart';
import 'servicios/firestore_service.dart';
import 'servicios/theme_provider.dart';
import 'servicios/datos_iniciales_service.dart';
import 'proveedores/inventario_provider.dart';
import 'proveedores/producto_provider.dart';
import 'config/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // CORRECCIÓN: Usar el nombre de método correcto
  try {
    final datosService = DatosInicialesService();
    await datosService.anadirDatosInicialesSiEsNecesario();
  } catch (e, s) {
    developer.log(
      'Error al inicializar los datos de prueba',
      name: 'main',
      error: e,
      stackTrace: s,
    );
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        Provider(create: (_) => FirestoreService()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProxyProvider<FirestoreService, InventarioProvider>(
          create: (context) => InventarioProvider(context.read<FirestoreService>()),
          update: (context, firestoreService, previous) => 
              previous ?? InventarioProvider(firestoreService),
        ),
        ChangeNotifierProxyProvider<FirestoreService, ProductoProvider>(
          create: (context) => ProductoProvider(context.read<FirestoreService>()),
          update: (context, firestoreService, previous) =>
              previous ?? ProductoProvider(firestoreService),
        ),
      ],
      child: Builder(
        builder: (context) {
          final router = createRouter(context);
          final themeProvider = Provider.of<ThemeProvider>(context);

          return MaterialApp.router(
            title: 'SOSERTI Inventario',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            routerConfig: router,
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
