import 'package:app_transportes_unap_estudiantes/auth/viewmodels/auth_view_model.dart';
import 'package:app_transportes_unap_estudiantes/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:app_transportes_unap_estudiantes/services/firestore_service.dart';
import 'package:dropdown_plus_plus/dropdown_plus_plus.dart';

class RegisterModal extends StatefulWidget {
  const RegisterModal({super.key});

  @override
  State<RegisterModal> createState() => _RegisterModalState();
}

class _RegisterModalState extends State<RegisterModal> {
  final _formKey = GlobalKey<FormState>();
  final firestoreService = FirestoreService();
  final _authViewModel = AuthViewModel();

  // Controladores
  final _apellidoPaternoController = TextEditingController();
  final _apellidoMaternoController = TextEditingController();
  final _nombresController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Datos cargados desde Firestore
  List<Map<String, dynamic>> _roles = [];
  List<Map<String, dynamic>> _carreras = [];
  String? _selectedRolId;
  String? _selectedCarreraId;
  bool _isLoading = true;
  bool _isRegistering = false;
  String? _errorMessage; 
  
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final roles = await firestoreService.getRoles();
      final carreras = await firestoreService.getCarreras();

      final estudianteRol = roles.firstWhere(
        (rol) => (rol['nombre'] as String).toUpperCase() == "ESTUDIANTE",
        orElse: () => roles.first,
      );

      setState(() {
        _roles = roles;
        _carreras = carreras;
        _selectedRolId = estudianteRol['id'] as String;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error cargando datos: $e");
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _registerUser() async {
    setState(() {
      _errorMessage = null;
    });
    
    if (_formKey.currentState!.validate() && !_isRegistering) {
      if (_passwordController.text != _confirmPasswordController.text) {
        setState(() {
          _errorMessage = 'Las contraseñas no coinciden.';
        });
        return;
      }
      const String requiredDomain = '@est.unap.edu.pe';

      if (!(_emailController.text.endsWith(requiredDomain)) ) {
        setState(() {
          _errorMessage = 'Debe ingresar un correo institucional';
        });
        return;
      }
      
      setState(() {
        _isRegistering = true;
      });

      try {
        await _authViewModel.registerUser(
          email: _emailController.text,
          password: _passwordController.text,
          nombres: _nombresController.text,
          apellidoPaterno: _apellidoPaternoController.text,
          apellidoMaterno: _apellidoMaternoController.text,
          rolId: _selectedRolId!,
          carreraId: _selectedCarreraId!,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Usuario registrado con éxito!')),
        );
        Navigator.pop(context);
      } catch (e) {
        debugPrint("Error al registrar: $e");
        setState(() {
          // Asigna el mensaje de error a la variable de estado
          _errorMessage = e.toString();
        });
      } finally {
        if (mounted) {
          setState(() {
            _isRegistering = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 12,
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(0),
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Crear Cuenta",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      _buildTextField(_apellidoPaternoController, "Apellido paterno"),
                      _buildTextField(_apellidoMaternoController, "Apellido materno"),
                      _buildTextField(_nombresController, "Nombres"),
                      _buildTextField(
                        _emailController,
                        "Correo electrónico",
                        email: true,
                        helperText: 'Ingrese su correo institucional (ej:prueba@est.unap.edu.pe)',
                      ),                      
                    DropdownFormField<Map<String, dynamic>>(
                      decoration: _inputDecoration("Carrera"),
                      onChanged: (dynamic value) {
                        if (value == null) {
                          setState(() => _selectedCarreraId = null);
                          return;
                        }
                        setState(() {
                          _selectedCarreraId = (value as Map<String, dynamic>)['id'] as String?;
                        });
                      },
                      validator: (dynamic value) {
                        if (value == null) return 'Selecciona una carrera';
                        return null;
                      },
                      displayItemFn: (dynamic item) => Text((item ?? {})['nombre'] ?? ''),
                      findFn: (dynamic filter) async {
                        final q = (filter ?? '').toString().trim().toLowerCase();
                        if (q.isEmpty) return _carreras;
                        return _carreras.where((c) {
                          final nombre = (c['nombre'] ?? '').toString().toLowerCase();
                          return nombre.contains(q);
                        }).toList();
                      },
                      selectedFn: (dynamic item1, dynamic item2) {
                        if (item1 == null || item2 == null) return false;
                        return item1['id'] == item2['id'];
                      },
                      filterFn: (dynamic item, String? filter) {
                        if (filter == null || filter.isEmpty) return true;
                        return (item['nombre'] ?? '')
                            .toString()
                            .toLowerCase()
                            .contains(filter.toLowerCase());
                      },
                      dropdownItemFn: (dynamic item, int position, bool focused, bool selected, Function() onTap) {
                        return ListTile(
                          title: Text(item['nombre'] ?? ''),
                          onTap: onTap,
                        );
                      },
                      emptyText: 'No se encontraron resultados',
                      dropdownHeight: 150.0

                    ),


                      const SizedBox(height: 15),
                      _buildTextField(_passwordController, "Contraseña", password: true),
                      _buildTextField(_confirmPasswordController, "Confirmar contraseña", password: true),
                      
                      // Muestra el mensaje de error aquí
                      if (_errorMessage != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(color: Colors.red),
                            textAlign: TextAlign.center,
                          ),
                        ),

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
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2A3F5F),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 40),
                            ),
                            onPressed: _isRegistering ? null : _registerUser,
                            child: _isRegistering
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text("Crear cuenta"),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {bool email = false, bool password = false, String? helperText}) {
    
    // Si NO es un campo de contraseña, usa la implementación simple
    if (!password) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: TextFormField(
          controller: controller,
          keyboardType: email ? TextInputType.emailAddress : TextInputType.text,
          decoration: _inputDecoration(label, helperText: helperText),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Campo requerido';
            }
            // El validador de correo institucional que ya tenías
            if (email && !value.endsWith('@est.unap.edu.pe')) {
              return 'Debe ser un correo institucional. (ej:prueba@est.unap.edu.pe)';
            }
            return null;
          },
        ),
      );
    }

    // --- Lógica para Campos de Contraseña (password = true) ---
    
    // Determina qué variable de estado y qué función de toggle usar
    bool isVisible;
    Function() toggleVisibility;
    
    if (controller == _passwordController) {
      isVisible = _isPasswordVisible;
      toggleVisibility = () {
        setState(() {
          _isPasswordVisible = !_isPasswordVisible;
        });
      };
    } else if (controller == _confirmPasswordController) {
      isVisible = _isConfirmPasswordVisible;
      toggleVisibility = () {
        setState(() {
          _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
        });
      };
    } else {
      // Esto no debería pasar, pero es un fallback seguro
      isVisible = false;
      toggleVisibility = () {};
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        // Oculta/muestra el texto basado en la variable de estado
        obscureText: !isVisible,
        keyboardType: TextInputType.text,
        decoration: _inputDecoration(label, helperText: helperText).copyWith(
          // Añade el IconButton al final (suffixIcon)
          suffixIcon: IconButton(
            icon: Icon(
              // Cambia el ícono entre ojo abierto/cerrado
              isVisible ? Icons.visibility : Icons.visibility_off,
              color: AppTheme.primaryColor,
            ),
            onPressed: toggleVisibility, // Llama a la función que cambia el estado
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Campo requerido';
          }
          return null;
        },
      ),
    );
  }

  InputDecoration _inputDecoration(String label, {String? helperText}) { 
    return InputDecoration(
      labelText: label,
      helperText: helperText,
      border: const OutlineInputBorder(),
      helperStyle: TextStyle(fontSize: 11)
    );
  }


}