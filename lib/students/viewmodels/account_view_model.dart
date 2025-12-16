// viewmodels/account_view_model.dart

import 'package:app_transportes_unap_estudiantes/auth/models/user_models.dart';
import 'package:app_transportes_unap_estudiantes/services/firestore_service.dart';
import 'package:app_transportes_unap_estudiantes/students/viewmodels/map_view_model.dart';
import 'package:provider/provider.dart'; // Si usas Provider
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UpdateResult {
  final bool success;
  final String? errorMessage;

  UpdateResult({required this.success, this.errorMessage});
}


class AccountViewModel extends ChangeNotifier {
  final FirestoreService _firestoreService;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  AccountViewModel({
    required FirestoreService firestoreService,
  })  : _firestoreService = firestoreService;

  UserModel? user;

  String? _carreraName;
  String? get carreraName => _carreraName;

  String? _estadoName;
  String? get estadoName => _estadoName;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  void init(String uid) {

    Future.microtask(() => _fetchAdditionalData());
  }

  Future<void> _fetchAdditionalData() async {
    if (user == null || user?.carreraRef == null || user?.estadoRef == null) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _firestoreService.getStringFromReference(user!.carreraRef!,fieldName: 'nombre_carrera',),

        _firestoreService.getStringFromReference(
          user!.estadoRef!,
          fieldName: 'nombre_estado',
        ),
      ]);

      _carreraName = results[0];
      _estadoName = results[1];

    } catch (e) {
      _errorMessage = "Error al cargar los datos de la cuenta.";
      print("Error en AccountViewModel._fetchAdditionalData: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void reset() {
    user = null;
    _carreraName = null;
    _estadoName = null;
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }


  Future<UpdateResult> updateUserProfile(Map<String, dynamic> dataToUpdate) async {
    if (user == null) {
      return UpdateResult(success: false, errorMessage: "No se puede actualizar el perfil si el usuario es nulo.");
    }

    try {
      final String? newEmail = dataToUpdate['correo'] as String?;
      
      if (newEmail != null && newEmail.trim() != user!.email) {
        print("El email ha cambiado. Llamando a la Cloud Function...");
        
        try {
          final callable = FirebaseFunctions.instance.httpsCallable('update_user_email');
          await callable.call({
            "uid": user!.uid,
            "newEmail": newEmail.trim(),
          });
          print("Email actualizado en Firebase Authentication con éxito.");

        } on FirebaseFunctionsException catch (e) {
          print("Error en Cloud Function al actualizar email: ${e.code} - ${e.message}");
          
          // Traducimos el código de error a un mensaje amigable.
          if (e.code == 'already-exists') {
            return UpdateResult(success: false, errorMessage: 'Ya existe una cuenta con este correo electrónico.');
          }
          // Para otros errores de la función, un mensaje más genérico.
          return UpdateResult(success: false, errorMessage: 'Error al actualizar el correo.');
        }
      }

      await _firestoreService.updateUser(user!.uid, dataToUpdate);
      return UpdateResult(success: true); // ¡Éxito!

    } catch (e) {
      print("Error al actualizar el perfil del usuario: $e");
      return UpdateResult(success: false, errorMessage: 'Ocurrió un error inesperado.');
    }
  }

Future<void> signOut(BuildContext context) async {
  try {
    final mapViewModel = Provider.of<MapViewModel>(context, listen: false);
    
    await mapViewModel.clearSessionData();

    await _auth.signOut();

  } catch (e) {
    print("Error al cerrar sesión o limpiar datos: $e");
  }
}
}