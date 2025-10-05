import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';

import 'package:mi_control_inventario/modelos/movimiento_historial.dart';
import 'package:mi_control_inventario/modelos/producto.dart';
import 'package:mi_control_inventario/proveedores/inventario_provider.dart';
import 'package:mi_control_inventario/servicios/firestore_service.dart';
import 'package:mi_control_inventario/vistas/inventario_vista.dart';
import 'package:mi_control_inventario/vistas/productos/historial_producto_vista.dart';


// Generar mocks con: flutter pub run build_runner build
@GenerateMocks([FirestoreService, GoRouter])
import 'widget_test.mocks.dart';

void main() {
  late MockFirestoreService mockFirestoreService;

  setUp(() {
    mockFirestoreService = MockFirestoreService();
  });

  // Test para verificar que la lista de productos se carga y se muestra
  testWidgets('Debe mostrar la lista de productos al cargar la vista', (WidgetTester tester) async {
    // ARRANGE: Preparamos los datos de prueba
    final productosDePrueba = [
      Producto(
        id: 'prod1',
        nombreProducto: 'Producto de Prueba 1',
        descripcionProducto: 'Desc 1',
        existencias: 10,
        precio: 100.0,
        sku: 'SKU1', categoria: 'C1', marca: 'M1', urlImagen: '',
      ),
    ];

    // Configurar el mock para devolver un stream con los productos
    when(mockFirestoreService.getProductos(filtros: anyNamed('filtros'), orderBy: anyNamed('orderBy'), descending: anyNamed('descending')))
        .thenAnswer((_) => Stream.value(productosDePrueba));

    // ACT: Renderizar la vista de inventario con los providers necesarios
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<FirestoreService>.value(value: mockFirestoreService),
          ChangeNotifierProvider(
            // Le pasamos el mock al provider
            create: (_) => InventarioProvider(mockFirestoreService),
          ),
        ],
        child: const MaterialApp(
          home: InventarioVista(),
        ),
      ),
    );

    // Esperamos a que el StreamBuilder se reconstruya con los datos
    await tester.pump();

    // ASSERT: Verificar que el producto aparece en pantalla
    expect(find.text('Producto de Prueba 1'), findsOneWidget);
    // Verificamos que se muestren las existencias y el precio
    expect(find.text('10 Unidades'), findsOneWidget);
    expect(find.text('S/ 100.00'), findsOneWidget);
  });

  // Test para verificar la navegación y muestra del historial de auditoría
  testWidgets('Debe navegar a la vista de historial y mostrar los movimientos', (WidgetTester tester) async {
    // ARRANGE: Preparamos los datos de prueba
    final producto = Producto(
      id: 'prod1',
      nombreProducto: 'Producto Navegable',
      descripcionProducto: 'Descripción...',
      existencias: 15,
      precio: 120.0,
      sku: 'PN1', categoria: 'C2', marca: 'M2', urlImagen: '',
    );

    final historial = [
      MovimientoHistorial(
        id: 'hist1',
        fechaHora: Timestamp.now(),
        tipo: 'Stock Inicial',
        cantidadCambiada: 15,
        nuevaCantidad: 15,
        notas: 'Carga inicial',
        idUsuario: 'admin',
      ),
      MovimientoHistorial(
        id: 'hist2',
        fechaHora: Timestamp.now(),
        tipo: 'Salida',
        cantidadCambiada: -5,
        nuevaCantidad: 10,
        notas: 'Venta a cliente',
        idUsuario: 'user1',
      ),
    ];

    // Configurar el mock para las dos llamadas que se harán
    when(mockFirestoreService.getProductos(filtros: anyNamed('filtros'), orderBy: anyNamed('orderBy'), descending: anyNamed('descending')))
        .thenAnswer((_) => Stream.value([producto]));
    when(mockFirestoreService.getHistorialProductoStream(producto.id))
        .thenAnswer((_) => Stream.value(historial));

    // Configurar el router de GoRouter para la prueba
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (context, state) => const InventarioVista()),
        GoRoute(
          path: '/historial/:id',
          name: 'historial-producto',
          builder: (context, state) => HistorialProductoVista(productoId: state.pathParameters['id']!),
        ),
      ],
    );

    // ACT: Renderizar la app con el router y providers
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<FirestoreService>.value(value: mockFirestoreService),
          ChangeNotifierProvider(
            create: (_) => InventarioProvider(mockFirestoreService),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
        ),
      ),
    );

    // Esperamos que se renderice la lista de productos
    await tester.pumpAndSettle();
    expect(find.text('Producto Navegable'), findsOneWidget);

    // Simular pulsación larga para abrir el menú y pulsar en 'Ver Historial'
    await tester.longPress(find.byType(ProductListTile));
    await tester.pumpAndSettle(); // Esperar a que el menú aparezca
    await tester.tap(find.text('Ver Historial'));
    await tester.pumpAndSettle(); // Esperar a que la navegación termine

    // ASSERT: Verificar que estamos en la pantalla de historial y se muestran los datos
    expect(find.text('Historial de Movimientos'), findsOneWidget);
    expect(find.text('Stock Inicial'), findsOneWidget);
    expect(find.text('Salida'), findsOneWidget);
    expect(find.text('+15'), findsOneWidget);
    expect(find.text('-5'), findsOneWidget);
  });
}
