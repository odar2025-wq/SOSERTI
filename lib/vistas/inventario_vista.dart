import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../modelos/producto.dart';
import '../proveedores/inventario_provider.dart';
import '../servicios/firestore_service.dart';
import '../widgets/drawer_menu.dart';
import 'productos/ajustar_stock_vista.dart';

class InventarioVista extends StatelessWidget {
  const InventarioVista({super.key});

  @override
  Widget build(BuildContext context) {
    final inventarioProvider = context.watch<InventarioProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Añadir Nuevo Producto',
            onPressed: () => context.goNamed('add-producto'),
          ),
        ],
      ),
      drawer: const DrawerMenu(),
      body: Column(
        children: [
          _BarraBusqueda(),
          _PanelFiltrosChip(),
          Expanded(
            child: StreamBuilder<List<Producto>>(
              stream: inventarioProvider.productosStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  developer.log('Error en Stream de Inventario', name: 'InventarioVista', error: snapshot.error, stackTrace: snapshot.stackTrace);
                  return _buildErrorWidget(context, snapshot.error);
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No se encontraron productos.'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    return ProductListTile(producto: snapshot.data![index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget(BuildContext context, Object? error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off, color: Colors.red[300], size: 50),
            const SizedBox(height: 10),
            const Text('Error al Cargar Productos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(
              'Ocurrió un error al conectar con la base de datos. Es posible que necesites crear un índice compuesto en Firestore. Revisa la consola de depuración para encontrar el enlace de creación.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[700]),
            ),
            const SizedBox(height: 10),
            Text(error.toString(), style: const TextStyle(fontSize: 12, color: Colors.grey), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _BarraBusqueda extends StatefulWidget {
  @override
  __BarraBusquedaState createState() => __BarraBusquedaState();
}

class __BarraBusquedaState extends State<_BarraBusqueda> {
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    final inventarioProvider = context.read<InventarioProvider>();
    _searchController = TextEditingController(text: inventarioProvider.searchTerm);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inventarioProvider = context.read<InventarioProvider>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: TextField(
        onChanged: inventarioProvider.setSearchTerm,
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Buscar por nombre...',
          prefixIcon: const Icon(Icons.search, size: 22),
          filled: true,
          fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}

class _PanelFiltrosChip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ip = context.watch<InventarioProvider>();
    final theme = Theme.of(context);

    if (ip.categorias.isEmpty && ip.marcas.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildChipGroup('Categorías', ip.categorias, ip.selectedCategoria, ip.setCategoria, theme),
          _buildChipGroup('Marcas', ip.marcas, ip.selectedMarca, ip.setMarca, theme),
        ],
      ),
    );
  }

  Widget _buildChipGroup(String label, List<String> items, String? selectedItem, ValueChanged<String?> onChanged, ThemeData theme) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8.0, bottom: 4.0),
          child: Text(label, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: items.map((item) {
              final isSelected = item == selectedItem;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ChoiceChip(
                  label: Text(item),
                  selected: isSelected,
                  onSelected: (selected) {
                    onChanged(selected ? item : null);
                  },
                  backgroundColor: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
                  selectedColor: theme.colorScheme.primary,
                  labelStyle: TextStyle(
                    color: isSelected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurfaceVariant,
                  ),
                  side: BorderSide.none,
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class ProductListTile extends StatelessWidget {
  final Producto producto;
  const ProductListTile({super.key, required this.producto});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stockColor = _getStockColor(producto.existencias);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 1,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: Colors.grey[200],
          backgroundImage: producto.urlImagen.isNotEmpty ? AssetImage(producto.urlImagen) : null,
          child: producto.urlImagen.isEmpty ? const Icon(Icons.inventory_2_outlined, color: Colors.grey) : null,
        ),
        title: Text(producto.nombreProducto, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
        subtitle: Text('SKU: ${producto.sku}', overflow: TextOverflow.ellipsis),
        trailing: IntrinsicWidth(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: stockColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8)
                ),
                child: Text(
                  '${producto.existencias} Unidades',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(color: stockColor, fontWeight: FontWeight.bold),
                ), 
              ),
              const SizedBox(height: 4),
              Text(
                'S/${producto.precio.toStringAsFixed(2)}', 
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold), 
                overflow: TextOverflow.ellipsis
              ),
            ],
          ),
        ),
        onTap: () => _abrirModalAjusteStock(context),
        onLongPress: () => _showPopupMenu(context),
      ),
    );
  }
  
  void _showPopupMenu(BuildContext context) {
      final RenderBox overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
      final RenderBox tile = context.findRenderObject() as RenderBox;
      final position = RelativeRect.fromRect(
        Rect.fromPoints(
          tile.localToGlobal(Offset.zero, ancestor: overlay),
          tile.localToGlobal(tile.size.bottomRight(Offset.zero), ancestor: overlay),
        ),
        Offset.zero & overlay.size,
      );
      
      showMenu(
          context: context,
          position: position,
          items: <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(value: 'ajustar-stock', child: ListTile(leading: Icon(Icons.sync_alt_outlined), title: Text('Ajustar Stock'))),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(value: 'editar', child: ListTile(leading: Icon(Icons.edit_outlined), title: Text('Editar Producto'))),
              const PopupMenuItem<String>(value: 'historial', child: ListTile(leading: Icon(Icons.history_outlined), title: Text('Ver Historial'))),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(value: 'eliminar', child: ListTile(leading: Icon(Icons.delete_outline, color: Colors.red), title: Text('Eliminar', style: TextStyle(color: Colors.red)))),
          ]
      ).then<void>((String? newValue) {
          if (newValue == null) return;
          switch (newValue) {
            case 'ajustar-stock': _abrirModalAjusteStock(context); break;
            case 'editar': context.goNamed('edit-producto', pathParameters: {'id': producto.id}); break;
            case 'historial': context.goNamed('historial-producto', pathParameters: {'id': producto.id}); break;
            case 'eliminar': _confirmarBorrado(context, producto); break;
          }
      });
  }

  void _abrirModalAjusteStock(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => AjustarStockVista(producto: producto),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    );
  }

  Color _getStockColor(int stock) {
    if (stock == 0) return Colors.red.shade600;
    if (stock <= 10) return Colors.orange.shade700;
    return Colors.green.shade600;
  }

  void _confirmarBorrado(BuildContext context, Producto producto) {
    final firestoreService = context.read<FirestoreService>();
    showDialog(context: context, builder: (ctx) => AlertDialog(title: const Text('Confirmar Borrado'), content: Text('¿Seguro que quieres eliminar "${producto.nombreProducto}"?'), actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancelar')), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error, foregroundColor: Theme.of(ctx).colorScheme.onError), onPressed: () async { Navigator.of(ctx).pop(); try { await firestoreService.deleteProducto(producto.id); if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('"${producto.nombreProducto}" eliminado.'))); } catch (e) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al eliminar: $e'))); } }, child: const Text('Eliminar'))]));
  }
}
