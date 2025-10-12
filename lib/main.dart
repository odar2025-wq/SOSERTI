import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:gestion_inventarios_soserti/firebase_options.dart';
import 'package:gestion_inventarios_soserti/config/router.dart';
import 'package:gestion_inventarios_soserti/config/theme.dart';
import 'package:gestion_inventarios_soserti/controladores/auth_controller.dart';
import 'package:gestion_inventarios_soserti/controladores/producto_controller.dart';
import 'package:gestion_inventarios_soserti/controladores/tema_controller.dart';
import 'package:gestion_inventarios_soserti/servicios/auth_service.dart';
import 'package:gestion_inventarios_soserti/servicios/firestore_service.dart';
import 'package:gestion_inventarios_soserti/servicios/seed_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => AuthService()),
        Provider<SeedService>(create: (_) => SeedService()),
        ChangeNotifierProvider<AuthController>(
          create: (context) => AuthController(
            context.read<AuthService>(),
            context.read<SeedService>(),
          ),
        ),
        Provider<FirestoreService>(create: (_) => FirestoreService()),
        ChangeNotifierProvider<ProductoController>(
          create: (context) => ProductoController(context.read<FirestoreService>()),
        ),
        ChangeNotifierProvider<TemaController>(create: (_) => TemaController()),
      ],
      child: Builder(
        builder: (context) {
          final authController = context.watch<AuthController>();
          final temaController = context.watch<TemaController>();
          final appRouter = createRouter(authController);

          return MaterialApp.router(
            title: 'Gestión de Inventarios SOSERTI',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: temaController.themeMode, 
            routerConfig: appRouter,
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}