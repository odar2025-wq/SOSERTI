import 'package:cloud_firestore/cloud_firestore.dart';

class Usuario {
  final String uid;
  final String email;
  final String nombre;
  final String rol;
  final String? fotoUrl;

  Usuario({
    required this.uid,
    required this.email,
    required this.nombre,
    required this.rol,
    this.fotoUrl,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'email': email,
      'nombre': nombre,
      'rol': rol,
      'fotoUrl': fotoUrl,
    };
  }

  factory Usuario.fromFirestore(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data()!;
    return Usuario(
      uid: snapshot.id,
      email: data['email'] ?? '',
      nombre: data['nombre'] ?? '',
      rol: data['rol'] ?? 'empleado',
      fotoUrl: data['fotoUrl'],
    );
  }
}
