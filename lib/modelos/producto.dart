import 'package:cloud_firestore/cloud_firestore.dart';

class Producto {
  final String id;
  final String nombreProducto;
  final String descripcionProducto;
  final double precio;
  final int existencias;
  final String sku;
  final String categoria;
  final String marca;
  final String urlImagen;
  final String nombreProductoLowercase; // Campo para búsqueda

  Producto({
    required this.id,
    required this.nombreProducto,
    required this.descripcionProducto,
    required this.precio,
    required this.existencias,
    required this.sku,
    required this.categoria,
    required this.marca,
    required this.urlImagen,
  }) : nombreProductoLowercase = nombreProducto.toLowerCase();

  Map<String, dynamic> toFirestore() {
    return {
      'nombreProducto': nombreProducto,
      'descripcionProducto': descripcionProducto,
      'precio': precio,
      'existencias': existencias,
      'sku': sku,
      'categoria': categoria,
      'marca': marca,
      'urlImagen': urlImagen,
      'nombreProducto_lowercase': nombreProducto.toLowerCase(), // Asegurarse de que siempre esté actualizado
    };
  }

  factory Producto.fromFirestore(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data();
    // Proporcionar valores predeterminados más robustos
    return Producto(
      id: snapshot.id,
      nombreProducto: data?['nombreProducto'] as String? ?? '',
      descripcionProducto: data?['descripcionProducto'] as String? ?? '',
      precio: (data?['precio'] as num?)?.toDouble() ?? 0.0,
      existencias: (data?['existencias'] as num?)?.toInt() ?? 0,
      sku: data?['sku'] as String? ?? '',
      categoria: data?['categoria'] as String? ?? '',
      marca: data?['marca'] as String? ?? '',
      urlImagen: data?['urlImagen'] as String? ?? '',
    );
  }

  Producto copyWith({
    String? id,
    String? nombreProducto,
    String? descripcionProducto,
    double? precio,
    int? existencias,
    String? sku,
    String? categoria,
    String? marca,
    String? urlImagen,
  }) {
    return Producto(
      id: id ?? this.id,
      nombreProducto: nombreProducto ?? this.nombreProducto,
      descripcionProducto: descripcionProducto ?? this.descripcionProducto,
      precio: precio ?? this.precio,
      existencias: existencias ?? this.existencias,
      sku: sku ?? this.sku,
      categoria: categoria ?? this.categoria,
      marca: marca ?? this.marca,
      urlImagen: urlImagen ?? this.urlImagen,
    );
  }
}
