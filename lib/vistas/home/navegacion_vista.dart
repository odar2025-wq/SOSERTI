import 'package:flutter/material.dart';
import 'package:gestion_inventarios_soserti/vistas/home/home_vista.dart';
import 'package:gestion_inventarios_soserti/vistas/home/panel_vista.dart';
import 'package:gestion_inventarios_soserti/vistas/movimientos/movimientos_vista.dart';

class NavegacionVista extends StatefulWidget {
  const NavegacionVista({super.key});

  @override
  State<NavegacionVista> createState() => _NavegacionVistaState();
}

class _NavegacionVistaState extends State<NavegacionVista> {
  int _selectedIndex = 0;

  static const List<Widget> _widgetOptions = <Widget>[
    PanelVista(),
    HomeVista(),
    MovimientosVista(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _widgetOptions,
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Panel',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt_outlined),
            activeIcon: Icon(Icons.list_alt),
            label: 'Productos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history),
            label: 'Historial',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
