import 'package:cloud_firestore/cloud_firestore.dart';
import '../modelos/movimiento_historial.dart';
import '../modelos/producto.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<Producto>> getProductos({Map<String, dynamic>? filtros, String? orderBy, bool? descending}) {
    Query<Map<String, dynamic>> query = _db.collection('productos');

    if (filtros != null) {
      filtros.forEach((key, value) {
        if (value != null && value != '') {
          switch (key) {
            case 'nombreProducto':
              if (value is String) {
                query = query.where('nombreProducto_lowercase', isGreaterThanOrEqualTo: value.toLowerCase()).where('nombreProducto_lowercase', isLessThanOrEqualTo: '${value.toLowerCase()}\uf8ff');
              }
              break;
            case 'categoria':
              query = query.where('categoria', isEqualTo: value);
              break;
            case 'marca':
              query = query.where('marca', isEqualTo: value);
              break;
          }
        }
      });
    }

    if (orderBy != null) {
      query = query.orderBy(orderBy, descending: descending ?? false);
    } else {
      query = query.orderBy('nombreProducto', descending: false);
    }

    return query.snapshots().map((snapshot) => 
      snapshot.docs.map((doc) => Producto.fromFirestore(doc)).toList()
    );
  }

  Stream<Producto> getProducto(String productoId) {
    return _db.collection('productos').doc(productoId).snapshots()
      .map((snapshot) => Producto.fromFirestore(snapshot));
  }

  Future<void> setProducto(Producto producto) {
    final options = SetOptions(merge: true); 
    return _db.collection('productos').doc(producto.id).set(producto.toFirestore(), options);
  }

  Future<void> deleteProducto(String productoId) {
    return _db.collection('productos').doc(productoId).delete();
  }

  Stream<List<MovimientoHistorial>> getHistorialProductoStream(String productoId) {
    return _db
        .collection('productos')
        .doc(productoId)
        .collection('historial')
        .orderBy('fechaHora', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MovimientoHistorial.fromFirestore(doc))
            .toList());
  }

  // --- MÉTODO RESTAURADO ---
  Future<void> addHistorialMovimiento(String productoId, MovimientoHistorial movimiento) {
    final docRef = _db.collection('productos').doc(productoId).collection('historial').doc(movimiento.id);
    return docRef.set(movimiento.toFirestore());
  }
  // --------------------------

  Future<void> ajustarStock({required String productoId, required String tipoMovimiento, required int cantidad, required String notas, required String idUsuario}) {
    return _db.runTransaction((transaction) async {
      final productoRef = _db.collection('productos').doc(productoId);
      final snapshot = await transaction.get(productoRef);

      if (!snapshot.exists) {
        throw Exception("El producto ya no existe.");
      }

      final producto = Producto.fromFirestore(snapshot);
      int nuevaCantidad;
      int cantidadCambiada;

      if (tipoMovimiento == 'Entrada') {
        nuevaCantidad = producto.existencias + cantidad;
        cantidadCambiada = cantidad;
      } else if (tipoMovimiento == 'Salida') {
        if (producto.existencias < cantidad) {
          throw Exception('Stock insuficiente.');
        }
        nuevaCantidad = producto.existencias - cantidad;
        cantidadCambiada = -cantidad;
      } else { // Ajuste
        nuevaCantidad = cantidad;
        cantidadCambiada = cantidad - producto.existencias;
      }

      transaction.update(productoRef, {'existencias': nuevaCantidad});

      final historialRef = productoRef.collection('historial').doc();
      final movimiento = MovimientoHistorial(
        id: historialRef.id,
        fechaHora: Timestamp.now(),
        tipo: tipoMovimiento,
        cantidadCambiada: cantidadCambiada,
        nuevaCantidad: nuevaCantidad,
        notas: notas,
        idUsuario: idUsuario,
      );
      transaction.set(historialRef, movimiento.toFirestore());
    });
  }
}
