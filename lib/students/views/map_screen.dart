// lib/screens/map_screen.dart

import 'dart:math' as math;

import 'package:app_transportes_unap_estudiantes/students/models/route_models.dart';
import 'package:app_transportes_unap_estudiantes/students/viewmodels/map_view_model.dart';
import 'package:app_transportes_unap_estudiantes/students/views/on_boarding_screen.dart';
import 'package:app_transportes_unap_estudiantes/students/widgets/terms_and_conditions_gate.dart';
import 'package:app_transportes_unap_estudiantes/students/widgets/bus_info_modal.dart';
import 'package:app_transportes_unap_estudiantes/students/widgets/feedback_form_modal.dart';
import 'package:app_transportes_unap_estudiantes/students/widgets/legend_modal.dart';
import 'package:app_transportes_unap_estudiantes/students/widgets/route_selector_widget.dart';
import 'package:app_transportes_unap_estudiantes/students/widgets/stop_info_modal.dart';
import 'package:app_transportes_unap_estudiantes/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'package:app_transportes_unap_estudiantes/utils/decode_polyline.dart';
import 'package:provider/provider.dart';

class MapScreen extends StatelessWidget {
  final RouteModel? initialRoute;
  final ValueChanged<List<String>>? onSelectedRoutesChanged;

  const MapScreen({
    super.key,
    required this.initialRoute,
    this.onSelectedRoutesChanged,
  });

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<MapViewModel>();


    double _calculateRotation(LatLng start, LatLng end) {
      const distance = Distance();
      
      final bearing = distance.bearing(start, end);

      return (bearing - 360) * (math.pi / 180.0);
    }

