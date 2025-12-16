import 'dart:ui';
import 'package:app_transportes_unap_estudiantes/students/models/stop_models.dart';
import 'package:app_transportes_unap_estudiantes/utils/theme.dart';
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


  void showAllStopsModal(String routeName, List<Map<String, dynamic>> stops, Color routeColor, BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
      return ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.5,
        ),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: 10.0,
            left: 16.0,
            right: 16.0,
            top: 12.0,
          ),      
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      "Paraderos de la ruta: $routeName",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            Expanded( 
                child: Scrollbar( 
                  child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: stops.length,
                  itemBuilder: (context, index) {
                    final stopInfo = stops[index];
                    final stop = stopInfo['paradero'] as StopModel;
                    final orden = stopInfo['orden'] as int;
                    final tipoParaderoNombre = stopInfo['tipo_paradero_nombre'] as String;

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Card(
                        elevation: 1,
                        margin: EdgeInsets.zero, 
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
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
                                color: _getTipoParaderoColor(tipoParaderoNombre),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                tipoParaderoNombre.toUpperCase(),
                                style: TextStyle(fontSize: 10, color: _getTipoParaderoTextColor(tipoParaderoNombre), fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            ],
          ),
        ),
        );       

      },
    );
  }
