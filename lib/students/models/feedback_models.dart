import 'package:cloud_firestore/cloud_firestore.dart';

class FeedbackModel {
  final String id;
  final int tiempoEspera;
  final String sugerencias;
  final DateTime fechaEnvio;
  final String usuarioId;

  // Nuevos campos para las escalas Likert (valores de 1 a 5)
  final String accesoInformacion;
  final String respetoParaderos;
  final String satisfaccionHorarios;

  FeedbackModel({
    required this.id,
    required this.tiempoEspera,
    required this.sugerencias,
    required this.fechaEnvio,
    required this.usuarioId,
    // Inicialización de nuevos campos
    required this.accesoInformacion,
    required this.respetoParaderos,
    required this.satisfaccionHorarios,
  });

  factory FeedbackModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return FeedbackModel(
      id: doc.id,
      tiempoEspera: data['tiempo_espera'] as int,
      sugerencias: data['sugerencias'] as String,
      fechaEnvio: (data['fecha_envio'] as Timestamp).toDate(),
      usuarioId: data['usuario_id'] as String,
      // Lectura de nuevos campos
      accesoInformacion: data['acceso_informacion'] as String,
      respetoParaderos: data['respeto_paraderos'] as String,
      satisfaccionHorarios: data['satisfaccion_horarios'] as String,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'tiempo_espera': tiempoEspera,
      'sugerencias': sugerencias,
      'fecha_envio': fechaEnvio, // Se recomienda usar FieldValue.serverTimestamp() en la app si es posible
      'usuario_id': usuarioId,
      // Guardado de nuevos campos
      'acceso_informacion': accesoInformacion,
      'respeto_paraderos': respetoParaderos,
      'satisfaccion_horarios': satisfaccionHorarios,
    };
  }
}