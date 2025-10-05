import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../modelos/producto.dart';
import '../servicios/firestore_service.dart';

class ProductoDetalleVista extends StatelessWidget {
  final String productoId;

  const ProductoDetalleVista({super.key, required this.productoId});

  Future<void> _eliminarProducto(BuildContext context, FirestoreService firestoreService, String id) async {
    final confirmacion = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Confirmar Eliminación'),
          content: Text('¿Estás seguro de que deseas eliminar este producto?'),
          actions: <Widget>[
            TextButton(
              child: Text('Cancelar'),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            TextButton(
              child: Text('Eliminar'),
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        );
      },
    );

    if (confirmacion == true) {
      try {
        await firestoreService.deleteProducto(id);
        context.go('/home'); // Volver al catálogo
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al eliminar el producto: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final firestoreService = Provider.of<FirestoreService>(context, listen: false);
    final theme = Theme.of(context);

    return StreamBuilder<Producto>(
        stream: firestoreService.getProducto(productoId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (snapshot.hasError) {
            return Scaffold(body: Center(child: Text('Error: ${snapshot.error}')));
          }
          if (!snapshot.hasData) {
            return Scaffold(body: Center(child: Text('Producto no encontrado.')));
          }

          final producto = snapshot.data!;

          return Scaffold(
             appBar: AppBar(
                title: Text(producto.nombreProducto),
                elevation: 0,
                backgroundColor: Colors.transparent,
                 actions: [
                  IconButton(
                    icon: Icon(Icons.edit_outlined),
                    tooltip: 'Editar',
                    onPressed: () {
                      context.push('/edit-producto', extra: producto);
                    },
                  ),
                  IconButton(
                    icon: Icon(Icons.delete_outline),
                     tooltip: 'Eliminar',
                    onPressed: () => _eliminarProducto(context, firestoreService, producto.id),
                  ),
                ],
              ),
              body: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (producto.urlImagen.isNotEmpty)
                    ClipRRect(
                       borderRadius: BorderRadius.circular(12.0),
                      child: Image.network(
                        producto.urlImagen,
                        height: 250,
                        width: double.infinity,
                        fit: BoxFit.cover,
                         errorBuilder: (context, error, stackTrace) => 
                            Container(
                              height: 250,
                              color: Colors.grey[200],
                              child: Icon(Icons.broken_image, size: 100, color: Colors.grey),
                            ),
                      ),
                    ),
                  SizedBox(height: 24),
                  Text(
                    producto.nombreProducto,
                    style: theme.textTheme.headlineLarge,
                  ),
                  SizedBox(height: 8),
                   Row(
                     children: [
                       Text(
                        producto.marca,
                        style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey[600]),
                  ),
                  Spacer(),
                  Chip(
                    label: Text(producto.categoria),
                     backgroundColor: theme.colorScheme.secondaryContainer,
                    labelStyle: TextStyle(color: theme.colorScheme.onSecondaryContainer),
                  ),
                     ],
                   ),
                  SizedBox(height: 16),
                  Text(
                    producto.descripcionProducto,
                    style: theme.textTheme.bodyLarge,
                  ),
                  SizedBox(height: 24),
                  Divider(),
                   SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('SKU', style: theme.textTheme.labelLarge),
                          Text(producto.sku, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
                        ],
                      ),
                       Column(
                         crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('En Stock', style: theme.textTheme.labelLarge),
                          Text(producto.existencias.toString(), style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Divider(),
                   SizedBox(height: 16),
                   Align(
                    alignment: Alignment.centerRight,
                     child: Column(
                       crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('Precio', style: theme.textTheme.labelLarge),
                          Text('\$${producto.precio.toStringAsFixed(2)}', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.tertiary)),
                        ],
                                     ),
                   ),
                ],
              ),
            ),
          );
        },
      );
  }
}
