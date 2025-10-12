import 'package:cloud_firestore/cloud_firestore.dart';

class Producto {
  final String? id;
  final String nombreProducto;
  final String sku;
  final String descripcion;
  final int existencias;
  final double precio;
  final String? urlImagen;
  final String categoria;
  final String proveedor;
  final int totalEntradas;
  final int totalSalidas;
  final List<String> keywords;

  Producto({
    this.id,
    required this.nombreProducto,
    required this.sku,
    required this.descripcion,
    required this.existencias,
    required this.precio,
    this.urlImagen,
    required this.categoria,
    required this.proveedor,
    this.totalEntradas = 0,
    this.totalSalidas = 0,
  }) : keywords = _generarKeywords([
          nombreProducto,
          sku,
          descripcion,
          categoria,
          proveedor,
        ]);

  static List<String> _generarKeywords(List<String> campos) {
    final List<String> keywords = [];
    for (final campo in campos) {
      final List<String> palabras = campo.toLowerCase().split(' ');
      for (final palabra in palabras) {
        if (palabra.isNotEmpty) {
          for (int i = 1; i <= palabra.length; i++) {
            keywords.add(palabra.substring(0, i));
          }
        }
      }
    }
    return keywords.toSet().toList();
  }

  Producto copyWith({
    String? id,
    String? nombreProducto,
    String? sku,
    String? descripcion,
    int? existencias,
    double? precio,
    String? urlImagen,
    String? categoria,
    String? proveedor,
    int? totalEntradas,
    int? totalSalidas,
  }) {
    return Producto(
      id: id ?? this.id,
      nombreProducto: nombreProducto ?? this.nombreProducto,
      sku: sku ?? this.sku,
      descripcion: descripcion ?? this.descripcion,
      existencias: existencias ?? this.existencias,
      precio: precio ?? this.precio,
      urlImagen: urlImagen ?? this.urlImagen,
      categoria: categoria ?? this.categoria,
      proveedor: proveedor ?? this.proveedor,
      totalEntradas: totalEntradas ?? this.totalEntradas,
      totalSalidas: totalSalidas ?? this.totalSalidas,
    );
  }

  factory Producto.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Producto(
      id: doc.id,
      nombreProducto: data['nombreProducto'] ?? '',
      sku: data['sku'] ?? '',
      descripcion: data['descripcion'] ?? data['descripcionProducto'] ?? '',
      existencias: (data['existencias'] ?? 0).toInt(),
      precio: (data['precio'] ?? 0.0).toDouble(),
      urlImagen: data['urlImagen'],
      categoria: data['categoria'] ?? '',
      proveedor: data['proveedor'] ?? data['marca'] ?? '',
      totalEntradas: (data['totalEntradas'] ?? 0).toInt(),
      totalSalidas: (data['totalSalidas'] ?? 0).toInt(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'nombreProducto': nombreProducto,
      'sku': sku,
      'descripcion': descripcion,
      'existencias': existencias,
      'precio': precio,
      'urlImagen': urlImagen,
      'categoria': categoria,
      'proveedor': proveedor,
      'totalEntradas': totalEntradas,
      'totalSalidas': totalSalidas,
      'keywords': keywords,
    };
  }
}
