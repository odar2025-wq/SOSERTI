import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gestion_inventarios_soserti/modelos/movimiento_modelo.dart';
import 'package:gestion_inventarios_soserti/modelos/producto_modelo.dart';

enum FiltroStock {
  stockAdecuado,
  bajoStock,
  sinStock,
}

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  late final CollectionReference<Producto> _productosRef;
  late final CollectionReference<Movimiento> _movimientosRef;

  FirestoreService() {
    _productosRef = _db.collection('productos').withConverter<Producto>(
          fromFirestore: (snapshot, _) => Producto.fromFirestore(snapshot),
          toFirestore: (producto, _) => producto.toFirestore(),
        );
    _movimientosRef = _db.collection('movimientos').withConverter<Movimiento>(
          fromFirestore: (snapshot, _) => Movimiento.fromFirestore(snapshot),
          toFirestore: (movimiento, _) => movimiento.toFirestore(),
        );
  }

  Stream<List<Producto>> getProductosStream({
    FiltroStock? filtroStock,
    String? busqueda,
  }) {
    Query<Producto> query = _productosRef;

    if (filtroStock != null) {
      switch (filtroStock) {
        case FiltroStock.stockAdecuado:
          query = query.where('existencias', isGreaterThanOrEqualTo: 15);
          break;
        case FiltroStock.bajoStock:
          query = query.where('existencias', isGreaterThan: 0, isLessThan: 15);
          break;
        case FiltroStock.sinStock:
          query = query.where('existencias', isEqualTo: 0);
          break;
      }
    }

    query = query.orderBy('nombreProducto');

    return query.snapshots().map((snapshot) {
      var productos = snapshot.docs.map((doc) => doc.data()).toList();

      if (busqueda != null && busqueda.isNotEmpty) {
        final palabrasBusqueda = busqueda.toLowerCase().split(' ').where((p) => p.isNotEmpty).toList();
        if (palabrasBusqueda.isNotEmpty) {
          productos = productos.where((producto) {
            return palabrasBusqueda.every((palabra) => producto.keywords.contains(palabra));
          }).toList();
        }
      }
      return productos;

    }).handleError((error) {
      log(
        '¡Error de Firestore al obtener productos!',
        error: error,
        name: 'FirestoreService',
      );
      return <Producto>[];
    });
  }

  Future<void> addProducto(Producto producto) async {
    try {
      await _productosRef.add(producto);
    } catch (e) {
      log('Error al añadir producto: ', error: e);
    }
  }

  Future<void> updateProducto(Producto producto) async {
    try {
      await _productosRef.doc(producto.id).update(producto.toFirestore());
    } catch (e) {
      log('Error al actualizar producto: ', error: e);
    }
  }

  Future<void> deleteProducto(String id) async {
    await _productosRef.doc(id).delete();
  }

  Stream<List<Movimiento>> getMovimientosStream() {
    return _movimientosRef
        .orderBy('fecha', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => doc.data()).toList();
    });
  }

  Stream<List<Movimiento>> getMovimientosPorProductoStream(String productoId) {
    return _movimientosRef
        .where('productoId', isEqualTo: productoId)
        .orderBy('fecha', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  Future<void> addMovimiento(Movimiento movimiento) async {
    await _movimientosRef.add(movimiento);
  }
}
