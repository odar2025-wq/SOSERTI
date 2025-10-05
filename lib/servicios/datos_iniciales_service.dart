import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../modelos/usuario.dart' as modelo_usuario;
import '../modelos/producto.dart';

class DatosInicialesService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> anadirDatosInicialesSiEsNecesario() async {
    final snapshot = await _db.collection('productos').limit(1).get();
    if (snapshot.docs.isEmpty) {
      if (kDebugMode) {
        print(
          "No se encontraron datos iniciales. Creando usuarios y productos de tecnología de prueba...",
        );
      }
      await _crearUsuariosIniciales();
      await _crearCategoriasYProductosIniciales();
      if (kDebugMode) {
        print("Datos iniciales creados con éxito.");
      }
    } else {
      if (kDebugMode) {
        print("Los datos iniciales ya existen. No se realizarán cambios.");
      }
    }
  }

  Future<void> _crearUsuariosIniciales() async {
    try {
      UserCredential adminCred = await _auth.createUserWithEmailAndPassword(
        email: 'admin@soserti.com',
        password: 'password123',
      );
      modelo_usuario.Usuario admin = modelo_usuario.Usuario(
        uid: adminCred.user!.uid,
        nombreCompleto: 'Admin Principal',
        correo: 'admin@soserti.com',
        urlFoto: '',
        rol: 'Administrador',
        fechaCreacion: Timestamp.now(),
      );
      await _db.collection('usuarios').doc(admin.uid).set(admin.toFirestore());

      UserCredential empleadoCred = await _auth.createUserWithEmailAndPassword(
        email: 'empleado1@soserti.com',
        password: 'password123',
      );
      modelo_usuario.Usuario empleado = modelo_usuario.Usuario(
        uid: empleadoCred.user!.uid,
        nombreCompleto: 'Empleado 1',
        correo: 'empleado1@soserti.com',
        urlFoto: '',
        rol: 'Empleado',
        fechaCreacion: Timestamp.now(),
      );
      await _db
          .collection('usuarios')
          .doc(empleado.uid)
          .set(empleado.toFirestore());

      if (kDebugMode) print("Usuarios iniciales creados con éxito.");
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        if (kDebugMode) {
          print("Los usuarios de prueba ya existen en Firebase Auth.");
        }
      } else {
        if (kDebugMode) print("Error creando usuarios iniciales: $e");
      }
      await _auth.signOut();
    } catch (e) {
      if (kDebugMode) print('Error inesperado al crear usuarios: $e');
      await _auth.signOut();
    }
  }

  Future<void> _crearCategoriasYProductosIniciales() async {
    final batch = _db.batch();

    final categoriaData = {
      'id': 'cat_tec',
      'nombre': 'Tecnología',
      'descripcion':
          'Dispositivos, componentes y accesorios de última generación.',
    };
    batch.set(
      _db.collection('categorias').doc(categoriaData['id']),
      categoriaData,
    );

    final productosTecnologia = [
      Producto(
        id: 'prod_001',
        nombreProducto: 'Auriculares Sony WH-1000XM5',
        descripcionProducto:
            'Auriculares inalámbricos con cancelación de ruido, líderes en la industria.',
        precio: 1800.00,
        existencias: 70,
        sku: 'SN-XM5-BLK',
        categoria: 'Electrónicos',
        marca: 'Sony',
        urlImagen: 'placeholder_avatar.png',
      ),
      Producto(
        id: 'prod_002',
        nombreProducto: 'Laptop Gamer Alienware M16',
        descripcionProducto:
            'Potencia extrema para juegos con procesador Intel Core i9 y NVIDIA RTX 4070.',
        precio: 9500.00,
        existencias: 15,
        sku: 'AW-M16-4070',
        categoria: 'Tecnología',
        marca: 'Alienware',
        urlImagen: 'placeholder_avatar.png',
      ),
      Producto(
        id: 'prod_003',
        nombreProducto: 'Monitor Curvo Samsung Odyssey G9',
        descripcionProducto:
            'Monitor gaming de 49 pulgadas, Dual QHD, 240Hz y 1ms de respuesta.',
        precio: 6200.00,
        existencias: 10,
        sku: 'SM-G95T',
        categoria: 'Tecnología',
        marca: 'Samsung',
        urlImagen: 'placeholder_avatar.png',
      ),
      Producto(
        id: 'prod_004',
        nombreProducto: 'Mouse Logitech G Pro X Superlight',
        descripcionProducto:
            'Ratón inalámbrico ultraligero diseñado para profesionales de eSports.',
        precio: 550.00,
        existencias: 100,
        sku: 'LG-GPX-SL',
        categoria: 'Tecnología',
        marca: 'Logitech',
        urlImagen: 'placeholder_avatar.png',
      ),
      Producto(
        id: 'prod_005',
        nombreProducto: 'Teclado Mecánico Corsair K100 RGB',
        descripcionProducto:
            'Teclado óptico-mecánico con tecnología Corsair AXON Hyper-Processing.',
        precio: 980.00,
        existencias: 45,
        sku: 'CS-K100-RGB',
        categoria: 'Tecnología',
        marca: 'Corsair',
        urlImagen: 'placeholder_avatar.png',
      ),
      Producto(
        id: 'prod_006',
        nombreProducto: 'Webcam Razer Kiyo Pro',
        descripcionProducto:
            'Cámara web Full HD 1080p a 60 FPS con sensor de luz adaptativo.',
        precio: 750.00,
        existencias: 60,
        sku: 'RZ-KIYO-PRO',
        categoria: 'Tecnología',
        marca: 'Razer',
        urlImagen: 'placeholder_avatar.png',
      ),
      Producto(
        id: 'prod_007',
        nombreProducto: 'SSD NVMe Samsung 980 Pro 2TB',
        descripcionProducto:
            'Unidad de estado sólido PCIe 4.0 para velocidades de lectura/escritura de hasta 7,000/5,000 MB/s.',
        precio: 1200.00,
        existencias: 80,
        sku: 'SM-980PRO-2T',
        categoria: 'Tecnología',
        marca: 'Samsung',
        urlImagen: 'placeholder_avatar.png',
      ),
      Producto(
        id: 'prod_008',
        nombreProducto: 'Router Wi-Fi 6E Asus ROG Rapture GT-AXE11000',
        descripcionProducto:
            'Router tribanda gaming con la nueva banda de 6 GHz para conexiones más rápidas y sin interferencias.',
        precio: 2500.00,
        existencias: 25,
        sku: 'AS-GT-AXE11K',
        categoria: 'Tecnología',
        marca: 'Asus',
        urlImagen: 'placeholder_avatar.png',
      ),
      Producto(
        id: 'prod_009',
        nombreProducto: 'Tarjeta Gráfica NVIDIA GeForce RTX 4090',
        descripcionProducto:
            'La GPU definitiva para jugadores y creadores con la arquitectura Ada Lovelace.',
        precio: 8500.00,
        existencias: 5,
        sku: 'NV-RTX-4090',
        categoria: 'Tecnología',
        marca: 'NVIDIA',
        urlImagen: 'placeholder_avatar.png',
      ),
      Producto(
        id: 'prod_010',
        nombreProducto: 'Silla Gamer Secretlab Titan Evo 2022',
        descripcionProducto:
            'Silla ergonómica con soporte lumbar ajustable y materiales de primera calidad.',
        precio: 2100.00,
        existencias: 35,
        sku: 'SL-TTEVO22',
        categoria: 'Tecnología',
        marca: 'Secretlab',
        urlImagen: 'placeholder_avatar.png',
      ),
    ];

    for (var prod in productosTecnologia) {
      batch.set(_db.collection('productos').doc(prod.id), prod.toFirestore());
    }

    await batch.commit();
  }
}
