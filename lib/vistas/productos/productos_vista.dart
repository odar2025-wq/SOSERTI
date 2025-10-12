import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:gestion_inventarios_soserti/controladores/producto_controller.dart';
import 'package:gestion_inventarios_soserti/modelos/producto_modelo.dart';
import 'package:gestion_inventarios_soserti/servicios/firestore_service.dart';

class ProductosVista extends StatefulWidget {
  const ProductosVista({super.key});

  @override
  State<ProductosVista> createState() => _ProductosVistaState();
}

class _ProductosVistaState extends State<ProductosVista> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmarEliminar(
      BuildContext context, Producto producto) async {
    final productoController = context.read<ProductoController>();
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar Eliminación'),
        content:
            Text('¿Seguro que quieres eliminar "${producto.nombreProducto}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('Eliminar',
                style: TextStyle(color: Theme.of(ctx).colorScheme.error)),
          ),
        ],
      ),
    );

    if (confirmar == true && producto.id != null) {
      await productoController.deleteProducto(producto.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final productoController = context.watch<ProductoController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            controller: _searchController,
            onChanged: (value) {
              productoController.actualizarBusqueda(value);
            },
            decoration: InputDecoration(
              hintText: 'Buscar por nombre o SKU...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        productoController.actualizarBusqueda('');
                      },
                    )
                  : null,
            ),
          ),
        ),
        _buildFiltros(context, productoController),
        Expanded(
          child: productoController.cargandoFiltrados
              ? const Center(child: CircularProgressIndicator())
              : _buildListaProductos(
                  context, 
                  productoController.productosFiltrados,
                  productoController
                ),
        ),
      ],
    );
  }

  Widget _buildFiltros(BuildContext context, ProductoController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(
        spacing: 8.0,
        runSpacing: 4.0,
        children: <Widget>[
          ActionChip(
            avatar: Icon(Icons.check_circle_outline, color: controller.filtroStockActivo == FiltroStock.stockAdecuado ? Colors.white : Colors.green.shade800),
            label: const Text('Stock Adecuado'),
            backgroundColor: controller.filtroStockActivo == FiltroStock.stockAdecuado ? Colors.green.shade700 : null,
            labelStyle: TextStyle(color: controller.filtroStockActivo == FiltroStock.stockAdecuado ? Colors.white : null),
            onPressed: () => controller.actualizarFiltroStock(FiltroStock.stockAdecuado),
          ),
          ActionChip(
            avatar: Icon(Icons.warning_amber_outlined, color: controller.filtroStockActivo == FiltroStock.bajoStock ? Colors.white : Colors.orange.shade900),
            label: const Text('Bajo Stock'),
            backgroundColor: controller.filtroStockActivo == FiltroStock.bajoStock ? Colors.orange.shade800 : null,
            labelStyle: TextStyle(color: controller.filtroStockActivo == FiltroStock.bajoStock ? Colors.white : null),
            onPressed: () => controller.actualizarFiltroStock(FiltroStock.bajoStock),
          ),
          ActionChip(
            avatar: Icon(Icons.error_outline, color: controller.filtroStockActivo == FiltroStock.sinStock ? Colors.white : Colors.red.shade900),
            label: const Text('Sin Stock'),
            backgroundColor: controller.filtroStockActivo == FiltroStock.sinStock ? Colors.red.shade700 : null,
            labelStyle: TextStyle(color: controller.filtroStockActivo == FiltroStock.sinStock ? Colors.white : null),
            onPressed: () => controller.actualizarFiltroStock(FiltroStock.sinStock),
          ),
        ],
      ),
    );
  }

  Widget _buildListaProductos(BuildContext context, List<Producto> productos, ProductoController controller) {
    final theme = Theme.of(context);
    final bool hayFiltrosActivos = controller.filtroStockActivo != null || _searchController.text.isNotEmpty;

    if (productos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(hayFiltrosActivos ? Icons.filter_alt_off_outlined : Icons.inventory_2_outlined, size: 60, color: Colors.grey),
            const SizedBox(height: 16),
            Text(hayFiltrosActivos ? 'No se encontraron productos' : 'Aún no hay productos', style: const TextStyle(fontSize: 18)),
            Text(
              hayFiltrosActivos
                  ? 'Intenta con otros filtros o términos de búsqueda.'
                  : 'Añade tu primer producto para empezar.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: productos.length,
      itemBuilder: (context, index) {
        final producto = productos[index];
        final stockColor = producto.existencias >= 15
            ? Colors.green.shade700
            : (producto.existencias > 0
                ? Colors.orange.shade800
                : Colors.red.shade700);

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: InkWell(
            onTap: () {
              if (producto.id != null) context.go('/app/inventario/producto/${producto.id}');
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  // --- IMAGEN DEL PRODUCTO ---
                  SizedBox(
                    width: 60,
                    height: 60,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8.0),
                      child: (producto.urlImagen != null && producto.urlImagen!.isNotEmpty)
                          ? CachedNetworkImage(
                              imageUrl: producto.urlImagen!,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => const Center(child: CircularProgressIndicator(strokeWidth: 2.0)),
                              errorWidget: (context, url, error) => const Icon(Icons.image_not_supported_outlined, color: Colors.grey, size: 40),
                            )
                          : const Icon(Icons.inventory_2_outlined, color: Colors.grey, size: 40),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // --- FIN IMAGEN DEL PRODUCTO ---
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(producto.nombreProducto,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text('SKU: ${producto.sku}',
                            style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 110,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Chip(
                          avatar: Icon(Icons.inventory_2_outlined,
                              size: 16, color: stockColor),
                          label: Text('${producto.existencias} unid.'),
                          labelStyle: TextStyle(
                              color: stockColor, fontWeight: FontWeight.bold),
                          backgroundColor: stockColor.withAlpha(40),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'S/ ${producto.precio.toStringAsFixed(2)}',
                          style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'eliminar') {
                        _confirmarEliminar(context, producto);
                      }
                    },
                    itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                      const PopupMenuItem<String>(
                        value: 'eliminar',
                        child: ListTile(
                          leading: Icon(Icons.delete_forever_outlined, color: Colors.red),
                          title: Text('Eliminar', style: TextStyle(color: Colors.red)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
