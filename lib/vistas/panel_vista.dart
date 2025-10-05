import 'package:flutter/material.dart';
import '../widgets/drawer_menu.dart';

class PanelVista extends StatelessWidget {
  const PanelVista({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Panel de Control'),
      ),
      drawer: DrawerMenu(),
      body: Center(
        child: Text('Bienvenido al Panel de Control'),
      ),
    );
  }
}
