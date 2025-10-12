import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gestion_inventarios_soserti/servicios/seed_service.dart';
import 'package:provider/provider.dart';

class SplashVista extends StatefulWidget {
  const SplashVista({super.key});

  @override
  State<SplashVista> createState() => _SplashVistaState();
}

class _SplashVistaState extends State<SplashVista> {
  @override
  void initState() {
    super.initState();
    _inicializarApp();
  }

  Future<void> _inicializarApp() async {
    // Primero, ejecuta la migración de datos.
    final seedService = context.read<SeedService>();
    await seedService.recalculateTotalsMigration();
    
    // Espera un momento para mostrar el splash
    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      context.go('/auth');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image(image: AssetImage('assets/images/Logo.png')),
              SizedBox(height: 20),
              CircularProgressIndicator(),
              SizedBox(height: 20),
              Text('Inicializando y verificando datos...'),
            ],
          ),
        ),
      ),
    );
  }
}
