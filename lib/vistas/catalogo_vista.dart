import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../modelos/producto.dart';
import '../proveedores/inventario_provider.dart';
import '../widgets/drawer_menu.dart';

class CatalogoVista extends StatelessWidget {
  const CatalogoVista({super.key});

  @override
  Widget build(BuildContext context) {
    final inventarioProvider = context.watch<InventarioProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Catálogo de Productos')),
      drawer: const DrawerMenu(),
      body: StreamBuilder<List<Producto>>(
        stream: inventarioProvider.productosStream, // Reutilizamos el stream
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error al cargar el catálogo: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay productos en el catálogo.'));
          }

          // Usamos un ListView para un formato más de "catálogo"
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              return CatalogoCard(producto: snapshot.data![index]);
            },
          );
        },
      ),
    );
  }
}

class CatalogoCard extends StatelessWidget {
  final Producto producto;
  const CatalogoCard({super.key, required this.producto});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                image: DecorationImage(
                  image: NetworkImage(producto.urlImagen.isNotEmpty 
                      ? producto.urlImagen 
                      : 'https://images.unsplash.com/photo-1588872657578-7efd1f1555ed?w=500&q=80'), // Placeholder
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    producto.nombreProducto,
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${producto.marca} - ${producto.categoria}',
                    style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[700]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    producto.descripcionProducto,
                    style: theme.textTheme.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'S/${producto.precio.toStringAsFixed(2)}',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
