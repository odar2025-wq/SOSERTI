import 'package:cloud_firestore/cloud_firestore.dart';

enum TipoMovimiento { entrada, salida, ajuste }

class Movimiento {
  final String? id;
  final String productoId;
  final String productoNombre; 
  final TipoMovimiento tipo;
  final int cantidad; 
  final int stockResultante; 
  final Timestamp fecha;
  final String usuarioId;
  final String usuarioNombre; 
  final String? descripcion; 

  Movimiento({
    this.id,
    required this.productoId,
    required this.productoNombre,
    required this.tipo,
    required this.cantidad,
    required this.stockResultante,
    required this.fecha,
    required this.usuarioId,
    required this.usuarioNombre,
    this.descripcion,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'productoId': productoId,
      'productoNombre': productoNombre,
      'tipo': tipo.name, 
      'cantidad': cantidad,
      'stockResultante': stockResultante,
      'fecha': fecha,
      'usuarioId': usuarioId,
      'usuarioNombre': usuarioNombre,
      'descripcion': descripcion,
    };
  }

  factory Movimiento.fromFirestore(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data()!;
    return Movimiento(
      id: snapshot.id,
      productoId: data['productoId'] ?? '',
      productoNombre: data['productoNombre'] ?? '',
      tipo: TipoMovimiento.values.firstWhere(
        (e) => e.name == data['tipo'], 
        orElse: () => TipoMovimiento.ajuste
      ),
      cantidad: data['cantidad'] ?? 0,
      stockResultante: data['stockResultante'] ?? 0,
      fecha: data['fecha'] ?? Timestamp.now(),
      usuarioId: data['usuarioId'] ?? '',
      usuarioNombre: data['usuarioNombre'] ?? '',
      descripcion: data['descripcion'],
    );
  }
}
