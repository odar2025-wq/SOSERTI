import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ScaffoldConNavBar extends StatelessWidget {
  final Widget child;

  const ScaffoldConNavBar({required this.child, super.key});

  int _calcularIndiceSeleccionado(BuildContext context) {
    final String location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/home')) {
      return 0;
    } 
    if (location.startsWith('/perfil')) {
      return 1;
    }
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        GoRouter.of(context).go('/home');
        break;
      case 1:
        GoRouter.of(context).go('/perfil');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt_outlined),
            label: 'Catálogo',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Perfil',
          ),
        ],
        currentIndex: _calcularIndiceSeleccionado(context),
        onTap: (index) => _onItemTapped(index, context),
      ),
    );
  }
}
