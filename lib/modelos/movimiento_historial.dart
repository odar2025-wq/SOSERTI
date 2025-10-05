import 'package:cloud_firestore/cloud_firestore.dart';

class MovimientoHistorial {
  final String id;
  final Timestamp fechaHora;
  final String tipo;
  final int cantidadCambiada;
  final int nuevaCantidad;
  final String notas;
  final String idUsuario;

  MovimientoHistorial({
    required this.id,
    required this.fechaHora,
    required this.tipo,
    required this.cantidadCambiada,
    required this.nuevaCantidad,
    required this.notas,
    required this.idUsuario,
  });

  // 1. REFACTOR: Constructor factory mejorado con tipado estricto y manejo de nulos.
  factory MovimientoHistorial.fromFirestore(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data();
    if (data == null) {
      throw StateError('¡Snapshot de Firestore para MovimientoHistorial está vacío!');
    }

    return MovimientoHistorial(
      id: snapshot.id,
      fechaHora: data['fechaHora'] as Timestamp,
      tipo: data['tipo'] as String? ?? 'N/A',
      cantidadCambiada: data['cantidadCambiada'] as int? ?? 0,
      nuevaCantidad: data['nuevaCantidad'] as int? ?? 0,
      notas: data['notas'] as String? ?? '',
      idUsuario: data['idUsuario'] as String? ?? 'desconocido',
    );
  }

  // 2. REFACTOR: Renombrado de toMap a toFirestore por consistencia.
  Map<String, dynamic> toFirestore() {
    return {
      'fechaHora': fechaHora,
      'tipo': tipo,
      'cantidadCambiada': cantidadCambiada,
      'nuevaCantidad': nuevaCantidad,
      'notas': notas,
      'idUsuario': idUsuario,
    };
  }
}
