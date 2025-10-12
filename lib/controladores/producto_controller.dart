import 'dart:async';
import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:gestion_inventarios_soserti/modelos/movimiento_modelo.dart';
import 'package:gestion_inventarios_soserti/modelos/producto_modelo.dart';
import 'package:gestion_inventarios_soserti/servicios/firestore_service.dart';

class StockDistribution {
  final int adecuado;
  final int bajo;
  final int sinStock;

  StockDistribution({this.adecuado = 0, this.bajo = 0, this.sinStock = 0});
}

class ProductoController with ChangeNotifier {
  final FirestoreService _firestoreService;

  List<Producto> _productosTotales = [];
  List<Producto> _productosFiltrados = [];
  List<Movimiento> _historialProductoActual = [];

  bool _cargandoTotales = true;
  bool _cargandoFiltrados = true;
  bool _cargandoHistorial = true;

  FiltroStock? _filtroStockActivo;
  String _busquedaActual = '';

  StreamSubscription? _totalesSubscription;
  StreamSubscription? _filtradosSubscription;
  StreamSubscription? _historialSubscription;

  List<Producto> get productosFiltrados => _productosFiltrados;
  List<Movimiento> get historialProducto => _historialProductoActual;
  bool get cargandoFiltrados => _cargandoFiltrados;
  bool get cargandoHistorial => _cargandoHistorial;
  int get totalProductos => _productosTotales.length;
  FiltroStock? get filtroStockActivo => _filtroStockActivo;

  bool get cargandoTotales => _cargandoTotales;
  double get valorTotalInventario {
    if (_productosTotales.isEmpty) return 0.0;
    return _productosTotales.fold(
        0.0, (total, item) => total + (item.precio * item.existencias));
  }

  StockDistribution get distribucionStock {
    int adecuado = 0;
    int bajo = 0;
    int sinStock = 0;

    for (var producto in _productosTotales) {
      if (producto.existencias == 0) {
        sinStock++;
      } else if (producto.existencias > 0 && producto.existencias < 15) {
        bajo++;
      } else if (producto.existencias >= 15) {
        adecuado++;
      }
    }
    return StockDistribution(
        adecuado: adecuado, bajo: bajo, sinStock: sinStock);
  }

  List<Producto> get top3ProductosBajoStock {
    final conStockBajo = _productosTotales
        .where((p) => p.existencias > 0 && p.existencias < 15)
        .toList();
    conStockBajo.sort((a, b) => a.existencias.compareTo(b.existencias));
    return conStockBajo.take(3).toList();
  }

  List<Producto> get top3ProductosConMasMovimiento {
    final productosConMovimiento = List<Producto>.from(_productosTotales);
    productosConMovimiento.sort((a, b) => (b.totalEntradas + b.totalSalidas)
        .compareTo(a.totalEntradas + a.totalSalidas));
    return productosConMovimiento.take(3).toList();
  }

  ProductoController(this._firestoreService) {
    _escucharProductosTotales();
    _escucharProductosFiltrados();
  }

  @override
  void dispose() {
    _totalesSubscription?.cancel();
    _filtradosSubscription?.cancel();
    _historialSubscription?.cancel();
    super.dispose();
  }

  void _escucharProductosTotales() {
    _totalesSubscription =
        _firestoreService.getProductosStream().listen((productos) {
      _productosTotales = productos;
      _cargandoTotales = false;
      notifyListeners();
    });
  }

  void _escucharProductosFiltrados() {
    _cargandoFiltrados = true;
    notifyListeners();

    _filtradosSubscription?.cancel();
    _filtradosSubscription = _firestoreService
        .getProductosStream(
      filtroStock: _filtroStockActivo,
      busqueda: _busquedaActual,
    )
        .listen((productos) {
      _productosFiltrados = productos;
      _cargandoFiltrados = false;
      notifyListeners();
    }, onError: (error) {
      _cargandoFiltrados = false;
      notifyListeners();
    });
  }

