import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:gestion_inventarios_soserti/controladores/producto_controller.dart';
import 'package:gestion_inventarios_soserti/modelos/movimiento_modelo.dart';
import 'package:gestion_inventarios_soserti/modelos/producto_modelo.dart';

class ProductoDetalleVista extends StatefulWidget {
  final String productoId;
  const ProductoDetalleVista({super.key, required this.productoId});

  @override
  State<ProductoDetalleVista> createState() => _ProductoDetalleVistaState();
}

class _ProductoDetalleVistaState extends State<ProductoDetalleVista> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductoController>().escucharHistorialProducto(widget.productoId);
    });
  }

  @override
  void dispose() {
    context.read<ProductoController>().dejarDeEscucharHistorial();
    super.dispose();
  }

  void _mostrarDialogoAjuste(BuildContext context, Producto producto, bool esSuma) {
    showDialog(
      context: context,
      barrierDismissible: false, 
      builder: (ctx) => _AjusteStockDialog(
        producto: producto,
        esSuma: esSuma,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ProductoController>();
    final Producto? producto = controller.getProductoById(widget.productoId);

    if (producto == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(producto.nombreProducto, overflow: TextOverflow.ellipsis),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildHeader(context, producto),
          const SizedBox(height: 24),
          _buildStockManagement(context, producto),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),
          _buildInfoSection(context, producto),
          const SizedBox(height: 24),
          const Divider(thickness: 2),
          const SizedBox(height: 16),
          _buildHistorialSection(context, controller),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Producto producto) {
    final theme = Theme.of(context);
    final currencyFormatter = NumberFormat.currency(locale: 'es_PE', symbol: 'S/ ');
    final stockColor = producto.existencias >= 15
        ? Colors.green.shade700
        : (producto.existencias > 0
            ? Colors.orange.shade800
            : Colors.red.shade700);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(producto.nombreProducto, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('SKU: ${producto.sku}', style: theme.textTheme.titleMedium),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Precio de Venta', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600)),
                Text(currencyFormatter.format(producto.precio), style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('Existencias', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600)),
                Text(producto.existencias.toString(), style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: stockColor)),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStockManagement(BuildContext context, Producto producto) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Expanded(child: ElevatedButton.icon(icon: const Icon(Icons.remove_circle_outline), label: const Text('Quitar'), onPressed: () => _mostrarDialogoAjuste(context, producto, false), style: ElevatedButton.styleFrom(backgroundColor: Colors.orange.shade800, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16)))),
        const SizedBox(width: 16),
        Expanded(child: ElevatedButton.icon(icon: const Icon(Icons.add_circle_outline), label: const Text('Añadir'), onPressed: () => _mostrarDialogoAjuste(context, producto, true), style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16)))),
      ],
    );
  }
  
  Widget _buildInfoSection(BuildContext context, Producto producto) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _infoTile(Icons.category_outlined, 'Categoría', producto.categoria),
        _infoTile(Icons.description_outlined, 'Descripción', producto.descripcion),
        _infoTile(Icons.store_outlined, 'Proveedor', producto.proveedor),
        _infoTile(Icons.trending_up_rounded, 'Total Entradas', '${producto.totalEntradas} unidades'),
        _infoTile(Icons.trending_down_rounded, 'Total Salidas', '${producto.totalSalidas} unidades'),
    ]);
  }

  Widget _infoTile(IconData icon, String title, String? value) {
    return Card(margin: const EdgeInsets.symmetric(vertical: 4), child: ListTile(leading: Icon(icon, color: Colors.grey.shade600), title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(value ?? 'No especificado', style: Theme.of(context).textTheme.bodyLarge)));
  }

  Widget _buildHistorialSection(BuildContext context, ProductoController controller) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Historial de Movimientos', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        if (controller.cargandoHistorial)
          const Center(child: Padding(padding: EdgeInsets.all(20.0), child: CircularProgressIndicator()))
        else if (controller.historialProducto.isEmpty)
          const Center(child: Padding(padding: EdgeInsets.all(20.0), child: Text('Aún no hay movimientos para este producto.')))
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.historialProducto.length,
            itemBuilder: (context, index) {
              final movimiento = controller.historialProducto[index];
              return _buildHistorialTile(context, movimiento);
            },
          ),
      ],
    );
  }

  Widget _buildHistorialTile(BuildContext context, Movimiento movimiento) {
    final theme = Theme.of(context);
    final isEntrada = movimiento.tipo == TipoMovimiento.entrada;
    final isSalida = movimiento.tipo == TipoMovimiento.salida;
    final iconData = isEntrada ? Icons.arrow_upward_rounded : (isSalida ? Icons.arrow_downward_rounded : Icons.sync_alt_rounded);
    final color = isEntrada ? Colors.green.shade700 : (isSalida ? Colors.orange.shade800 : Colors.blue.shade700);
    final cantidadString = '${isEntrada ? '+' : '-'}${movimiento.cantidad}';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            CircleAvatar(backgroundColor: color.withAlpha(38), child: Icon(iconData, color: color)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(movimiento.descripcion ?? 'Movimiento manual', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('Por: ${movimiento.usuarioNombre}', style: theme.textTheme.bodySmall),
                  const SizedBox(height: 2),
                  Text(DateFormat('dd/MM/yyyy HH:mm').format(movimiento.fecha.toDate()), style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey.shade600)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(cantidadString, style: theme.textTheme.titleLarge?.copyWith(color: color, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('Stock: ${movimiento.stockResultante}', style: theme.textTheme.bodyMedium),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AjusteStockDialog extends StatefulWidget {
  final Producto producto;
  final bool esSuma;
  const _AjusteStockDialog({required this.producto, required this.esSuma});

  @override
  State<_AjusteStockDialog> createState() => _AjusteStockDialogState();
}

class _AjusteStockDialogState extends State<_AjusteStockDialog> {
  final _formKey = GlobalKey<FormState>();
  final _cantidadController = TextEditingController();
  final _descripcionController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _cantidadController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final cantidad = int.parse(_cantidadController.text);
    final nuevasExistencias = widget.esSuma ? widget.producto.existencias + cantidad : widget.producto.existencias - cantidad;
    final productoActualizado = widget.producto.copyWith(existencias: nuevasExistencias);
    final descripcionMovimiento = _descripcionController.text.isNotEmpty ? _descripcionController.text : (widget.esSuma ? 'Entrada manual' : 'Salida manual');
    final productoController = context.read<ProductoController>();
    await productoController.updateProducto(productoActualizado, descripcionMovimiento: descripcionMovimiento);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('${widget.esSuma ? "Añadir" : "Quitar"} Stock'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _cantidadController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Cantidad *', border: OutlineInputBorder()), autofocus: true,
              validator: (value) {
                if (value == null || value.isEmpty) return 'Ingresa una cantidad';
                final cantidad = int.tryParse(value);
                if (cantidad == null || cantidad <= 0) return 'Ingresa un número válido';
                if (!widget.esSuma && cantidad > widget.producto.existencias) return 'No puedes quitar más del stock actual';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(controller: _descripcionController, decoration: const InputDecoration(labelText: 'Motivo (opcional)', border: OutlineInputBorder(), hintText: 'Ej: Venta, Devolución, etc.')),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: _isLoading ? null : () => Navigator.of(context).pop(), child: const Text('Cancelar')),
        ElevatedButton(onPressed: _isLoading ? null : _submit, child: _isLoading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white))) : const Text('Confirmar')),
      ],
    );
  }
}
