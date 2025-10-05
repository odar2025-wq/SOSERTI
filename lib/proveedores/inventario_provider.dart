import 'dart:async';

import 'package:flutter/material.dart';
import '../servicios/firestore_service.dart';
import '../modelos/producto.dart';

class InventarioProvider with ChangeNotifier {
  final FirestoreService _firestoreService;

  // Estado de filtros y ordenamiento
  String _searchTerm = '';
  String? _selectedCategoria;
  String? _selectedMarca;
  double? _minPrecio;
  double? _maxPrecio;
  String _orderBy = 'nombreProducto';
  bool _descending = false;

  // Controladores de texto
  final TextEditingController minPrecioController = TextEditingController();
  final TextEditingController maxPrecioController = TextEditingController();

  // Listas de filtros dinámicos
  List<String> _categorias = [];
  List<String> _marcas = [];
  bool _isLoadingFilters = true;

  // Getters públicos
  String get searchTerm => _searchTerm;
  String? get selectedCategoria => _selectedCategoria;
  String? get selectedMarca => _selectedMarca;
  String get orderBy => _orderBy;
  bool get descending => _descending;
  List<String> get categorias => _categorias;
  List<String> get marcas => _marcas;
  bool get isLoadingFilters => _isLoadingFilters;

  InventarioProvider(this._firestoreService) {
    minPrecioController.addListener(() => setMinPrecio(minPrecioController.text));
    maxPrecioController.addListener(() => setMaxPrecio(maxPrecioController.text));
    _cargarFiltrosDinamicos();
  }

  @override
  void dispose() {
    minPrecioController.dispose();
    maxPrecioController.dispose();
    super.dispose();
  }

  Future<void> _cargarFiltrosDinamicos() async {
    _isLoadingFilters = true;
    notifyListeners();

    try {
      final todosLosProductos = await _firestoreService.getProductos().first;
      final catSet = <String>{};
      final marcaSet = <String>{};

      for (var producto in todosLosProductos) {
        if (producto.categoria.isNotEmpty) catSet.add(producto.categoria);
        if (producto.marca.isNotEmpty) marcaSet.add(producto.marca);
      }

      _categorias = catSet.toList()..sort();
      _marcas = marcaSet.toList()..sort();

    } catch (e) {
      _categorias = [];
      _marcas = [];
      print("Error al cargar filtros dinámicos: $e");
    }

    _isLoadingFilters = false;
    notifyListeners();
  }

  Stream<List<Producto>> get productosStream {
    return _firestoreService.getProductos(
      filtros: {
        'nombreProducto': _searchTerm,
        'categoria': _selectedCategoria,
        'marca': _selectedMarca,
        'minPrecio': _minPrecio,
        'maxPrecio': _maxPrecio,
      },
      orderBy: _orderBy,
      descending: _descending,
    );
  }

  // Métodos para actualizar el estado
  void setSearchTerm(String value) {
    if (_searchTerm != value) {
      _searchTerm = value;
      notifyListeners();
    }
  }

  void setCategoria(String? value) {
    if (_selectedCategoria != value) {
      _selectedCategoria = value;
      notifyListeners();
    }
  }

  void setMarca(String? value) {
    if (_selectedMarca != value) {
      _selectedMarca = value;
      notifyListeners();
    }
  }

  void setMinPrecio(String value) {
    final newPrice = double.tryParse(value);
    if (_minPrecio != newPrice) {
      _minPrecio = newPrice;
      notifyListeners();
    }
  }

  void setMaxPrecio(String value) {
    final newPrice = double.tryParse(value);
    if (_maxPrecio != newPrice) {
      _maxPrecio = newPrice;
      notifyListeners();
    }
  }

  void setOrderBy(String value) {
    if (_orderBy != value) {
      _orderBy = value;
      notifyListeners();
    }
  }

  void toggleDescending() {
    _descending = !_descending;
    notifyListeners();
  }

  void clearFilters() {
    _searchTerm = '';
    _selectedCategoria = null;
    _selectedMarca = null;
    _minPrecio = null;
    _maxPrecio = null;
    minPrecioController.clear();
    maxPrecioController.clear();
    notifyListeners();
  }
}
