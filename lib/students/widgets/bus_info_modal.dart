// lib/widgets/bus_info_modal.dart

import 'package:app_transportes_unap_estudiantes/students/models/route_models.dart';
import 'package:flutter/material.dart';
import 'package:app_transportes_unap_estudiantes/utils/theme.dart' show AppTheme;
import 'package:geolocator/geolocator.dart'; 

class BusInfoModal extends StatelessWidget {
  final Map<dynamic, dynamic> busData;
  final RouteModel route;

  const BusInfoModal({
    super.key,
    required this.busData,
    required this.route,
  });

  // Función para acortar el nombre de la ruta
  String _shortenRouteName(String name) {
    final parts = name.split(' ');
    if (parts.length >= 3) {
      final origin = parts[0];
      final destination = parts.last;
      return '$origin → $destination';
    }
    return name;
  }

  // Función para formatear el timestamp
  String _formatTimestamp(int timestamp) {
    final dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  // Función para calcular la ETA (Estimated Time of Arrival)
  String _calculateEta(Map<dynamic, dynamic> data) {
    try {
      final Object? currentLat = data['ultima_latitud'];
      final Object? currentLon = data['ultima_longitud'];
      final Object? nextStopLat = data['proximo_paradero_latitud'];
      final Object? nextStopLon = data['proximo_paradero_longitud'];
      final Object? speedMps = data['velocidad_actual'];

      if (currentLat is num && currentLon is num && nextStopLat is num && nextStopLon is num && speedMps is num && speedMps > 0) {
        // Calcular distancia en metros
        final double distanceMeters = Geolocator.distanceBetween(
          currentLat.toDouble(),
          currentLon.toDouble(),
          nextStopLat.toDouble(),
          nextStopLon.toDouble(),
        );

        // Calcular tiempo en segundos (Tiempo = Distancia / Velocidad)
        final double timeSeconds = distanceMeters / speedMps.toDouble();
        
        // Convertir a minutos y redondear al número entero más cercano
        final int etaMinutes = (timeSeconds / 60).round();

        // Manejar valores negativos o cero
        if (etaMinutes <= 0) return 'Ahora';
        
        return '$etaMinutes min';
      }
    } catch (e) {
      print("Error calculando ETA: $e");
    }
    return 'N/A';
  }

  @override
  Widget build(BuildContext context) {
    final String estado = 'En Ruta';

    final int? timestamp = busData['ultima_fecha_ubicacion'] as int?;
    final String formattedTime = timestamp != null ? _formatTimestamp(timestamp) : 'N/A';

    final int? capacidad = busData['capacidad'] as int?;
    final String capacidadString = capacidad != null ? '$capacidad' : 'N/A';

    final String eta = _calculateEta(busData);
    
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Información del Bus",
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
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Card(
              elevation: 1,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Color(int.parse('0xFF${route.color.substring(1)}')),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.directions_bus, color: Colors.black, size: 28),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                route.nombre,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                              ),
                              Text(
                                'Ubicación actualizada: $formattedTime',
                                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                              ),
                              Text(
                                'Placa: ${busData['placa'] ?? 'N/A'}',
                                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$capacidadString', 
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                            Text(
                              'Capacidad',
                              style: TextStyle(
                                fontSize: 12, 
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Estado del bus:",
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green.shade200,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            estado,
                            style: TextStyle(fontSize: 12, color: Colors.green, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Próximo paradero:",
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        Text(
                          "${busData['proximo_paradero_nombre'] ?? 'N/A'}",
                          style: TextStyle(
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(child: _buildInfoCard('Próximo paradero en', eta)),
                const SizedBox(width: 8),
                Flexible(child: _buildInfoCard('Paraderos recorridos', '${busData['paraderos_recorridos'] ?? '0'} / ${busData['paraderos_totales'] ?? '0'}')), 
                const SizedBox(width: 8),
                Flexible(child: _buildInfoCard('Vueltas de ruta restantes', '${busData['vueltas'] ?? '0'} / ${busData['vueltas_totales'] ?? '0'}')),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, String value) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
        child: Column(
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}