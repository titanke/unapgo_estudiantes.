import 'package:cloud_firestore/cloud_firestore.dart';

class RouteModel {
  final String id;
  final String nombre;
  final String color;
  final String trazosRuta;
  final String tipoRuta;
  final String estado;
  final int duracionEstimadaMin; 
  final int frecuenciaMin;    
  final List<Map<String, dynamic>> horarios; 
  final int? busesActivos;      
  final List<Map<String, dynamic>> paradas;


  RouteModel({
    required this.id,
    required this.nombre,
    required this.color,
    required this.trazosRuta,
    required this.tipoRuta,
    required this.estado,
    required this.duracionEstimadaMin,
    required this.frecuenciaMin,    
    required this.horarios,
    required this.busesActivos,
    this.paradas = const [],

  });

  factory RouteModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final tipoRutaRef = data['tipo_ruta_id'] as DocumentReference<Map<String, dynamic>>;
    final estadoRef = data['estado_id'] as DocumentReference<Map<String, dynamic>>;
    return RouteModel(
      id: doc.id,
      nombre: data['nombre'] as String,
      color: data['color'] as String,
      trazosRuta: data['trazos_ruta'] as String,
      tipoRuta: tipoRutaRef.id,
      estado: estadoRef.id,
      duracionEstimadaMin: data['duracion_estimada_min'] as int? ?? 0, // Asegúrate de que exista en Firestore
      frecuenciaMin: data['frecuencia_min'] as int? ?? 0,             // Asegúrate de que exista en Firestore
      // Parsear la lista de mapas para horarios
      horarios: (data['horarios'] as List<dynamic>?)
              ?.map((h) => Map<String, dynamic>.from(h))
              .toList() ??
          [],
      busesActivos: data['buses_activos'] as int? ?? 0, 
    );
  }
}