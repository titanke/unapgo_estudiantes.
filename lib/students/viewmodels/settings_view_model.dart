
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:app_transportes_unap_estudiantes/services/firestore_service.dart';
import 'package:app_transportes_unap_estudiantes/auth/models/user_models.dart';
// viewmodels/settings_view_model.dart

class SettingsViewModel extends ChangeNotifier {
  final FirestoreService _firestoreService;

  // Constructor para inyectar dependencias.
  SettingsViewModel({required FirestoreService firestoreService}) : _firestoreService = firestoreService;

  // -------------------------------------------------------------------
  // ANTES: Este ViewModel tenía su propia suscripción y gestionaba 'user'.
  // AHORA: 'user' es una propiedad pública que será actualizada desde 
  //        el ChangeNotifierProxyProvider2 en tu main.dart.
  // -------------------------------------------------------------------
  UserModel? user;

  // --- GETTERS PARA LA UI ---
  // Es una buena práctica usar getters para exponer datos a la UI.
  // Así, si la lógica cambia, solo la modificas aquí.

  /// Devuelve `true` si el usuario tiene paraderos con notificaciones activas.
  StreamSubscription? _notifyingStopsSubscription;
  bool _hasNotifyingStops = false; // Estado interno

  // El getter ahora lee nuestra variable de estado interna.
  bool get hasNotifyingStops => _hasNotifyingStops;
  /// Devuelve el estado de la preferencia de notificaciones del sistema.
  bool get systemAlertsEnabled => user?.notificacionPersonalizada ?? false;

  /// Devuelve el estado de la preferencia de mostrar favoritos primero.
  bool get showFavoritesFirst => user?.mostrarFavoritosPrimero ?? false;

 void init(String uid) {
    // 1. Cancelar cualquier suscripción anterior para evitar duplicados.
    _notifyingStopsSubscription?.cancel();

    // 2. Iniciar la nueva suscripción
    _notifyingStopsSubscription = _firestoreService.hasNotifyingStopsStream(uid).listen((hasStops) {
      // 3. Actualizar nuestro estado interno cuando el stream emita un nuevo valor.
      _hasNotifyingStops = hasStops;
      
      // 4. Notificar a la UI que un dato ha cambiado.
      notifyListeners();
    });
  }


  void reset() {
    user = null;
    _notifyingStopsSubscription?.cancel();
    _notifyingStopsSubscription = null;
    _hasNotifyingStops = false;
    notifyListeners();
  }

   void dispose() {
    _notifyingStopsSubscription?.cancel();
    super.dispose();
  }

}