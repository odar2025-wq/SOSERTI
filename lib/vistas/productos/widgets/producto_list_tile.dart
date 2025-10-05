import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mi_control_inventario/modelos/producto.dart';

class ProductListTile extends StatelessWidget {
  final Producto producto;
  final VoidCallback? onTap;

  const ProductListTile({super.key, required this.producto, this.onTap});

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(locale: 'es_PE', symbol: 'S/');

    return ListTile(
      onTap: onTap,
      leading: producto.urlImagen.isNotEmpty
          ? Image.network(producto.urlImagen, width: 50, height: 50, fit: BoxFit.cover)
          : const Icon(Icons.image, size: 50),
      title: Text(producto.nombreProducto),
      subtitle: Text('${producto.existencias} Unidades'),
      trailing: Text(currencyFormatter.format(producto.precio)),
    );
  }
}
