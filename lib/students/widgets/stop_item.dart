import 'package:app_transportes_unap_estudiantes/students/models/stop_models.dart';
import 'package:flutter/material.dart';


  Color _getTipoParaderoColor(String tipo) {
    if ((tipo.toUpperCase()).contains('INICIAL')) return Colors.green.shade100;
    if ((tipo.toUpperCase()).contains('FINAL')) return Colors.red.shade100;
    return Colors.orange.shade100;
  }

  Color _getTipoParaderoTextColor(String tipo) {
    if ((tipo.toUpperCase()).contains('INICIAL')) return Colors.green.shade800;
    if ((tipo.toUpperCase()).contains('FINAL')) return Colors.red.shade800;
    return Colors.orange.shade800;
  }

  Widget buildStopItem({
    required StopModel stop,
    required int orden,
    required String tipoParaderoNombre,
    required Color routeColor,
  }) {
    Color tipoParaderoColor = _getTipoParaderoColor(tipoParaderoNombre);
    Color tipoParaderoTextColor = _getTipoParaderoTextColor(tipoParaderoNombre);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: routeColor,
            child: Text(
              orden.toString(),
              style: const TextStyle(color: Colors.white, fontSize: 10),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stop.nombre,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  stop.direccion,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: tipoParaderoColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              tipoParaderoNombre.toUpperCase(),
              style: TextStyle(
                fontSize: 10,
                color: tipoParaderoTextColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }