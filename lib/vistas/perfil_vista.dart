import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';
import 'dart:io';

import '../servicios/auth_service.dart';
import '../servicios/theme_provider.dart';

class PerfilVista extends StatefulWidget {
  const PerfilVista({super.key});

  @override
  State<PerfilVista> createState() => _PerfilVistaState();
}

class _PerfilVistaState extends State<PerfilVista> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreController;
  bool _isEditing = false;
  bool _isLoading = false;
  File? _image;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final authService = Provider.of<AuthService>(context, listen: false);
    _nombreController = TextEditingController(text: authService.usuario?.nombreCompleto ?? '');
  }

  @override
  void dispose() {
    _nombreController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (pickedFile != null) {
      setState(() => _image = File(pickedFile.path));
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      await authService.updateUserProfile(
        nombreCompleto: _nombreController.text.trim(),
        image: _image,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Perfil actualizado con éxito'), backgroundColor: Colors.green));
        setState(() => _isEditing = false);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al actualizar: $e'), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _signOut() async {
      final authService = context.read<AuthService>();
      await authService.signOut();
      if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    final themeProvider = context.watch<ThemeProvider>();
    final theme = Theme.of(context);

    if (authService.usuario == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    ImageProvider<Object> backgroundImage;
    if (_image != null) {
      backgroundImage = FileImage(_image!); 
    } else if (authService.usuario!.urlFoto.isNotEmpty) {
      backgroundImage = NetworkImage(authService.usuario!.urlFoto);
    } else {
      backgroundImage = const AssetImage('assets/placeholder_avatar.png');
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Mi Perfil')),
      body: AbsorbPointer(
        absorbing: _isLoading,
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.all(16.0),
              children: <Widget>[
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: _isEditing ? _pickImage : null,
                            child: Stack(alignment: Alignment.bottomRight, children: [
                              CircleAvatar(radius: 60, backgroundImage: backgroundImage),
                              if (_isEditing) CircleAvatar(backgroundColor: theme.primaryColor, radius: 20, child: const Icon(Icons.camera_alt, color: Colors.white)),
                            ]),
                          ),
                          const SizedBox(height: 24),
                          TextFormField(
                            controller: _nombreController,
                            decoration: const InputDecoration(labelText: 'Nombre Completo', border: OutlineInputBorder()),
                            enabled: _isEditing,
                            validator: (v) => (v == null || v.isEmpty) ? 'El nombre no puede estar vacío' : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(initialValue: authService.usuario?.correo ?? '', decoration: const InputDecoration(labelText: 'Correo Electrónico', border: OutlineInputBorder()), readOnly: true),
                          const SizedBox(height: 24),
                          if (_isEditing)
                            Row(children: [
                              Expanded(child: OutlinedButton(onPressed: () => setState(() { _isEditing = false; _image = null; _nombreController.text = authService.usuario?.nombreCompleto ?? ''; }), child: const Text('Cancelar'))),
                              const SizedBox(width: 10),
                              Expanded(child: ElevatedButton.icon(icon: const Icon(Icons.save), label: const Text('Guardar'), onPressed: _saveProfile)),
                            ])
                          else
                            ElevatedButton.icon(icon: const Icon(Icons.edit), label: const Text('Editar Perfil'), style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)), onPressed: () => setState(() => _isEditing = true)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: SwitchListTile(
                    title: const Text('Modo Oscuro'),
                    value: themeProvider.themeMode == ThemeMode.dark,
                    onChanged: (value) => themeProvider.setThemeMode(value ? ThemeMode.dark : ThemeMode.light),
                    secondary: const Icon(Icons.dark_mode_outlined),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    title: Text('Cerrar Sesión', style: TextStyle(color: theme.colorScheme.error)),
                    leading: Icon(Icons.logout, color: theme.colorScheme.error),
                    onTap: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Confirmar'),
                          content: const Text('¿Estás seguro de que quieres cerrar sesión?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancelar')),
                            TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Cerrar Sesión')),
                          ],
                        ),
                      );
                      if (confirm == true) _signOut();
                    },
                  ),
                ),
              ],
            ),
            if (_isLoading) Container(color: Colors.black.withOpacity(0.5), child: const Center(child: CircularProgressIndicator())),
          ],
        ),
      ),
    );
  }
}
