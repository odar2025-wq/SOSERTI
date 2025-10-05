import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../modelos/producto.dart';
import '../servicios/firestore_service.dart'; // Importar el servicio

class ProductoProvider with ChangeNotifier {
  final FirestoreService _firestoreService;

  // Stream de productos para el catálogo general.
  // No aplicamos filtros aquí para mostrar todos los productos.
  late Stream<List<Producto>> _productosStream;

  ProductoProvider(this._firestoreService) {
    _productosStream = _firestoreService.getProductos();
  }

  // Getter público para que la UI pueda acceder al stream.
  Stream<List<Producto>> get productosStream => _productosStream;

  // Aquí se podrían añadir en el futuro métodos de filtrado 
  // específicos para el catálogo si fueran necesarios.
  // Por ejemplo, un filtro de "novedades" o "más vendidos".
}
