// En un nuevo archivo map_selection_widget.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_transportes_unap_estudiantes/students/viewmodels/map_view_model.dart';
import 'package:flutter_map/flutter_map.dart'; // Asegúrate de importar tu librería de mapas

class MapSelectionWidget extends StatelessWidget {
  final MapController mapController;

  const MapSelectionWidget({super.key, required this.mapController});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<MapViewModel>();

    return Stack(
      children: [
        // La vista del mapa está debajo

        // Overlay con el marcador central
        Center(
          
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.location_pin,
                color: Colors.red,
                size: 50,
              ),

            ],
          ),
        ),

        // AppBar simulado con botones de acción

        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: AppBar(
            backgroundColor: Colors.white.withOpacity(0.8),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () {
                viewModel.toggleMapSelectionMode();
              },
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,               
              children: [
                  const Text(
                    'Seleccionar en el mapa',
                    style: TextStyle(color: Colors.black, fontSize: 18),
                  ),
                    const Text(
                      'Arrastre el mapa para mover el marcador',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.check, color: Colors.green),
                onPressed: () {
                  final centerPoint = mapController.camera.center;
                  viewModel.confirmSelectedPoint(centerPoint);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}