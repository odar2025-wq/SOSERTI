import 'package:cloud_firestore/cloud_firestore.dart';

class Usuario {
  final String uid;
  final String correo;
  final String nombreCompleto;
  final String urlFoto;
  final String rol;
  final Timestamp fechaCreacion;

  Usuario({
    required this.uid,
    required this.correo,
    required this.nombreCompleto,
    required this.urlFoto,
    required this.rol,
    required this.fechaCreacion,
  });

  factory Usuario.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Usuario(
      uid: doc.id,
      correo: data['correo'] ?? '',
      nombreCompleto: data['nombreCompleto'] ?? '',
      urlFoto: data['urlFoto'] ?? '',
      rol: data['rol'] ?? 'Empleado',
      fechaCreacion: data['fechaCreacion'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'correo': correo,
      'nombreCompleto': nombreCompleto,
      'urlFoto': urlFoto,
      'rol': rol,
      'fechaCreacion': fechaCreacion,
    };
  }
}