  void escucharHistorialProducto(String productoId) {
    _cargandoHistorial = true;
    notifyListeners();

    _historialSubscription?.cancel();
    _historialSubscription = _firestoreService
        .getMovimientosPorProductoStream(productoId)
        .listen((movimientos) {
      _historialProductoActual = movimientos;
      _cargandoHistorial = false;
      notifyListeners();
    });
  }

  void dejarDeEscucharHistorial() {
    _historialSubscription?.cancel();
    _historialProductoActual = [];
    notifyListeners();
  }

  void actualizarFiltroStock(FiltroStock? nuevoFiltro) {
    if (_filtroStockActivo == nuevoFiltro) {
      _filtroStockActivo = null;
    } else {
      _filtroStockActivo = nuevoFiltro;
    }
    _escucharProductosFiltrados();
  }

  void actualizarBusqueda(String nuevaBusqueda) {
    _busquedaActual = nuevaBusqueda;
    _escucharProductosFiltrados();
  }

  Future<void> addProducto(Producto producto) async {
    await _firestoreService.addProducto(producto);
  }

  Future<void> updateProducto(Producto producto,
      {String? descripcionMovimiento}) async {
    if (producto.id == null) return;

    final productoOriginal = getProductoById(producto.id!);
    if (productoOriginal == null) {
      log('Error: Intentando actualizar un producto que no existe en la caché local.');
      return;
    }

    final diferencia = producto.existencias - productoOriginal.existencias;

    Producto productoFinal = producto;

    if (diferencia > 0) {
      productoFinal = productoFinal.copyWith(
        totalEntradas: productoOriginal.totalEntradas + diferencia.abs(),
        totalSalidas: productoOriginal.totalSalidas,
      );
    } else if (diferencia < 0) {
      productoFinal = productoFinal.copyWith(
        totalEntradas: productoOriginal.totalEntradas,
        totalSalidas: productoOriginal.totalSalidas + diferencia.abs(),
      );
    }

    await _firestoreService.updateProducto(productoFinal);

    if (diferencia != 0) {
      await _registrarMovimiento(
        productoId: producto.id!,
        productoNombre: producto.nombreProducto,
        cantidad: diferencia.abs(),
        stockResultante: producto.existencias,
        tipo: diferencia > 0 ? TipoMovimiento.entrada : TipoMovimiento.salida,
        descripcion: descripcionMovimiento ??
            (diferencia > 0 ? 'Entrada de stock' : 'Salida de stock'),
      );
    }
  }

  Future<void> deleteProducto(String productoId) async {
    final productoAEliminar = getProductoById(productoId);

    await _firestoreService.deleteProducto(productoId);

    if (productoAEliminar != null && productoAEliminar.existencias > 0) {
      await _registrarMovimiento(
        productoId: productoId,
        productoNombre: productoAEliminar.nombreProducto,
        tipo: TipoMovimiento.ajuste,
        cantidad: productoAEliminar.existencias,
        stockResultante: 0,
        descripcion: 'Ajuste por eliminación de producto.',
      );
    }
  }

  Producto? getProductoById(String productoId) {
    try {
      return _productosTotales.firstWhere((p) => p.id == productoId);
    } catch (e) {
      return null;
    }
  }

  Future<void> _registrarMovimiento({
    required String productoId,
    required String productoNombre,
    required int cantidad,
    required int stockResultante,
    required TipoMovimiento tipo,
    String? descripcion,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    String usuarioNombre = user.displayName ?? user.email ?? 'Sistema';

    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(user.uid)
          .get();
      if (userDoc.exists && userDoc.data()!.containsKey('nombre')) {
        usuarioNombre = userDoc.data()!['nombre'];
      }
    } catch (e) {
      log('No se pudo obtener el nombre de usuario desde Firestore',
          error: e, name: 'ProductoController');
    }

    final movimiento = Movimiento(
      productoId: productoId,
      productoNombre: productoNombre,
      tipo: tipo,
      cantidad: cantidad,
      stockResultante: stockResultante,
      fecha: Timestamp.now(),
      usuarioId: user.uid,
      usuarioNombre: usuarioNombre,
      descripcion: descripcion,
    );
    await _firestoreService.addMovimiento(movimiento);
  }
}
