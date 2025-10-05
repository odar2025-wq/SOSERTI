import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../modelos/producto.dart';
import '../../servicios/firestore_service.dart';
import '../../servicios/auth_service.dart';

class AjustarStockVista extends StatefulWidget {
  final Producto producto;
  const AjustarStockVista({super.key, required this.producto});

  @override
  State<AjustarStockVista> createState() => _AjustarStockVistaState();
}

class _AjustarStockVistaState extends State<AjustarStockVista> {
  final _formKey = GlobalKey<FormState>();
  String _tipoMovimiento = 'Ajuste';
  late TextEditingController _cantidadController;
  late TextEditingController _notasController;

  // Lista de movimientos predeterminados
  final List<String> _movimientosPredeterminados = [
    'Venta', 'Compra de proveedor', 'Devolución de cliente', 
    'Pérdida/Daño', 'Ajuste de inventario'
  ];
  String? _motivoSeleccionado;

  @override
  void initState() {
    super.initState();
    _cantidadController = TextEditingController();
    _notasController = TextEditingController();
  }

  @override
  void dispose() {
    _cantidadController.dispose();
    _notasController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final cantidad = int.tryParse(_cantidadController.text);
    if (cantidad == null || cantidad <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('La cantidad debe ser un número positivo.')));
      return;
    }

    final firestoreService = context.read<FirestoreService>();
    final userId = context.read<AuthService>().usuario?.uid ?? 'unknown_user';

    try {
      await firestoreService.ajustarStock(
        productoId: widget.producto.id,
        tipoMovimiento: _tipoMovimiento,
        cantidad: cantidad,
        notas: _notasController.text,
        idUsuario: userId,
      );
      Navigator.of(context).pop(); // Cierra el modal
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Stock actualizado con éxito.')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al actualizar el stock: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom, 
        left: 16, right: 16, top: 20
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Ajustar Stock de: ${widget.producto.nombreProducto}', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Stock Actual: ${widget.producto.existencias}', style: theme.textTheme.titleMedium),
              const SizedBox(height: 20),

              // --- TIPO DE MOVIMIENTO ---
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'Entrada', label: Text('Entrada'), icon: Icon(Icons.add)),
                  ButtonSegment(value: 'Salida', label: Text('Salida'), icon: Icon(Icons.remove)),
                  ButtonSegment(value: 'Ajuste', label: Text('Ajuste'), icon: Icon(Icons.compare_arrows)),
                ],
                selected: {_tipoMovimiento},
                onSelectionChanged: (Set<String> newSelection) {
                  setState(() {
                    _tipoMovimiento = newSelection.first;
                  });
                },
              ),
              const SizedBox(height: 20),

              // --- CANTIDAD ---
              TextFormField(
                controller: _cantidadController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: _tipoMovimiento == 'Ajuste' ? 'Cantidad Final' : 'Cantidad a ${_tipoMovimiento == 'Entrada' ? 'Añadir' : 'Quitar'}',
                  border: const OutlineInputBorder(),
                ),
                validator: (value) => (value == null || value.isEmpty) ? 'Campo requerido' : null,
              ),
              const SizedBox(height: 20),

              // --- MOVIMIENTOS PREDETERMINADOS ---
              Text('Motivos comunes', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8.0,
                runSpacing: 4.0,
                children: _movimientosPredeterminados.map((motivo) {
                  final isSelected = motivo == _motivoSeleccionado;
                  return ChoiceChip(
                    label: Text(motivo),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _motivoSeleccionado = motivo;
                          _notasController.text = motivo;
                        } else {
                          _motivoSeleccionado = null;
                          _notasController.clear();
                        }
                      });
                    },
                    selectedColor: theme.colorScheme.primary,
                    labelStyle: TextStyle(color: isSelected ? theme.colorScheme.onPrimary : null),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // --- NOTAS ---
              TextFormField(
                controller: _notasController,
                decoration: const InputDecoration(
                  labelText: 'Notas (Opcional)',
                  hintText: 'Describe el motivo del ajuste...',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
                validator: (value) => (value == null || value.isEmpty) ? 'Debes añadir una nota' : null,
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                child: const Text('Guardar Ajuste'),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
