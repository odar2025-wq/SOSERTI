import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../modelos/producto.dart';
import '../../servicios/firestore_service.dart';

class AddEditProductoVista extends StatefulWidget {
  final String? productoId;

  const AddEditProductoVista({super.key, this.productoId});

  @override
  State<AddEditProductoVista> createState() => _AddEditProductoVistaState();
}

class _AddEditProductoVistaState extends State<AddEditProductoVista> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isInit = true;
  var _producto = Producto(
    id: '', 
    nombreProducto: '', 
    sku: '', 
    descripcionProducto: '', 
    existencias: 0, 
    precio: 0.0, 
    urlImagen: '', 
    categoria: '', 
    marca: ''
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit && widget.productoId != null) {
      _loadProducto();
    }
    _isInit = false;
  }

  Future<void> _loadProducto() async {
    setState(() => _isLoading = true);
    final firestoreService = context.read<FirestoreService>();
    try {
      final prod = await firestoreService.getProducto(widget.productoId!).first;
      setState(() {
        _producto = prod;
        _isLoading = false;
      });
    } catch (e) {
      // Manejar error
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al cargar el producto: $e')));
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    setState(() => _isLoading = true);

    final firestoreService = context.read<FirestoreService>();

    try {
      await firestoreService.setProducto(_producto);
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Producto guardado con éxito'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.productoId == null ? 'Añadir Producto' : 'Editar Producto'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      TextFormField(
                        initialValue: _producto.nombreProducto,
                        decoration: const InputDecoration(labelText: 'Nombre del Producto'),
                        validator: (value) => (value == null || value.isEmpty) ? 'Campo requerido' : null,
                        onSaved: (value) => _producto = _producto.copyWith(nombreProducto: value),
                      ),
                      // ... otros campos del formulario ...
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _submitForm,
                        child: const Text('Guardar'),
                      )
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
