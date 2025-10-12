import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:gestion_inventarios_soserti/controladores/producto_controller.dart';
import 'package:gestion_inventarios_soserti/modelos/producto_modelo.dart';
import 'package:intl/intl.dart';

class PanelVista extends StatefulWidget {
  const PanelVista({super.key});

  @override
  State<PanelVista> createState() => _PanelVistaState();
}

class _PanelVistaState extends State<PanelVista> {
  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final productoController = context.watch<ProductoController>();
    final theme = Theme.of(context);

    if (productoController.cargandoTotales) {
      return const Center(child: CircularProgressIndicator());
    }

    final double valorTotalInventario = productoController.valorTotalInventario;
    final int totalProductos = productoController.totalProductos;
    final int productosBajoStock = productoController.distribucionStock.bajo;
    final int productosSinStock = productoController.distribucionStock.sinStock;

    final currencyFormatter = NumberFormat.currency(locale: 'es_PE', symbol: 'S/ ');

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {},
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            Text(
              'Resumen del Inventario',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 24),
            _buildStatsGrid(context, valorTotalInventario, totalProductos, productosBajoStock, productosSinStock, currencyFormatter),
            const SizedBox(height: 24),
            _buildStockChart(context, productoController, theme),
            const SizedBox(height: 24),
            _buildLowStockList(context, productoController, theme, currencyFormatter),
            const SizedBox(height: 24),
            _buildTopMoversList(context, productoController, theme),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context, double valorTotal, int totalProductos, int bajoStock, int sinStock, NumberFormat formatter) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.2, // Adjusted for better layout
      children: [
        _buildStatCard(
          context,
          icon: Icons.attach_money_rounded,
          label: 'Valor Total',
          value: formatter.format(valorTotal),
          color: Colors.green.shade700,
        ),
        _buildStatCard(
          context,
          icon: Icons.inventory_2_outlined,
          label: 'Total Productos',
          value: totalProductos.toString(),
          color: Colors.blue.shade700,
        ),
        _buildStatCard(
          context,
          icon: Icons.warning_amber_rounded,
          label: 'Bajo Stock',
          value: bajoStock.toString(),
          color: Colors.orange.shade800,
        ),
        _buildStatCard(
          context,
          icon: Icons.error_outline_rounded,
          label: 'Sin Stock',
          value: sinStock.toString(),
          color: Colors.red.shade700,
        ),
      ],
    );
  }

  Widget _buildStatCard(BuildContext context, {required IconData icon, required String label, required String value, required Color color}) {
    final theme = Theme.of(context);
    return Card(
      elevation: 4,
      shadowColor: color.withAlpha(77),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStockChart(BuildContext context, ProductoController controller, ThemeData theme) {
    final int enStock = controller.distribucionStock.adecuado;
    final int bajoStock = controller.distribucionStock.bajo;
    final int sinStock = controller.distribucionStock.sinStock;
    final int total = enStock + bajoStock + sinStock;

    if (total == 0) {
      return const Center(child: Text('No hay datos para el gráfico.'));
    }

    final List<PieChartSectionData> sections = [
      if (enStock > 0)
        PieChartSectionData(
          color: Colors.green.shade500,
          value: enStock.toDouble(),
          title: '${(enStock / total * 100).toStringAsFixed(0)}%',
          radius: touchedIndex == 0 ? 60 : 50,
          titleStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      if (bajoStock > 0)
        PieChartSectionData(
          color: Colors.orange.shade500,
          value: bajoStock.toDouble(),
          title: '${(bajoStock / total * 100).toStringAsFixed(0)}%',
          radius: touchedIndex == 1 ? 60 : 50,
          titleStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      if (sinStock > 0)
        PieChartSectionData(
          color: Colors.red.shade500,
          value: sinStock.toDouble(),
          title: '${(sinStock / total * 100).toStringAsFixed(0)}%',
          radius: touchedIndex == 2 ? 60 : 50,
          titleStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
    ];

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text('Distribución de Stock', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            SizedBox(
              height: 150,
              child: PieChart(
                PieChartData(
                  pieTouchData: PieTouchData(
                    touchCallback: (FlTouchEvent event, pieTouchResponse) {
                      setState(() {
                        if (!event.isInterestedForInteractions || pieTouchResponse == null || pieTouchResponse.touchedSection == null) {
                          touchedIndex = -1;
                          return;
                        }
                        touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                      });
                    },
                  ),
                  borderData: FlBorderData(show: false),
                  sectionsSpace: 4,
                  centerSpaceRadius: 40,
                  sections: sections,
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildLegend(context),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _legendItem(color: Colors.green.shade500, text: 'Stock Adecuado'),
        const SizedBox(width: 24),
        _legendItem(color: Colors.orange.shade500, text: 'Stock Bajo'),
        const SizedBox(width: 24),
        _legendItem(color: Colors.red.shade500, text: 'Sin Stock'),
      ],
    );
  }

  Widget _legendItem({required Color color, required String text}) {
    return Row(
      children: [
        Container(width: 16, height: 16, color: color),
        const SizedBox(width: 8),
        Text(text),
      ],
    );
  }

  Widget _buildLowStockList(BuildContext context, ProductoController controller, ThemeData theme, NumberFormat formatter) {
    final productosBajoStock = controller.top3ProductosBajoStock;

    if (productosBajoStock.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Acción Rápida: Stock Bajo', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...productosBajoStock.map((producto) => _buildLowStockProductTile(context, producto, theme, formatter)),
          ],
        ),
      ),
    );
  }

  Widget _buildLowStockProductTile(BuildContext context, Producto producto, ThemeData theme, NumberFormat formatter) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.orange.shade100,
        child: Text(producto.existencias.toString(), style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange.shade800)),
      ),
      title: Text(producto.nombreProducto, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('SKU: ${producto.sku}'),
      trailing: Text(formatter.format(producto.precio), style: const TextStyle(fontWeight: FontWeight.bold)),
      onTap: () => context.go('/productos/${producto.id}'),
    );
  }

  Widget _buildTopMoversList(BuildContext context, ProductoController controller, ThemeData theme) {
    final topMovers = controller.top3ProductosConMasMovimiento;

    if (topMovers.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Productos con Mayor Rotación', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...topMovers.map((producto) => _buildTopMoverProductTile(context, producto, theme)),
          ],
        ),
      ),
    );
  }

  Widget _buildTopMoverProductTile(BuildContext context, Producto producto, ThemeData theme) {
    final totalMovimientos = producto.totalEntradas + producto.totalSalidas;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.purple.shade100,
        child: Icon(Icons.swap_horiz_rounded, color: Colors.purple.shade800),
      ),
      title: Text(producto.nombreProducto, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('SKU: ${producto.sku}'),
      trailing: Text(
        '$totalMovimientos Movs.',
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.purple.shade800, fontSize: 16),
      ),
      onTap: () => context.go('/productos/${producto.id}'),
    );
  }
}
