import 'package:app_transportes_unap_estudiantes/auth/models/user_models.dart';
import 'package:app_transportes_unap_estudiantes/services/firestore_service.dart';
import 'package:app_transportes_unap_estudiantes/students/viewmodels/account_view_model.dart';
import 'package:app_transportes_unap_estudiantes/utils/theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class EditProfileModal extends StatefulWidget {
  final UserModel user;

  const EditProfileModal({Key? key, required this.user}) : super(key: key);

  @override
  State<EditProfileModal> createState() => _EditProfileModalState();
}

class _EditProfileModalState extends State<EditProfileModal> {


  final FirebaseFirestore _firestore = FirebaseFirestore.instance;


  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;
  String? _errorMessage;

  late TextEditingController _nombresController;
  late TextEditingController _apellidoPaternoController;
  late TextEditingController _apellidoMaternoController;
  late TextEditingController _emailController;

  List<Map<String, dynamic>> _carreras = [];
  String? _selectedCarreraId;


  @override
  void initState() {
    super.initState();
    _loadInitialData();

    _apellidoPaternoController = TextEditingController(text: widget.user.apellidoPaterno);
    _apellidoMaternoController = TextEditingController(text: widget.user.apellidoMaterno);
    _nombresController = TextEditingController(text: widget.user.nombres);
    _emailController = TextEditingController(text: widget.user.email);
    _selectedCarreraId = widget.user.carreraRef?.id;

  }

  Future<void> _loadInitialData() async {
    final firestoreService = FirestoreService();
    _carreras = await firestoreService.getCarreras();
    setState(() {});
  }


  @override
  void didUpdateWidget(covariant EditProfileModal oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.user.nombres != oldWidget.user.nombres) {
      _nombresController.text = widget.user.nombres;
    }
    if (widget.user.apellidoPaterno != oldWidget.user.apellidoPaterno) {
      _apellidoPaternoController.text = widget.user.apellidoPaterno;
    }

    if (widget.user.apellidoMaterno != oldWidget.user.apellidoMaterno) {
      _apellidoMaternoController.text = widget.user.apellidoMaterno;
    }

    if (widget.user.email != oldWidget.user.email) {
      _emailController.text = widget.user.email;
    }
  }

  @override
  void dispose() {
    _nombresController.dispose();
    _apellidoPaternoController.dispose();
    _apellidoMaternoController.dispose();
    _emailController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16.0,
          right: 16.0,
          top: 12.0,
        ),

      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Editar Perfil',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _apellidoPaternoController,
              decoration: const InputDecoration(
                labelText: 'Apellido Paterno',
                border: OutlineInputBorder(),
              ),
                validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Campor requerido';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _apellidoMaternoController,
              decoration: const InputDecoration(
                labelText: 'Apellido Materno',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Campor requerido';
                }
                return null;
              },              
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nombresController,
              decoration: const InputDecoration(
                labelText: 'Nombres',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Campor requerido';
                }
                return null;
              },
            ),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Correo electrónico',
                border: OutlineInputBorder(),
                helperText: 'Ingrese su correo institucional (ej: codigo@est.unap.edu.pe)',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Campo requerido'; // Corregí un pequeño typo aquí ("Campor")
                }
                const String requiredDomain = '@est.unap.edu.pe';

                if (!(_emailController.text.trim().endsWith(requiredDomain)) ) { // Añadí .trim() por seguridad
                    return 'Debe ingresar un correo institucional';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedCarreraId,
              decoration: const InputDecoration(labelText: 'Carrera'),
              items: _carreras.map<DropdownMenuItem<String>>((carrera) {
                return DropdownMenuItem<String>(
                  value: carrera['id'] as String,
                  child: Text(carrera['nombre'] as String),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCarreraId = value;
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Seleccione una carrera';
                }
                return null;
              },            
            ),
            const SizedBox(width: 8),
            if (_errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Center(
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red, fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('Cancelar'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(

                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      if (_isSaving) return;

                      setState(() { _isSaving = true; _errorMessage = null; }); 

                      final viewModel = context.read<AccountViewModel>();
                      final firestore = FirebaseFirestore.instance;
                      final carreraRef = firestore.collection('carreras').doc(_selectedCarreraId!);

                      final data = {
                        'apellido_paterno': _apellidoPaternoController.text.trim(),
                        'apellido_materno': _apellidoMaternoController.text.trim(),
                        'nombres': _nombresController.text.trim(),
                        'correo': _emailController.text.trim(),
                        'carrera_ref': carreraRef,
                      };

                      final result = await viewModel.updateUserProfile(data);

                      if (!mounted) return;

                      setState(() { _isSaving = false; });

                      if (result.success) {
                        Navigator.of(context).pop(); // Cierra el modal solo si fue exitoso
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Perfil actualizado correctamente.')),
                        );
                      } else {
                        setState(() {
                          _errorMessage = result.errorMessage;
                          _isSaving = false;
                        });
                      }
                    }
                  },
                  child: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Guardar'),
            
                ),

              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
        ),
      ),
    );
  }
}
