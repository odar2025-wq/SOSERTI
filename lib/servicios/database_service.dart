import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../modelos/producto.dart';
import '../modelos/usuario.dart';
import '../modelos/movimiento_historial.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  var uuid = Uuid();

  Future<void> prepopulateDatabase() async {
    final productosSnapshot = await _db.collection('productos').get();
    if (productosSnapshot.docs.isEmpty) {
      await _addInitialProducts();
    }

    final usuariosSnapshot = await _db.collection('usuarios').get();
    if (usuariosSnapshot.docs.isEmpty) {
      await _addInitialUsers();
    }
  }

  Future<void> _addInitialProducts() async {
    final productos = [
      Producto(id: 'PROD_001', nombreProducto: 'Portátil Pro 15', sku: 'PP15-2023', descripcionProducto: 'Portátil de alto rendimiento', existencias: 50, precio: 1500.00, urlImagen: '', categoria: 'Electrónica', marca: 'TechCorp'),
      Producto(id: 'PROD_002', nombreProducto: 'Suite Ofimática Pro', sku: 'SOP-2023', descripcionProducto: 'Software de oficina', existencias: 100, precio: 300.00, urlImagen: '', categoria: 'Software', marca: 'SoftCorp'),
      Producto(id: 'PROD_003', nombreProducto: 'Impresora Láser', sku: 'IL-2023', descripcionProducto: 'Impresora para oficina', existencias: 30, precio: 400.00, urlImagen: '', categoria: 'Oficina', marca: 'PrintCorp'),
      // ... (el resto de los productos)
    ];

    for (var producto in productos) {
      await _db.collection('productos').doc(producto.id).set(producto.toFirestore());
      await _addInitialHistory(producto.id, producto.existencias);
    }
  }

  Future<void> _addInitialUsers() async {
    final usuarios = [
      Usuario(uid: 'USER_001', nombreCompleto: 'Admin Principal', correo: 'admin@soserti.com', urlFoto: '', rol: 'Administrador', fechaCreacion: Timestamp.now()),
      Usuario(uid: 'USER_002', nombreCompleto: 'Empleado 1', correo: 'empleado1@soserti.com', urlFoto: '', rol: 'Empleado', fechaCreacion: Timestamp.now()),
    ];

    for (var usuario in usuarios) {
      await _db.collection('usuarios').doc(usuario.uid).set(usuario.toFirestore());
    }
  }

  Future<void> _addInitialHistory(String productoId, int existencias) async {
    final historial = [
      MovimientoHistorial(id: uuid.v4(), fechaHora: Timestamp.now(), tipo: 'Creación inicial', cantidadCambiada: existencias, nuevaCantidad: existencias, notas: 'Carga inicial de datos', idUsuario: 'USER_001'),
      MovimientoHistorial(id: uuid.v4(), fechaHora: Timestamp.now(), tipo: 'Venta', cantidadCambiada: -5, nuevaCantidad: existencias - 5, notas: 'Venta a cliente', idUsuario: 'USER_002'),
    ];

    for (var movimiento in historial) {
      // CORRECCIÓN: Se utiliza el método correcto toFirestore() que refactorizamos previamente.
      await _db.collection('productos').doc(productoId).collection('historial').doc(movimiento.id).set(movimiento.toFirestore());
    }
  }
}
