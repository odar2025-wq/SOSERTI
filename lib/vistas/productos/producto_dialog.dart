import 'package:flutter/material.dart';
import 'package:gestion_inventarios_soserti/modelos/producto_modelo.dart';

class ProductoDialog extends StatefulWidget {
  final Producto? producto;

  const ProductoDialog({super.key, this.producto});

  @override
  State<ProductoDialog> createState() => _ProductoDialogState();
}

class _ProductoDialogState extends State<ProductoDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreController;
  late TextEditingController _skuController;
  late TextEditingController _descripcionController;
  late TextEditingController _existenciasController;
  late TextEditingController _precioController;
  late TextEditingController _categoriaController;
  late TextEditingController _proveedorController;

  @override
  void initState() {
    super.initState();
    _nombreController =
        TextEditingController(text: widget.producto?.nombreProducto ?? '');
    _skuController = TextEditingController(text: widget.producto?.sku ?? '');
    _descripcionController =
        TextEditingController(text: widget.producto?.descripcion ?? '');
    _existenciasController = TextEditingController(
        text: widget.producto?.existencias.toString() ?? '');
    _precioController =
        TextEditingController(text: widget.producto?.precio.toString() ?? '');
    _categoriaController =
        TextEditingController(text: widget.producto?.categoria ?? '');
   
    _proveedorController =
        TextEditingController(text: widget.producto?.proveedor ?? '');
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _skuController.dispose();
    _descripcionController.dispose();
    _existenciasController.dispose();
    _precioController.dispose();
    _categoriaController.dispose();
    _proveedorController.dispose();
    super.dispose();
  }

  void _guardar() {
    if (_formKey.currentState?.validate() ?? false) {
      final producto = Producto(
        id: widget.producto?.id,
        nombreProducto: _nombreController.text,
        sku: _skuController.text,
        descripcion: _descripcionController.text,
        existencias: int.tryParse(_existenciasController.text) ?? 0,
        precio: double.tryParse(_precioController.text) ?? 0.0,
        categoria: _categoriaController.text,
        proveedor: _proveedorController.text,
      );
      Navigator.of(context).pop(producto);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title:
          Text(widget.producto == null ? 'Añadir Producto' : 'Editar Producto'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                  controller: _nombreController,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                  validator: (val) => val!.isEmpty ? 'Campo requerido' : null),
              TextFormField(
                  controller: _skuController,
                  decoration: const InputDecoration(labelText: 'SKU'),
                  validator: (val) => val!.isEmpty ? 'Campo requerido' : null),
              TextFormField(
                  controller: _descripcionController,
                  decoration: const InputDecoration(labelText: 'Descripción'),
                  validator: (val) => val!.isEmpty ? 'Campo requerido' : null),
              TextFormField(
                  controller: _existenciasController,
                  decoration: const InputDecoration(labelText: 'Existencias'),
                  keyboardType: TextInputType.number,
                  validator: (val) => val!.isEmpty ? 'Campo requerido' : null),
              TextFormField(
                  controller: _precioController,
                  decoration: const InputDecoration(labelText: 'Precio'),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: (val) => val!.isEmpty ? 'Campo requerido' : null),
              TextFormField(
                  controller: _categoriaController,
                  decoration: const InputDecoration(labelText: 'Categoría'),
                  validator: (val) => val!.isEmpty ? 'Campo requerido' : null),
              TextFormField(
                  controller: _proveedorController,
                  decoration: const InputDecoration(labelText: 'Proveedor'),
                  validator: (val) => val!.isEmpty ? 'Campo requerido' : null),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar')),
        ElevatedButton(onPressed: _guardar, child: const Text('Guardar')),
      ],
    );
  }
}
