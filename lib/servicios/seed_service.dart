import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:gestion_inventarios_soserti/modelos/movimiento_modelo.dart';
import 'package:gestion_inventarios_soserti/modelos/producto_modelo.dart';
import 'package:gestion_inventarios_soserti/modelos/usuario_modelo.dart';

class SeedService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final auth.FirebaseAuth _auth = auth.FirebaseAuth.instance;

  Future<void> seedDatabase() async {
    log('Iniciando la verificación e inicialización de la base de datos...');
    try {
      await _seedUsers();
      await _seedProductosYMovimientos();
      log('La verificación e inicialización de la base de datos ha finalizado.');
    } catch (e, s) {
      log('Error fatal durante la inicialización de la base de datos.', error: e, stackTrace: s);
    }
  }

  Future<void> recalculateTotalsMigration() async {
    const String migrationId = 'recalculate_totals_v2';
    final migrationRef = _db.collection('migrations').doc(migrationId);

    try {
      final migrationDoc = await migrationRef.get();
      if (migrationDoc.exists && (migrationDoc.data()?['completed'] ?? false)) {
        log('La migración \'$migrationId\' ya fue ejecutada.', name: 'SeedService');
        return;
      }

      log('INICIANDO MIGRACIÓN: Recalculando totales de entradas y salidas para todos los productos.', name: 'SeedService');

      final productosSnapshot = await _db.collection('productos').get();
      final movimientosSnapshot = await _db.collection('movimientos').get();

      if (productosSnapshot.docs.isEmpty) {
        log('No hay productos para migrar.', name: 'SeedService');
        await migrationRef.set({'completed': true, 'timestamp': FieldValue.serverTimestamp()});
        return;
      }

      final allMovimientos = movimientosSnapshot.docs.map((doc) => Movimiento.fromFirestore(doc)).toList();
      final movimientosPorProducto = <String, List<Movimiento>>{};

      for (final mov in allMovimientos) {
        (movimientosPorProducto[mov.productoId] ??= []).add(mov);
      }

      final WriteBatch batch = _db.batch();
      int productosActualizados = 0;

      for (final productoDoc in productosSnapshot.docs) {
        final productoId = productoDoc.id;
        final movimientos = movimientosPorProducto[productoId] ?? [];
        
        int totalEntradas = 0;
        int totalSalidas = 0;

        for (final mov in movimientos) {
          if (mov.tipo == TipoMovimiento.entrada) {
            totalEntradas += mov.cantidad;
          } else if (mov.tipo == TipoMovimiento.salida) {
            totalSalidas += mov.cantidad;
          }
        }

        final productoOriginal = Producto.fromFirestore(productoDoc);

        if (productoOriginal.totalEntradas != totalEntradas || productoOriginal.totalSalidas != totalSalidas) {
           batch.update(productoDoc.reference, {
            'totalEntradas': totalEntradas,
            'totalSalidas': totalSalidas,
          });
          productosActualizados++;
        }
      }

      if (productosActualizados > 0) {
        await batch.commit();
        log('MIGRACIÓN COMPLETADA: Se actualizaron $productosActualizados productos.', name: 'SeedService');
      } else {
        log('MIGRACIÓN COMPLETADA: No se necesitaron actualizaciones.', name: 'SeedService');
      }

      await migrationRef.set({'completed': true, 'timestamp': FieldValue.serverTimestamp()});

    } catch (e, s) {
      log('Error catastrófico durante la migración de totales.', error: e, stackTrace: s, name: 'SeedService');
    }
  }

  Future<void> _seedUsers() async {
    log('Verificando si la colección de usuarios está vacía...');
    final usersRef = _db.collection('usuarios');

    final snapshot = await usersRef.limit(1).get();
    if (snapshot.docs.isNotEmpty) {
      log('La colección de usuarios ya contiene datos. No se realizará la siembra de usuarios.');
      return;
    }

    log('Colección de usuarios vacía. Creando usuarios predeterminados...');

    const String defaultPassword = 'password123';

    final List<Map<String, dynamic>> usuariosParaCrear = [
      {
        'email': 'odar@upn.pe',
        'nombre': 'Administrador',
        'rol': 'admin',
        'fotoUrl': 'assets/placeholder_avatar.png',
      },
      {
        'email': 'reporte@upn.pe',
        'nombre': 'Usuario de Almacén',
        'rol': 'user',
        'fotoUrl': 'assets/placeholder_avatar.png',
      },
    ];

    for (final userData in usuariosParaCrear) {
      try {
        final userCredential = await _auth.createUserWithEmailAndPassword(
          email: userData['email'],
          password: defaultPassword,
        );
        final authUser = userCredential.user;

        if (authUser != null) {
          final nuevoUsuario = Usuario(
            uid: authUser.uid, 
            email: userData['email'],
            nombre: userData['nombre'],
            rol: userData['rol'],
            fotoUrl: userData['fotoUrl'],
          );
          await _db.collection('usuarios').doc(authUser.uid).set(nuevoUsuario.toFirestore());
          log('Usuario creado: ${userData['email']}');
        }
      } on auth.FirebaseAuthException catch (e) {
        if (e.code == 'email-already-in-use') {
          log('El usuario ${userData['email']} ya existe en Firebase Auth.');
        } else {
          log('Error al crear usuario ${userData['email']}: ${e.message}', error: e);
        }
      } catch (e, s) {
        log('Error inesperado al crear usuario ${userData['email']}.', error: e, stackTrace: s);
      }
    }
     log('Proceso de creación de usuarios finalizado.');
     log('Contraseña para ambos usuarios: $defaultPassword');
  }

  Future<void> _seedProductosYMovimientos() async {
    log('Verificando si la colección de productos está vacía...');
    final productosRef = _db.collection('productos');

    final snapshot = await productosRef.limit(1).get();
    if (snapshot.docs.isNotEmpty) {
        log('La colección de productos ya contiene datos. No se realizará la siembra.');
        return;
    }

    log('Colección vacía. Creando 10 productos con su historial inicial...');

    final adminUser = await _getAdminUser();
    if (adminUser == null) {
        log('No se encontró un usuario administrador para asignar a los movimientos.');
        return;
    }

    final List<Producto> productosParaCrear = _getListaProductos();

    for (final productoData in productosParaCrear) {
        final productoConTotales = productoData.copyWith(totalEntradas: productoData.existencias);
        final productoDoc = await productosRef.add(productoConTotales.toFirestore());

        final movimientoInicial = Movimiento(
            productoId: productoDoc.id,
            productoNombre: productoData.nombreProducto,
            tipo: TipoMovimiento.entrada,
            cantidad: productoData.existencias,
            stockResultante: productoData.existencias,
            fecha: Timestamp.now(),
            usuarioId: adminUser.uid,
            usuarioNombre: adminUser.nombre,
            descripcion: 'Stock Inicial',
        );
        await _db.collection('movimientos').add(movimientoInicial.toFirestore());
    }
    log('${productosParaCrear.length} productos y sus movimientos iniciales fueron creados.');
  }

  Future<Usuario?> _getAdminUser() async {
    final userQuery = await _db.collection('usuarios').where('rol', isEqualTo: 'admin').limit(1).get();
    if (userQuery.docs.isNotEmpty) {
      return Usuario.fromFirestore(userQuery.docs.first);
    }
    return null;
  }

  List<Producto> _getListaProductos() {
    return [
      Producto(nombreProducto: "Laptop Dell XPS 15", sku: "DELL-XPS15-9530", descripcion: "Laptop 15.6 pulgadas, Intel Core i7, 16GB RAM, 1TB SSD", precio: 7500.00, existencias: 10, proveedor: "Dell Perú", categoria: "Laptops", urlImagen: "https://picsum.photos/seed/DELL-XPS15-9530/600/400"),
      Producto(nombreProducto: "Monitor Ultrasharp 27 4K", sku: "DELL-U2723QE", descripcion: "Monitor 27 pulgadas con resolución 4K UHD y USB-C", precio: 2800.00, existencias: 12, proveedor: "Tecnología SAC", categoria: "Monitores", urlImagen: "https://picsum.photos/seed/DELL-U2723QE/600/400"),
      Producto(nombreProducto: "Teclado Mecánico Logitech MX", sku: "LOGI-MXK-001", descripcion: "Teclado mecánico inalámbrico retroiluminado.", precio: 650.00, existencias: 25, proveedor: "Logitech Perú", categoria: "Periféricos", urlImagen: "https://picsum.photos/seed/LOGI-MXK-001/600/400"),
      Producto(nombreProducto: "Mouse Inalámbrico Logitech MX Master 3S", sku: "LOGI-MXM3S-002", descripcion: "Mouse ergonómico avanzado con scroll electromagnético.", precio: 480.00, existencias: 30, proveedor: "Logitech Perú", categoria: "Periféricos", urlImagen: "https://picsum.photos/seed/LOGI-MXM3S-002/600/400"),
      Producto(nombreProducto: "SSD NVMe Crucial P3 1TB", sku: "CRU-P3-1TB", descripcion: "Unidad de estado sólido Gen3 NVMe, hasta 3500MB/s.", precio: 350.00, existencias: 15, proveedor: "Importaciones Tech", categoria: "Almacenamiento", urlImagen: "https://picsum.photos/seed/CRU-P3-1TB/600/400"),
      Producto(nombreProducto: "Router WiFi 6 Tenda AX3000", sku: "TEN-AX3000-V2", descripcion: "Router Dual-Band Gigabit con tecnología Wi-Fi 6.", precio: 280.00, existencias: 18, proveedor: "Tenda Corp", categoria: "Redes", urlImagen: "https://picsum.photos/seed/TEN-AX3000-V2/600/400"),
      Producto(nombreProducto: "Impresora Multifuncional Epson EcoTank", sku: "EPS-L3250-01", descripcion: "Impresora, copiadora y escáner con tanques de tinta recargables.", precio: 850.00, existencias: 20, proveedor: "Epson Perú", categoria: "Impresión", urlImagen: "https://picsum.photos/seed/EPS-L3250-01/600/400"),
      Producto(nombreProducto: "Cámara Web Logitech C920 HD Pro", sku: "LOGI-C920-PRO", descripcion: "Webcam Full HD 1080p para videoconferencias.", precio: 320.00, existencias: 22, proveedor: "Logitech Perú", categoria: "Periféricos", urlImagen: "https://picsum.photos/seed/LOGI-C920-PRO/600/400"),
      Producto(nombreProducto: "Memoria RAM Kingston Fury 16GB DDR4", sku: "KIN-FURY16-D4", descripcion: "Módulo de memoria RAM de 16GB a 3200MHz.", precio: 250.00, existencias: 40, proveedor: "Kingston Latam", categoria: "Componentes", urlImagen: "https://picsum.photos/seed/KIN-FURY16-D4/600/400"),
      Producto(nombreProducto: "Case para PC NZXT H5 Flow", sku: "NZXT-H5FL-01", descripcion: "Gabinete Mid-Tower con panel frontal perforado para alto flujo de aire.", precio: 450.00, existencias: 14, proveedor: "NZXT Global", categoria: "Componentes", urlImagen: "https://picsum.photos/seed/NZXT-H5FL-01/600/400"),
    ];
  }
}
