// lib/services/firestore_service.dart

import 'dart:math';

import 'package:app_transportes_unap_estudiantes/auth/models/user_models.dart';
import 'package:app_transportes_unap_estudiantes/students/models/route_models.dart';
import 'package:app_transportes_unap_estudiantes/students/models/stop_models.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance; // Instancia de FirebaseAuth

  Future<void> initializeDefaultData() async {
    // Rellenar roles
    final rolesCollection = _firestore.collection('roles');
    await rolesCollection.doc('estudiante').set({'nombre_rol': 'Estudiante'});
    await rolesCollection.doc('conductor').set({'nombre_rol': 'conductor'});
    await rolesCollection.doc('administrador').set({'nombre_rol': 'Administrador'});

    // Rellenar estados
    final estadosCollection = _firestore.collection('estados');
    await estadosCollection.doc('activo').set({'nombre_estado': 'Activo'});
    await estadosCollection.doc('inactivo').set({'nombre_estado': 'Inactivo'});

    // Rellenar carreras
    final carrerasCollection = _firestore.collection('carreras');
    await carrerasCollection.doc('ing_sistemas').set({'nombre_carrera': 'Ingeniería de Sistemas'});
    await carrerasCollection.doc('medicina').set({'nombre_carrera': 'Medicina'});
  }

  Future<List<Map<String, dynamic>>> getRoles() async {
    final snapshot = await _firestore.collection('roles').get();
    return snapshot.docs.map((doc) => {'id': doc.id, 'nombre': doc['nombre_rol']}).toList();
  }

  Future<List<Map<String, dynamic>>> getCarreras() async {
    final snapshot = await _firestore
        .collection('carreras')
        .orderBy('nombre_carrera')
        .get();

    return snapshot.docs.map((doc) => {
          'id': doc.id,
          'nombre': doc['nombre_carrera'],
        }).toList();
  }


  Future<List<Map<String, dynamic>>> getEstados() async {
    final snapshot = await _firestore.collection('estados').get();
    return snapshot.docs.map((doc) => {'id': doc.id, 'nombre': doc['nombre_estado']}).toList();
  }

  
  String get currentUserId {
    return _auth.currentUser?.uid ?? _generateAnonymousUserId();
  }

  String _generateAnonymousUserId() {
    // Genera un ID de usuario anónimo simple (para pruebas o usuarios no logueados)
    return 'anon_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(10000)}';
  }


  Future<UserModel?> getUserData(String userId) async {
    try {
      final docSnapshot = await _firestore.collection('usuarios').doc(userId).get();
      if (docSnapshot.exists) {
        return UserModel.fromFirestore(docSnapshot.data()!, docSnapshot.id);
      }
      return null;
    } catch (e) {
      print("Error al obtener datos del usuario: $e");
      return null;
    }
  }

  Stream<UserModel?> getUserStream(String userId) {
    return _firestore
        .collection('usuarios')
        .doc(userId)
        .snapshots()
        .map((docSnapshot) {
      if (docSnapshot.exists) {
        return UserModel.fromFirestore(docSnapshot.data()!, docSnapshot.id);
      }
      return null;
    });
  }

  Future<UserModel> getUser(String userId) async {
    final doc = await _firestore.collection('usuarios').doc(userId).get();
    if (!doc.exists) {
      throw Exception('Usuario no encontrado');
    }
    return UserModel.fromFirestore(doc.data()!, doc.id);
  }

  Future<void> updateUserTermsAccepted(String userId) async {
    try {

      final userRef = _firestore.collection('usuarios').doc(userId);
      await userRef.update({
        'terminos': true,
      });

    } catch (e) {
      print('Error al actualizar los términos del usuario: $e');
      rethrow; // Relanza la excepción para que pueda ser manejada en el UI si es necesario.
    }
  }

    Future<void> updateUserFavorites(String userId, List<String> favoriteRoutes) async {
    final userRef = _firestore.collection('usuarios').doc(userId);
    await userRef.update({
      'rutas_favoritas': favoriteRoutes,
    });
  }

  Future<List<StopModel>> getParaderosForRuta(String rutaId) async {
    final puntosRutaSnapshot = await _firestore
        .collection('rutas')
        .doc(rutaId)
        .collection('puntos_ruta')
        .orderBy('orden') 
        .get();

    // 2. Extraer las referencias a los paraderos
    final paraderoRefs = puntosRutaSnapshot.docs
        .map((doc) => (doc.data()['paradero_id'] as DocumentReference<Map<String, dynamic>>))
        .toList();

    final List<StopModel> paraderos = [];
    for (var ref in paraderoRefs) {
      final paraderoDoc = await ref.get();
      if (paraderoDoc.exists) {
        paraderos.add(StopModel.fromFirestore(paraderoDoc));
      }
    }
    return paraderos;
  }

  
  Future<List<RouteModel>> getRutas() async {
    final estadoActivoRef = _firestore.collection('estados').doc('activo');

    // Fetch all active routes
    final snapshot = await _firestore
        .collection('rutas')
        .where('estado_id', isEqualTo: estadoActivoRef)
        .get();

    final List<RouteModel> rutasCompletas = [];

    // Use Future.wait to perform all sub-queries in parallel for efficiency
    await Future.wait(snapshot.docs.map((doc) async {
      final data = doc.data();

      // Fetch route type and status details in parallel
      final tipoRutaRef = data['tipo_ruta_id'] as DocumentReference;
      final estadoRef = data['estado_id'] as DocumentReference;
      final [tipoRutaDoc, estadoDoc] = await Future.wait([tipoRutaRef.get(), estadoRef.get()]);
      final tipoRutaNombre = (tipoRutaDoc.data() as Map<String, dynamic>?)?['nombre_tipo'] ?? 'Desconocido';
      final estadoNombre = (estadoDoc.data() as Map<String, dynamic>?)?['nombre_estado'] ?? 'Desconocido';
      // Get the stops for the current route
      final paradasSnapshot = await doc.reference
          .collection('puntos_ruta')
          .orderBy('orden')
          .get();

      // Process the stops, fetching details for each one in parallel
      final List<Map<String, dynamic>> detailedStops = await Future.wait(
        paradasSnapshot.docs.map((puntoDoc) async {
          final puntoData = puntoDoc.data();
          final paraderoRef = puntoData['paradero_id'] as DocumentReference<Map<String, dynamic>>;
          final tipoParaderoRef = puntoData['tipo_paradero_id'] as DocumentReference<Map<String, dynamic>>;

          final [paraderoDoc, tipoParaderoDoc] = await Future.wait([paraderoRef.get(), tipoParaderoRef.get()]);

          StopModel? paradero;
          if (paraderoDoc.exists) {
            paradero = StopModel.fromFirestore(paraderoDoc);
          }

          String tipoParaderoNombre = tipoParaderoDoc.exists
              ? tipoParaderoDoc.data()!['nombre_tipo'] as String
              : 'Desconocido';

          return {
            'paradero': paradero,
            'orden': puntoData['orden'] as int,
            'tipo_paradero_nombre': tipoParaderoNombre,
          };
        }),
      );

      // Filter out any null stops
      final validStops = detailedStops.where((stop) => stop['paradero'] != null).toList();

      // Create the final RouteModel with all the data
      rutasCompletas.add(
        RouteModel(
          id: doc.id,
          nombre: data['nombre'] as String,
          color: data['color'] as String,
          trazosRuta: data['trazos_ruta'] as String,
          tipoRuta: tipoRutaNombre,
          estado: estadoNombre,
          duracionEstimadaMin: data['duracion_estimada_min'] as int? ?? 0,
          frecuenciaMin: data['frecuencia_min'] as int? ?? 0,
          horarios: (data['horarios'] as List<dynamic>?)?.map((h) => Map<String, dynamic>.from(h)).toList() ?? [],
          busesActivos: data['buses_activos'] as int? ?? 0,
          paradas: validStops,
        ),
      );
    }));

    return rutasCompletas;
  }

    Future<List<Map<String, dynamic>>> getRoutesInfoForStop(String stopId) async {
    final List<Map<String, dynamic>> routesInfo = [];

    final rutasSnapshot = await _firestore.collection('rutas').get();

    for (var rutaDoc in rutasSnapshot.docs) {
      final puntosRutaSnapshot = await _firestore
          .collection('rutas')
          .doc(rutaDoc.id)
          .collection('puntos_ruta')
          .where('paradero_id', isEqualTo: _firestore.collection('paraderos').doc(stopId))
          .get();

      if (puntosRutaSnapshot.docs.isNotEmpty) {
        final puntoRutaData = puntosRutaSnapshot.docs.first.data();
        final tipoParaderoRef = puntoRutaData['tipo_paradero_id'] as DocumentReference<Map<String, dynamic>>;
        final tipoParaderoDoc = await tipoParaderoRef.get();
        final tipoParaderoNombre = tipoParaderoDoc.exists ? tipoParaderoDoc.data()!['nombre_tipo'] : 'Desconocido';

        routesInfo.add({
          'route': RouteModel.fromFirestore(rutaDoc),
          'tipo_paradero': tipoParaderoNombre,
        });

      }

    }
    return routesInfo;
  }

  Future<bool> isNotifyingStop(String userId, String stopId) async {
    try {
      final docSnapshot = await _firestore
          .collection('notificar_paraderos')
          .doc('${userId}_$stopId') // Usa un ID combinado para el documento
          .get();
      return docSnapshot.exists;
    } catch (e) {
      print("Error al verificar notificación: $e");
      return false;
    }
  }

  Future<void> toggleStopNotification(String userId, String stopId, bool currentStatus) async {
    final docRef = _firestore.collection('notificar_paraderos').doc('${userId}_$stopId');
    final fcmToken = await FirebaseMessaging.instance.getToken();
    try {
      if (currentStatus) {
        await docRef.delete();
      } else {
        await docRef.set({
          'usuario_id': userId,
          'paradero_id': stopId,
          'fcm_token': fcmToken, 
        });
      }
    } catch (e) {
      print("Error al alternar notificación: $e");
    }
  }

    Stream<List<RouteModel>> getRutasYParadasStream() {
    final estadoActivoRef = _firestore.collection('estados').doc('activo');

    return _firestore
        .collection('rutas')
        .where('estado_id', isEqualTo: estadoActivoRef)
        .snapshots()
        .asyncMap((snapshot) async {
      final List<RouteModel> rutasCompletas = [];
      
      await Future.wait(snapshot.docs.map((doc) async {
        final data = doc.data();

        final tipoRutaRef = data['tipo_ruta_id'] as DocumentReference;
        final estadoRef = data['estado_id'] as DocumentReference;
        
        final [tipoRutaDoc, estadoDoc] = await Future.wait([tipoRutaRef.get(), estadoRef.get()]);

        final tipoRutaNombre = (tipoRutaDoc.data() as Map<String, dynamic>?)?['nombre_tipo'] ?? 'Desconocido';
        final estadoNombre = (estadoDoc.data() as Map<String, dynamic>?)?['nombre_estado'] ?? 'Desconocido';

        final paradasSnapshot = await doc.reference
            .collection('puntos_ruta')
            .orderBy('orden')
            .get();
        
        final List<Map<String, dynamic>> detailedStops = [];
        await Future.wait(paradasSnapshot.docs.map((puntoDoc) async {
          final puntoData = puntoDoc.data();
          final paraderoRef = puntoData['paradero_id'] as DocumentReference<Map<String, dynamic>>;
          final tipoParaderoRef = puntoData['tipo_paradero_id'] as DocumentReference<Map<String, dynamic>>;

          final [paraderoDoc, tipoParaderoDoc] = await Future.wait([paraderoRef.get(), tipoParaderoRef.get()]);

          StopModel? paradero;
          if (paraderoDoc.exists) {
            paradero = StopModel.fromFirestore(paraderoDoc);
          }

          String tipoParaderoNombre = tipoParaderoDoc.exists
              ? tipoParaderoDoc.data()!['nombre_tipo'] as String
              : 'Desconocido';

          detailedStops.add({
            'paradero': paradero,
            'orden': puntoData['orden'] as int,
            'tipo_paradero_nombre': tipoParaderoNombre,
          });
        }));

        rutasCompletas.add(
          RouteModel(
            id: doc.id,
            nombre: data['nombre'] as String,
            color: data['color'] as String,
            trazosRuta: data['trazos_ruta'] as String,
            tipoRuta: tipoRutaNombre as String,
            estado: estadoNombre as String,
            duracionEstimadaMin: data['duracion_estimada_min'] as int? ?? 0,
            frecuenciaMin: data['frecuencia_min'] as int? ?? 0,
            horarios: (data['horarios'] as List<dynamic>?)
                ?.map((h) => Map<String, dynamic>.from(h))
                .toList() ?? [],
            busesActivos: data['buses_activos'] as int? ?? 0,
            paradas: detailedStops.where((stop) => stop['paradero'] != null).toList(), // Filtrar paradas nulas
          ),
        );
      }));

      return rutasCompletas;
    });
  }

  Stream<bool> hasNotifyingStopsStream(String userId) {
    return _firestore
        .collection('notificar_paraderos')
        .where('usuario_id', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.isNotEmpty;
        });
  }

    Future<void> updateSystemAlertsPreference(bool value) async {
    
    final fcmToken = await FirebaseMessaging.instance.getToken();
    try {
      await _firestore
          .collection('usuarios')
          .doc(currentUserId)
          .update(
            {'notificacion_personalizada': value,
            'fcm_token': fcmToken
            }
          );

          
    } catch (e) {
      print("Error al actualizar la preferencia de alertas: $e");
    }
  }


  Future<void> updateShowFavoritesPreference(bool value) async {
    try {
      await _firestore
          .collection('usuarios')
          .doc(currentUserId)
          .update({'mostrar_favoritos_primero': value});
    } catch (e) {
      print("Error al actualizar la preferencia de favoritos: $e");
    }
  }

    Future<void> clearAllStopNotifications() async {
    try {
      final querySnapshot = await _firestore
          .collection('notificar_paraderos')
          .where('usuario_id', isEqualTo: currentUserId)
          .get();
      
      final batch = _firestore.batch();
      for (var doc in querySnapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      print("Error al limpiar notificaciones de paraderos: $e");
    }
  }

  //pantalla cuenta

  Future<String> getStringFromReference(
    DocumentReference ref, {
    String fieldName = 'nombre', // Parámetro opcional con valor por defecto
  }) async {
    try {
      final doc = await ref.get();
      if (doc.exists && doc.data() != null) {
        final data = doc.data() as Map<String, dynamic>;
        if (data.containsKey(fieldName)) {
          return data[fieldName] as String? ?? 'Valor nulo en el campo';
        }
        return 'Campo "$fieldName" no encontrado';
      }
      return 'Referencia no encontrada';
    } catch (e) {
      print("Error obteniendo el campo '$fieldName' desde ${ref.path}: $e");
      return 'Error de lectura';
    }
  }

   Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _firestore.collection('usuarios').doc(uid).update(data);
  }
  
}

