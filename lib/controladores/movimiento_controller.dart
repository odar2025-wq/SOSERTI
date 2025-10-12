import 'dart:async';
import 'package:flutter/material.dart';
import 'package:gestion_inventarios_soserti/modelos/movimiento_modelo.dart';
import 'package:gestion_inventarios_soserti/servicios/firestore_service.dart';

class MovimientoController with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  List<Movimiento> _movimientos = [];
  StreamSubscription<List<Movimiento>>? _movimientosSubscription;

  bool _cargando = false;

  List<Movimiento> get movimientos => _movimientos;
  bool get cargando => _cargando;

  MovimientoController() {
    _fetchMovimientos();
  }

  void _fetchMovimientos() {
    _cargando = true;
    notifyListeners();

    _movimientosSubscription?.cancel();
    _movimientosSubscription = _firestoreService.getMovimientosStream().listen((movimientos) {
      _movimientos = movimientos;
      _cargando = false;
      notifyListeners();
    }, onError: (error) {
      _cargando = false;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _movimientosSubscription?.cancel();
    super.dispose();
  }
}
