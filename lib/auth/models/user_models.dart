// lib/auth/models/user_models.dart (Actualizado)

import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String nombres;
  final String apellidoPaterno;
  final String apellidoMaterno;
  final String? oficina;
  final bool notificacionPersonalizada;
  final bool mostrarFavoritosPrimero;
  final DocumentReference<Map<String, dynamic>>? rolRef;
  final DocumentReference<Map<String, dynamic>>? carreraRef;
  final DocumentReference<Map<String, dynamic>>? estadoRef; 
  final DateTime fechaCreacion;
  final bool termminosAcceptados;
  final String? fcmToken;
  final List<String>? rutasFavoritas; 


  UserModel({
    required this.uid,
    required this.email,
    required this.nombres,
    required this.apellidoPaterno,
    required this.apellidoMaterno,
    this.oficina,
    required this.notificacionPersonalizada,
    required this.mostrarFavoritosPrimero,
    required this.rolRef, // Ahora es una referencia
    required this.carreraRef, // Ahora es una referencia
    required this.fechaCreacion,
    required this.termminosAcceptados,
    required this.estadoRef,
    required this.fcmToken,
    this.rutasFavoritas,
  });

  factory UserModel.fromFirestore(Map<String, dynamic> data, String uid) {

    final List<dynamic>? favoritesFromFirestore = data['rutas_favoritas'] as List<dynamic>?;

    return UserModel(
      uid: uid,
      email: data['correo'] as String,
      nombres: data['nombres'] as String,
      apellidoPaterno: data['apellido_paterno'] as String,
      apellidoMaterno: data['apellido_materno'] as String,
      oficina: data['oficina'] as String?,
      notificacionPersonalizada: data['notificacion_personalizada'] as bool,
      mostrarFavoritosPrimero: data['mostrar_favoritos_primero'] as bool,
      // Castear a DocumentReference al leer
      rolRef: data['rol_ref'] as DocumentReference<Map<String, dynamic>>?,
      carreraRef: data['carrera_ref'] as DocumentReference<Map<String, dynamic>>?,
      fechaCreacion: (data['fecha_creacion'] as Timestamp).toDate(), // Usar Timestamp
      termminosAcceptados: data['terminos'] as bool? ?? false,
      estadoRef: data['estado_ref'] as DocumentReference<Map<String, dynamic>>?,
      fcmToken: data['fcm_token'] as String?,
      rutasFavoritas: favoritesFromFirestore?.map((item) => item.toString()).toList(),

    );
  }
  Map<String, dynamic> toFirestore() {
    return {
      'correo': email,
      'nombres': nombres,
      'apellido_paterno': apellidoPaterno,
      'apellido_materno': apellidoMaterno,
      'oficina': oficina,
      'notificacion_personalizada': notificacionPersonalizada,
      'mostrar_favoritos_primero': mostrarFavoritosPrimero,
      'rol_ref': rolRef,
      'carrera_ref': carreraRef, 
      'fecha_creacion': Timestamp.fromDate(fechaCreacion),
      'terminos': false,
      'estado_ref': estadoRef, 
      'fcm_token': fcmToken, 
      'rutas_favoritas': rutasFavoritas,

    };
  }
}