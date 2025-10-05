import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'dart:developer' as developer;
import 'package:cloud_firestore/cloud_firestore.dart';

import '../modelos/producto.dart';
import '../modelos/movimiento_historial.dart';
import '../servicios/firestore_service.dart';
import '../servicios/auth_service.dart';

class ProductoFormVista extends StatefulWidget {
  final String? productoId;

  const ProductoFormVista({super.key, this.productoId});

  @override
  State<ProductoFormVista> createState() => _ProductoFormVistaState();
}

class _ProductoFormVistaState extends State<ProductoFormVista> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombreController;
  late final TextEditingController _descripcionController;
  late final TextEditingController _precioController;
  late final TextEditingController _stockController;
  late final TextEditingController _skuController;
  late final TextEditingController _marcaController;
  late final TextEditingController _urlImagenController;
  
  String _categoriaSeleccionada = 'Electrónica';
  final _categorias = ['Electrónica', 'Software', 'Oficina', 'Accesorios', 'Redes', 'Almacenamiento', 'Audio', 'Ropa', 'Hogar', 'Juguetes', 'Alimentos'];
  final _uuid = const Uuid();
  
  Producto? _productoActual;
  bool _isLoading = true;
  bool get _isEditing => widget.productoId != null;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController();
    _descripcionController = TextEditingController();
    _precioController = TextEditingController();
    _stockController = TextEditingController();
    _skuController = TextEditingController();
    _marcaController = TextEditingController();
    _urlImagenController = TextEditingController();

    if (_isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _cargarDatosProducto());
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _cargarDatosProducto() async {
    final firestoreService = context.read<FirestoreService>();
    try {
      // CORRECCIÓN: Usar .first para convertir el Stream en un Future y obtener un solo valor.
      final producto = await firestoreService.getProducto(widget.productoId!).first;
      if (mounted) {
        setState(() {
          _productoActual = producto;
          _nombreController.text = producto.nombreProducto;
          _descripcionController.text = producto.descripcionProducto;
          _precioController.text = producto.precio.toStringAsFixed(2);
          _stockController.text = producto.existencias.toString();
          _skuController.text = producto.sku;
          _marcaController.text = producto.marca;
          _urlImagenController.text = producto.urlImagen;
          if (_categorias.contains(producto.categoria)) {
            _categoriaSeleccionada = producto.categoria;
          }
          _isLoading = false;
        });
      }
    } catch (e, s) {
      developer.log('Error al cargar producto', name: 'ProductoFormVista', error: e, stackTrace: s);
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error al cargar. Inténtelo de nuevo.')));
        context.pop();
      }
    }
  }

  @override
  void dispose() {
    _nombreController.dispose(); _descripcionController.dispose(); _precioController.dispose();
    _stockController.dispose(); _skuController.dispose(); _marcaController.dispose(); _urlImagenController.dispose();
    super.dispose();
  }

  Future<void> _guardarProducto() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final firestoreService = context.read<FirestoreService>();
    final userId = context.read<AuthService>().usuario?.uid ?? 'sistema';
    final int stockAnterior = _productoActual?.existencias ?? 0;
    final int nuevoStock = int.tryParse(_stockController.text) ?? stockAnterior;

    final productoAGuardar = (_isEditing ? _productoActual! : Producto(
      id: 'prod_${_uuid.v4()}', nombreProducto: '', sku: '', descripcionProducto: '', existencias: 0, precio: 0, categoria: '', marca: '', urlImagen: ''
    )).copyWith(
      nombreProducto: _nombreController.text, descripcionProducto: _descripcionController.text, precio: double.tryParse(_precioController.text) ?? 0.0,
      existencias: nuevoStock, sku: _skuController.text, categoria: _categoriaSeleccionada, marca: _marcaController.text, urlImagen: _urlImagenController.text,
    );

    try {
      await firestoreService.setProducto(productoAGuardar);

      if (_isEditing && nuevoStock != stockAnterior) {
        final movimiento = MovimientoHistorial(
          id: 'hist_${_uuid.v4()}', fechaHora: Timestamp.now(), tipo: 'Ajuste Manual', cantidadCambiada: nuevoStock - stockAnterior,
          nuevaCantidad: nuevoStock, notas: 'Actualización desde formulario.', idUsuario: userId,
        );
        await firestoreService.addHistorialMovimiento(productoAGuardar.id, movimiento);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Producto ${(_isEditing ? 'actualizado' : 'creado')} con éxito.')));
        context.go('/inventario');
      }
    } catch (e, s) {
      developer.log('Error al guardar', name: 'ProductoFormVista', error: e, stackTrace: s);
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error al guardar.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _isEditing) {
      return Scaffold(appBar: AppBar(title: const Text('Editar Producto')), body: const Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Editar Producto' : 'Añadir Producto')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _buildSectionCard('Información Básica', [
              _buildTextFormField(controller: _nombreController, label: 'Nombre del Producto'),
              _buildTextFormField(controller: _descripcionController, label: 'Descripción', maxLines: 3),
              Row(children: [ 
                Expanded(child: _buildTextFormField(controller: _marcaController, label: 'Marca')),
                const SizedBox(width: 10),
                Expanded(child: _buildTextFormField(controller: _skuController, label: 'SKU')),
              ]),
            ]),
            _buildSectionCard('Inventario y Precio', [
              _buildDropdownCategorias(),
              Row(children: [
                Expanded(child: _buildTextFormField(controller: _precioController, label: 'Precio', keyboardType: const TextInputType.numberWithOptions(decimal: true))),
                const SizedBox(width: 10),
                Expanded(child: _buildTextFormField(controller: _stockController, label: 'Existencias', keyboardType: TextInputType.number)),
              ]),
            ]),
            _buildSectionCard('Imagen del Producto', [_buildImagePicker()]),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () => context.pop(), child: const Text('Cancelar')),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  icon: const Icon(Icons.save_alt_outlined),
                  label: const Text('Guardar Producto'),
                  onPressed: _isLoading ? null : _guardarProducto,
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
                ),
              ],
            ),
            if (_isLoading) const Center(child: Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator())),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(String title, List<Widget> children) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text(title, style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 16), ...children],
        ),
      ),
    );
  }

  Widget _buildTextFormField({required TextEditingController controller, required String label, int maxLines = 1, TextInputType? keyboardType}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder(), filled: true, fillColor: Colors.grey[100]),
        maxLines: maxLines, keyboardType: keyboardType,
        validator: (v) {
          if (v == null || v.isEmpty) return 'Este campo es requerido.';
          if (keyboardType != null && num.tryParse(v) == null) return 'Ingrese un número válido.';
          return null;
        },
      ),
    );
  }

  Widget _buildDropdownCategorias() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: DropdownButtonFormField<String>(
        initialValue: _categoriaSeleccionada, items: _categorias.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
        onChanged: (v) => setState(() => _categoriaSeleccionada = v!),
        decoration: InputDecoration(labelText: 'Categoría', border: const OutlineInputBorder(), filled: true, fillColor: Colors.grey[100]),
        validator: (v) => v == null ? 'Seleccione una categoría' : null,
      ),
    );
  }

  Widget _buildImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 150, width: double.infinity, decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8)),
          child: _urlImagenController.text.isNotEmpty
              ? Image.network(_urlImagenController.text, fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(Icons.broken_image, color: Colors.grey))
              : const Center(child: Icon(Icons.image, size: 50, color: Colors.grey)),
        ),
        const SizedBox(height: 8),
        _buildTextFormField(controller: _urlImagenController, label: 'URL de la Imagen'),
      ],
    );
  }
}
