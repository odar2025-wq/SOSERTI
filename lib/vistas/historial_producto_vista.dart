import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'dart:developer' as developer;

import '../modelos/movimiento_historial.dart';
import '../modelos/producto.dart';
import '../servicios/firestore_service.dart';

class HistorialProductoVista extends StatelessWidget {
  final String productoId;

  const HistorialProductoVista({super.key, required this.productoId});

  @override
  Widget build(BuildContext context) {
    final firestoreService = Provider.of<FirestoreService>(context, listen: false);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Movimientos'),
      ),
      body: FutureBuilder<Producto?>(
        // CORRECCIÓN: Usar .first para convertir el Stream en un Future.
        future: firestoreService.getProducto(productoId).first,
        builder: (context, productSnapshot) {
          if (!productSnapshot.hasData && productSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final producto = productSnapshot.data;

          return Column(
            children: [
              if (producto != null)
                _buildHeader(context, producto, theme),

              Expanded(
                child: StreamBuilder<List<MovimientoHistorial>>(
                  stream: firestoreService.getHistorialProductoStream(productoId),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      developer.log('Error al cargar historial', name: 'HistorialProductoVista', error: snapshot.error, stackTrace: snapshot.stackTrace);
                      return const Center(child: Text('Error al cargar el historial.'));
                    }
                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(child: Text('No hay movimientos registrados.', style: TextStyle(fontSize: 16, color: Colors.grey)));
                    }

                    final historial = snapshot.data!;

                    return ListView.separated(
                      padding: const EdgeInsets.all(12.0),
                      itemCount: historial.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        return _buildHistoryCard(context, historial[index], theme);
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHistoryCard(BuildContext context, MovimientoHistorial movimiento, ThemeData theme) {
    final fechaFormateada = DateFormat('dd/MM/yyyy, HH:mm').format(movimiento.fechaHora.toDate());
    final esEntrada = movimiento.cantidadCambiada > 0;
    final esAjuste = movimiento.tipo == 'Ajuste Manual';

    final Color color = esEntrada ? Colors.green.shade600 : (esAjuste ? Colors.orange.shade700 : Colors.blue.shade600);
    final IconData icono = esAjuste ? Icons.build_circle_outlined : (esEntrada ? Icons.add_shopping_cart_outlined : Icons.shopping_cart_checkout_outlined);
    final String cambioTexto = '${esEntrada ? '+' : ''}${movimiento.cantidadCambiada}';

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Row(
          children: [
            CircleAvatar(backgroundColor: color.withOpacity(0.15), child: Icon(icono, color: color, size: 24)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(movimiento.tipo, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  Text(fechaFormateada, style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
                  if (movimiento.notas.isNotEmpty) 
                    Text('Nota: ${movimiento.notas}', style: theme.textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(cambioTexto, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: color)),
                Text('Stock: ${movimiento.nuevaCantidad}', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[700])),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Producto producto, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Card(
        color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              if (producto.urlImagen.isNotEmpty)
                CircleAvatar(backgroundImage: NetworkImage(producto.urlImagen), radius: 25)
              else
                CircleAvatar(backgroundColor: theme.colorScheme.primary, radius: 25, child: const Icon(Icons.inventory_2_outlined, color: Colors.white)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Historial para:', style: theme.textTheme.labelMedium?.copyWith(color: Colors.grey[700])),
                    Text(producto.nombreProducto, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
                    Text('SKU: ${producto.sku}', style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
