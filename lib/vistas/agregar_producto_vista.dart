import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../modelos/producto.dart';
import '../servicios/firestore_service.dart';

class AgregarProductoVista extends StatefulWidget {
  const AgregarProductoVista({super.key});

  @override
  _AgregarProductoVistaState createState() => _AgregarProductoVistaState();
}

class _AgregarProductoVistaState extends State<AgregarProductoVista> {
  final _formKey = GlobalKey<FormState>();
  var uuid = Uuid();

  final _nombreController = TextEditingController();
  final _skuController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _existenciasController = TextEditingController();
  final _precioController = TextEditingController();
  final _urlImagenController = TextEditingController();
  final _categoriaController = TextEditingController();
  final _marcaController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final firestoreService = Provider.of<FirestoreService>(context, listen: false);

    return Scaffold(
      appBar: AppBar(title: Text('Agregar Producto')),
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
                    final producto = Producto(
                      id: uuid.v4(),
                      nombreProducto: _nombreController.text,
                      sku: _skuController.text,
                      descripcionProducto: _descripcionController.text,
                      existencias: int.parse(_existenciasController.text),
                      precio: double.parse(_precioController.text),
                      urlImagen: _urlImagenController.text,
                      categoria: _categoriaController.text,
                      marca: _marcaController.text,
                    );
                    firestoreService.setProducto(producto);
                    Navigator.pop(context);
                  }
                },
                child: Text('Agregar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
