import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../modelos/movimiento_historial.dart';
import '../../servicios/firestore_service.dart';

class HistorialProductoVista extends StatelessWidget {
  final String productoId;
  const HistorialProductoVista({super.key, required this.productoId});

  @override
  Widget build(BuildContext context) {
    final firestoreService = context.read<FirestoreService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Historial de Movimientos')),
      body: StreamBuilder<List<MovimientoHistorial>>(
        stream: firestoreService.getHistorialProductoStream(productoId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay movimientos para este producto.'));
          }

          final movimientos = snapshot.data!;

          return ListView.separated(
            padding: const EdgeInsets.all(16.0),
            itemCount: movimientos.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              return MovimientoCard(movimiento: movimientos[index]);
            },
          );
        },
      ),
    );
  }
}

class MovimientoCard extends StatelessWidget {
  final MovimientoHistorial movimiento;

  const MovimientoCard({super.key, required this.movimiento});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEntrada = movimiento.cantidadCambiada >= 0;
    final color = isEntrada ? Colors.green.shade600 : Colors.red.shade600;
    final icon = isEntrada ? Icons.add : Icons.remove;

    final dateFormat = DateFormat('dd/MM/yyyy hh:mm a');
    final fechaFormateada = dateFormat.format(movimiento.fechaHora.toDate());

    // Lógica robusta para el nombre de usuario
    final nombreUsuario = movimiento.idUsuario.length > 6
        ? '${movimiento.idUsuario.substring(0, 6)}...'
        : movimiento.idUsuario;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      color: theme.brightness == Brightness.dark ? Colors.grey[850] : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movimiento.tipo,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    movimiento.notas.isNotEmpty ? movimiento.notas : 'Sin notas',
                    style: theme.textTheme.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Por: $nombreUsuario el $fechaFormateada',
                    style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Text(
              '${isEntrada ? '+' : ''}${movimiento.cantidadCambiada}',
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
