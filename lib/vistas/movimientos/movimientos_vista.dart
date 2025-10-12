import 'package:flutter/material.dart';
import 'package:gestion_inventarios_soserti/controladores/movimiento_controller.dart';
import 'package:gestion_inventarios_soserti/modelos/movimiento_modelo.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class MovimientosVista extends StatelessWidget {
  const MovimientosVista({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MovimientoController(),
      child: Consumer<MovimientoController>(
        builder: (context, controller, child) {
          return Scaffold(
            body: controller.cargando
                ? const Center(child: CircularProgressIndicator())
                : _buildMovimientosList(context, controller.movimientos),
          );
        },
      ),
    );
  }

  Widget _buildMovimientosList(BuildContext context, List<Movimiento> movimientos) {
    if (movimientos.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history_toggle_off_outlined, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text('No hay movimientos registrados', style: TextStyle(fontSize: 18)),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: movimientos.length,
      itemBuilder: (context, index) {
        final movimiento = movimientos[index];
        return _buildMovimientoTile(context, movimiento);
      },
    );
  }

  Widget _buildMovimientoTile(BuildContext context, Movimiento movimiento) {
    final theme = Theme.of(context);
    final esEntrada = movimiento.tipo == TipoMovimiento.entrada;
    final color = esEntrada ? Colors.green.shade700 : Colors.red.shade700;
    final icon = esEntrada ? Icons.arrow_downward : Icons.arrow_upward;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    movimiento.productoNombre,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Chip(
                  avatar: Icon(icon, color: Colors.white, size: 16),
                  label: Text(
                    '${esEntrada ? '+' : '-'}${movimiento.cantidad}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  backgroundColor: color,
                ),
              ],
            ),
            const Divider(height: 24),
            _buildInfoRow(Icons.person_outline, 'Realizado por:', movimiento.usuarioNombre),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.calendar_today_outlined, 'Fecha:', DateFormat('dd/MM/yyyy, HH:mm').format(movimiento.fecha.toDate())),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.inventory_2_outlined, 'Stock Resultante:', '${movimiento.stockResultante} unidades'),
            if (movimiento.descripcion != null && movimiento.descripcion!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  'Nota: ${movimiento.descripcion}',
                  style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Text('$label ', style: const TextStyle(fontWeight: FontWeight.bold)),
        Expanded(child: Text(value, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}
