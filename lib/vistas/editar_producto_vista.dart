import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../modelos/producto.dart';
import '../servicios/firestore_service.dart';

class EditarProductoVista extends StatefulWidget {
  final Producto producto;

  const EditarProductoVista({super.key, required this.producto});

  @override
  _EditarProductoVistaState createState() => _EditarProductoVistaState();
}

class _EditarProductoVistaState extends State<EditarProductoVista> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nombreController;
  late TextEditingController _skuController;
  late TextEditingController _descripcionController;
  late TextEditingController _existenciasController;
  late TextEditingController _precioController;
  late TextEditingController _urlImagenController;
  late TextEditingController _categoriaController;
  late TextEditingController _marcaController;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.producto.nombreProducto);
    _skuController = TextEditingController(text: widget.producto.sku);
    _descripcionController = TextEditingController(text: widget.producto.descripcionProducto);
    _existenciasController = TextEditingController(text: widget.producto.existencias.toString());
    _precioController = TextEditingController(text: widget.producto.precio.toString());
    _urlImagenController = TextEditingController(text: widget.producto.urlImagen);
    _categoriaController = TextEditingController(text: widget.producto.categoria);
    _marcaController = TextEditingController(text: widget.producto.marca);
  }

  @override
  Widget build(BuildContext context) {
    final firestoreService = Provider.of<FirestoreService>(context, listen: false);

    return Scaffold(
      appBar: AppBar(title: Text('Editar Producto')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nombreController,
                decoration: InputDecoration(labelText: 'Nombre del Producto'),
                validator: (value) => value == null || value.isEmpty ? 'Campo requerido' : null,
              ),
              TextFormField(
                controller: _skuController,
                decoration: InputDecoration(labelText: 'SKU'),
                validator: (value) => value == null || value.isEmpty ? 'Campo requerido' : null,
              ),
              TextFormField(
                controller: _descripcionController,
                decoration: InputDecoration(labelText: 'Descripción'),
                validator: (value) => value == null || value.isEmpty ? 'Campo requerido' : null,
              ),
              TextFormField(
                controller: _existenciasController,
                decoration: InputDecoration(labelText: 'Existencias'),
                keyboardType: TextInputType.number,
                validator: (value) => value == null || value.isEmpty ? 'Campo requerido' : null,
              ),
              TextFormField(
                controller: _precioController,
                decoration: InputDecoration(labelText: 'Precio'),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                validator: (value) => value == null || value.isEmpty ? 'Campo requerido' : null,
              ),
              TextFormField(
                controller: _urlImagenController,
                decoration: InputDecoration(labelText: 'URL de la Imagen'),
              ),
              TextFormField(
                controller: _categoriaController,
                decoration: InputDecoration(labelText: 'Categoría'),
              ),
              TextFormField(
                controller: _marcaController,
                decoration: InputDecoration(labelText: 'Marca'),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    final productoActualizado = Producto(
                      id: widget.producto.id,
                      nombreProducto: _nombreController.text,
                      sku: _skuController.text,
                      descripcionProducto: _descripcionController.text,
                      existencias: int.parse(_existenciasController.text),
                      precio: double.parse(_precioController.text),
                      urlImagen: _urlImagenController.text,
                      categoria: _categoriaController.text,
                      marca: _marcaController.text,
                    );
                    firestoreService.setProducto(productoActualizado);
                    Navigator.pop(context);
                  }
                },
                child: Text('Guardar Cambios'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