    void _showFeedbackModal(BuildContext context) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
        ),
        builder: (BuildContext context) {
          return FeedbackFormModal(); 
        },
      );
    }
    void _showLegendModal(BuildContext context) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true, 
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
        ),
        builder: (BuildContext context) {
          return legend_modal(context, viewModel.selectedRoutes);
        },
      );
    }

    if (initialRoute != null && viewModel.selectedRoutes.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<MapViewModel>().setInitialShortcutRoute(initialRoute!);
      });
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (viewModel.needsGpsEnabled) {
        showDialog(
          context: context,
          barrierDismissible: false, 
          builder: (BuildContext dialogContext) {
            return AlertDialog(
              title: const Text('Servicio de Ubicación Desactivado'),
              content: const Text('Para continuar, por favor activa el servicio de ubicación (GPS) de tu dispositivo.'),
              actions: <Widget>[
                TextButton(
                  child: const Text('Cancelar'),
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                ),
                TextButton(
                  child: const Text('Ir a Ajustes'),
                  onPressed: () {
                    Geolocator.openLocationSettings();
                    Navigator.of(dialogContext).pop();
                  },
                ),
              ],
            );
          },
        );

        context.read<MapViewModel>().gpsPromptHandled();
      }
    });

    if (viewModel.allRoutes.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }


    final List<Marker> busMarkers = [];
    if (!viewModel.isShortcutMode && viewModel.selectedRoutes.isNotEmpty) {
      final selectedRouteIds = viewModel.selectedRoutes.map((r) => r.id).toSet();
      final busesOnSelectedRoutes = viewModel.activeBuses.entries
          .where((entry) {
            final String? rutaIdActual = entry.value['ruta_id_actual'] as String?;
            
            if (rutaIdActual == null || rutaIdActual.isEmpty) {
              return false; 
            }
            
            final parts = rutaIdActual.split('/');
            
            final String rutaId = parts.isNotEmpty ? parts.last : '';
            
            return selectedRouteIds.contains(rutaId);
          })
          .toList();

      for (final busEntry in busesOnSelectedRoutes) {
        final bus = busEntry.value;

        final String? rutaIdActual = bus['ruta_id_actual'] as String?;
        if (rutaIdActual == null || rutaIdActual.isEmpty) continue; // Salta si el dato falta
          
        final parts = rutaIdActual.split('/');
        final String rutaId = parts.isNotEmpty ? parts.last : '';
        if (rutaId.isEmpty) continue; // Salta si el ID final está vacío

        final rutaIndex = viewModel.selectedRoutes.indexWhere((r) => r.id == rutaId);
        if (rutaIndex == -1) continue;
        final ruta = viewModel.selectedRoutes[rutaIndex];

        final String colorString = ruta.color;
        final int hexColor = int.parse('0xFF${colorString.length > 1 ? colorString.substring(1) : '000000'}');

        final double? lat = bus['ultima_latitud'] as double?;
        final double? lon = bus['ultima_longitud'] as double?;

        if (lat == null || lon == null) continue; 

        final LatLng busPosition = LatLng(lat, lon);

        busMarkers.add(Marker(
              point: busPosition,
              width: 50, 
              height: 55, 
              child: GestureDetector(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) {
                      return BusInfoModal(
                        busData: bus,
                        route: ruta,
                      );
                    },
                  );
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Color(hexColor), 
                        shape: BoxShape.circle,
                     
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.directions_bus_filled_outlined,
                          color: Colors.black,
                          size: 25,
                        ),
                      ),
                    ),
                  
                  ],
                ),
              ),
            ));
      }
    }

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
           FlutterMap(
              mapController: viewModel.mapController,
              options: MapOptions(
                initialCenter: viewModel.fixedPosition,
                initialZoom: viewModel.currentMapZoom,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
                minZoom: 2.0,
                maxZoom: 18.0,
                onPositionChanged: (position, hasGesture) {
                    context.read<MapViewModel>().currentMapZoom = position.zoom!;
                    if (hasGesture && viewModel.isSelectorExpanded) {
                      viewModel.collapseSelector();
                    }
                },
                onTap: (tapPosition, latLng) {
                if (viewModel.isSelectorExpanded) {
                  viewModel.collapseSelector();
                }
              },
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.app_transportes_unap_estudiantes',
                ),
                Positioned(
                  bottom: 93.0,
                  right: 20.0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.7), // Fondo semitransparente
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: const Text(
                      '© OpenStreetMap contributors',
                      style: TextStyle(
                        fontSize: 8.0, 
                        color: Colors.black,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                PolylineLayer(
                  polylines: viewModel.selectedRoutes.map((ruta) {
                    final int hexColor = int.parse('0xFF${ruta.color.substring(1)}');
                    return Polyline(
                      points: decodePolyline(ruta.trazosRuta),
                      color: Color(hexColor),
                      strokeWidth: 4.0,
                      borderStrokeWidth: 2.0, 
                      borderColor: Colors.black,
                      pattern: StrokePattern.dashed(segments: [7, 7])
                    );
                  }).toList(),
                ),
                MarkerLayer(
                  markers: viewModel.selectedRoutes.expand<Marker>((ruta) {

                    final List<Marker> arrows = [];
                    final points = decodePolyline(ruta.trazosRuta);

                    final int interval = (points.length / 10).clamp(1, 20).toInt();

                    for (int i = 0; i < points.length - 1; i++) {

                      if (i % interval  == 0) {
                        final startPoint = points[i];
                        final endPoint = points[i + 1];

                        final rotation = _calculateRotation(startPoint, endPoint);

                        arrows.add(
                          Marker(
                            point: startPoint,
                            width: 20,
                            height: 20,
                            child: Transform.rotate(
                              angle: rotation,
                              child: Icon(
                                Icons.navigation, 
                                color: Colors.black,
                                size: 19,

                              ),
                            ),
                          ),
                        );
                      }
                    }
                    return arrows;
                  }).toList(),
                ),
              
                MarkerLayer(
                  markers: [
                  if (viewModel.currentUserLocation != null)
                    Marker(
                      point: viewModel.currentUserLocation!.toLatLng(),
                      width: 24,
                      height: 24,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.5),
                        ),
                      ),
                    ),
                    ...viewModel.allSelectedParaderos.map((paradero) {
                    final paraderoColor = viewModel.paraderoColors[paradero.id] ?? Colors.grey;
                    final visualData = viewModel.paraderoVisualData[paradero.id];
                    final int orden = visualData?['orden'] ?? 0; 
                    
                    const double markerSize = 25.0;
                    const double labelWidth = 3.0; 
                    return Marker(
                      point: LatLng(paradero.latitud, paradero.longitud),
                      width: markerSize ,
                      height: markerSize + labelWidth , 
                      child: GestureDetector(
                        onTap: () {
                          if (viewModel.isModalOpen) return;
      
                          viewModel.openModal();
      
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true, 
                            backgroundColor: Colors.transparent, 
                            builder: (context) => StopInfoModal(stop: paradero),
                          ).whenComplete(() {
                            viewModel.closeModal();
                          });
                        },
                        child: Container(
                          width: markerSize,
                          height: markerSize,
                          decoration: BoxDecoration(
                            color: paraderoColor, 
                            shape: BoxShape.rectangle, 
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(
                              color: Colors.white, 
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 3,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Column(
                              children: [   
                                const Icon(
                                  Icons.location_on,
                                  color: Colors.white, 
                                  size: 10,
                                ),

                                Text(
                                  '$orden',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 9,
                                  ),
                                ),

                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                  ],
                ),
                if (!viewModel.isShortcutMode) MarkerLayer(markers: busMarkers),
              ],
            ),
       
          if (!viewModel.isShortcutMode && !viewModel.isSelectingOnMap)              
            Positioned(
              top: 30,
              left: 15,
              right: 15,
              child: const RouteSelectorWidget(),
            ),
      
          if (viewModel.isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),


            if (!viewModel.isShortcutMode && !viewModel.isSelectingOnMap)
            
              Positioned(
                bottom: 100,
                right: 15,
                child: Column(
                  children: [
                    FloatingActionButton.small(
                      backgroundColor: Colors.white,
                      foregroundColor: AppTheme.primaryColor,
                      heroTag: 'myLocationBtn',
                      onPressed: () {
                        if (!context.mounted) return;
                        context.read<MapViewModel>().centerOnUserLocation(context);
                      },
                      child: const Icon(Icons.my_location),
                    ),
                    FloatingActionButton.small(
                      backgroundColor: Colors.white,
                      foregroundColor: AppTheme.primaryColor,
                      heroTag: 'zoomInBtn',
                      onPressed: () {
                        if (viewModel.isSelectorExpanded) {
                          viewModel.collapseSelector();
                        }
                         viewModel.mapController.move(
                          viewModel.mapController.camera.center,
                          viewModel.currentMapZoom + 1,
                        );
                        
                      },
                      child: const Icon(Icons.add),
                    ),
                    FloatingActionButton.small(
                      backgroundColor: Colors.white,
                      foregroundColor: AppTheme.primaryColor,
                      heroTag: 'zoomOutBtn',
                      onPressed: () {
                        if (viewModel.isSelectorExpanded) {
                          viewModel.collapseSelector();
                        }
                        viewModel.mapController.move(
                         viewModel.mapController.camera.center,
                          viewModel.currentMapZoom - 1,
                        );
                      },
                      child: const Icon(Icons.remove),
                    ),
                  ],
                ),
              ),
      
        
            if (!viewModel.isShortcutMode && !viewModel.isSelectingOnMap) 
              Positioned(
                bottom: 198,
                left: 15,
                child: FloatingActionButton.small(
                  heroTag: 'helpButtonOnMapScreen',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const OnboardingScreen(
                          isReviewMode: true, // ¡La clave está aquí!
                        ),
                      ),
                    );
                  },
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.primaryColor,
                  child: const Icon(Icons.help),
                ),
              ),
            if (!viewModel.isShortcutMode && !viewModel.isSelectingOnMap) 
              Positioned(
                bottom: 150,
                left: 15,
                child: FloatingActionButton.small(
                  heroTag: 'sugerenciasBtn',
                  onPressed: () => _showFeedbackModal(context),
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.primaryColor,
                  child: const Icon(Icons.message),
                ),
              ),
            if (!viewModel.isShortcutMode && !viewModel.isSelectingOnMap) 
              Positioned(
                bottom: 100,
                left: 15,
                child: FloatingActionButton.small(
                  heroTag: 'leyendaBtn',
                  onPressed: () => _showLegendModal(context),
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.primaryColor,
                  child: const Icon(Icons.menu_book_sharp),
      
                ),
              ),  
          const TermsAndConditionsGate(),

          ],
        )
      ),
    );
  }
}



