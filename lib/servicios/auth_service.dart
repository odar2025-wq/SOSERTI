import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../modelos/usuario.dart';

class AuthService with ChangeNotifier {
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Usuario? _usuario;

  Usuario? get usuario => _usuario;
  Stream<Usuario?> get userStream => _auth.authStateChanges().asyncMap(_usuarioDesdeFirebase);

  AuthService() {
    userStream.listen((user) {
      _usuario = user;
      notifyListeners();
    });
  }

  Future<Usuario?> _usuarioDesdeFirebase(firebase_auth.User? user) async {
    if (user == null) return null;
    
    final userDoc = _db.collection('usuarios').doc(user.uid);
    final snapshot = await userDoc.get();

    if (snapshot.exists) {
      return Usuario.fromFirestore(snapshot);
    } else {
      String photoUrl = user.photoURL ?? _generateAvatarUrl(user.displayName ?? user.email ?? '');
      
      final nuevoUsuario = Usuario(
        uid: user.uid,
        correo: user.email ?? '',
        nombreCompleto: user.displayName ?? 'Usuario Anónimo',
        urlFoto: photoUrl,
        rol: 'Empleado', 
        fechaCreacion: Timestamp.now(),
      );
      await userDoc.set(nuevoUsuario.toFirestore());
      return nuevoUsuario;
    }
  }

  String _generateAvatarUrl(String name) {
    final formattedName = name.replaceAll(' ', '+');
    return 'https://ui-avatars.com/api/?name=$formattedName&background=random&color=fff&size=128';
  }

  Future<Usuario?> signInWithGoogle() async {
    try {
      // CORRECCIÓN: Usar GoogleSignIn.instance.authenticate()
      final GoogleSignInAccount googleUser = await GoogleSignIn.instance.authenticate();

      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      final firebase_auth.AuthCredential credential = firebase_auth.GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      await _auth.signInWithCredential(credential);
      
      _usuario = await _usuarioDesdeFirebase(_auth.currentUser);
      notifyListeners();
      return _usuario;

    } catch (e) {
      print('Error en signInWithGoogle: $e');
    }
    return null;
  }

  Future<Usuario?> registerWithEmail(String email, String password, String displayName) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      final user = userCredential.user;
      if (user != null) {
        await user.updateDisplayName(displayName);
        String photoUrl = _generateAvatarUrl(displayName);
        
        final nuevoUsuario = Usuario(
          uid: user.uid, 
          correo: email, 
          nombreCompleto: displayName, 
          urlFoto: photoUrl,
          rol: 'Empleado', 
          fechaCreacion: Timestamp.now(),
        );

        await _db.collection('usuarios').doc(user.uid).set(nuevoUsuario.toFirestore());
        _usuario = nuevoUsuario;
        notifyListeners();
        return _usuario;
      }
    } catch(e) {
      print(e);
    }
    return null;
  }

  Future<Usuario?> signInWithEmail(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
       _usuario = await _usuarioDesdeFirebase(_auth.currentUser);
       notifyListeners();
       return _usuario;
    } catch(e) {
      print(e);
    }
    return null;
  }

  Future<void> signOut() async {
    await GoogleSignIn.instance.signOut();
    await _auth.signOut();
    _usuario = null;
    notifyListeners();
  }
}
