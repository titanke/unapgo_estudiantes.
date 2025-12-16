import 'package:app_transportes_unap_estudiantes/students/models/route_models.dart';
import 'package:app_transportes_unap_estudiantes/students/models/stop_models.dart';
import 'package:app_transportes_unap_estudiantes/students/viewmodels/routes_view_model.dart';
import 'package:app_transportes_unap_estudiantes/students/widgets/build_info_box.dart';
import 'package:app_transportes_unap_estudiantes/students/widgets/show_all_stops_modal.dart';
import 'package:app_transportes_unap_estudiantes/students/widgets/stop_item.dart';
import 'package:app_transportes_unap_estudiantes/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class RoutesScreen extends StatelessWidget {

  final ValueChanged<RouteModel> onViewRoute;
  const RoutesScreen({super.key, required this.onViewRoute});

  @override
  Widget build(BuildContext context) {
    final routesViewModel = context.watch<RoutesViewModel>();

    return PopScope(
      canPop: !routesViewModel.searchFocusNode.hasFocus,
      onPopInvoked: (bool didPop) {
        // Si `didPop` es true, significa que la pantalla se cerró (porque el buscador
        // no tenía el foco), así que no hacemos nada.
        if (didPop) return;


          FocusScope.of(context).unfocus();
      },
      child: GestureDetector(
        onTap: () {
          routesViewModel.searchFocusNode.unfocus();
        },
        child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18.0, 8, 18.0, 8.0),
                child: TextField(
                  focusNode: routesViewModel.searchFocusNode,
                  controller: routesViewModel.searchController,
                  onChanged: (value) => routesViewModel.setSearchQuery(value),
                  decoration: InputDecoration(
                    hintText: "Buscar rutas",
                    hintStyle: const TextStyle(
                      color: Color.fromARGB(255, 99, 97, 97) 
                    ),
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: routesViewModel.searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => routesViewModel.clearSearchQuery(),
                          )
                        : null,
                  ),
                ),
              ),
            ),
            
            // Route list
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final route = routesViewModel.sortedAndFilteredRoutes[index];
                  final isFavorite = routesViewModel.favoriteRoutes.contains(route.id);
                  final int routeHexColor = int.parse('0xFF${route.color.substring(1)}');
      
                  final detailedStops = route.paradas;
                  final int totalStops = detailedStops.length;
                  final bool showMoreButton = totalStops > 2;
      
                  detailedStops.sort((a, b) => a['orden'].compareTo(b['orden']));
      
                  final List<Map<String, dynamic>> displayedStops = [];
                  
                  if (totalStops > 0) {
                    displayedStops.add(detailedStops.first);
                  }
                  if (totalStops > 1) {
                    displayedStops.add(detailedStops.last);
                  }
      
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 35,
                                  height: 35,
                                  decoration: BoxDecoration(
                                    color: Color(routeHexColor),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Icon(
                                    Icons.roundabout_right_rounded, 
                                    size: 20, 
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        route.nombre,
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                                      ),
                                      Text(
                                        route.tipoRuta,
                                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade100,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    route.busesActivos != null ? 'Buses activos: ${route.busesActivos}' : 'Buses activos: N/A',
                                    style: TextStyle(fontSize: 12, color: Colors.green.shade800, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                buildInfoBox("Total de paraderos", Text("${detailedStops.length}"), Icons.location_on, Color(routeHexColor)),
                                buildInfoBox("Duración del trayecto aprox.", Text("${route.duracionEstimadaMin} min"), Icons.timer, Color(routeHexColor)),
                                buildInfoBox("Salidas programadas", Text("${route.frecuenciaMin}"), Icons.schedule, Color(routeHexColor)),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                const Icon(
                                  Icons.access_time, 
                                  color: AppTheme.primaryColor,
                                  size: 20,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  "Horarios:",
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ...route.horarios.map((horario) {
                              final String periodo = horario['periodo'] as String;
                              final inicio = horario['inicio'] as String;
                              final fin = horario['fin'] as String;
    
                              String formatTime(String? time) {
                                if (time == null || time.isEmpty) {
                                  return 'Hora no disponible';
                                }
    
                                try {
                                  final parts = time.split(':');
                                  if (parts.length != 2) {
                                    return 'Formato inválido'; 
                                  }
                                  
                                  final int hour = int.parse(parts[0]);
                                  final int minute = int.parse(parts[1]);
    
                                  final int displayHour = (hour % 12 == 0) ? 12 : hour % 12;
                                  final String ampm = hour >= 12 ? 'pm' : 'am';
    
                                  final String formattedHour = displayHour.toString().padLeft(2, '0');
                                  final String formattedMinute = minute.toString().padLeft(2, '0');
    
                                  return '$formattedHour:$formattedMinute $ampm';
                                } catch (e) {
                                  return 'Error al procesar la hora'; 
                                }
                              }
    
                              return Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        periodo,
                                        style: TextStyle(
                                          fontSize: 14, 
                                          color: Colors.black87,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      "${formatTime(inicio)} - ${formatTime(fin)}",
                                      style: const TextStyle(
                                        fontSize: 14, 
                                        color: Colors.black87,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on, 
                                  color: AppTheme.primaryColor,
                                  size: 20,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  "Paraderos:",
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Column(
                              children: [
                                ...displayedStops.map((stopInfo) {
                                  final stop = stopInfo['paradero'] as StopModel;
                                  final orden = stopInfo['orden'] as int;
                                  final tipoParaderoNombre = stopInfo['tipo_paradero_nombre'] as String;
                                  return buildStopItem(
                                    stop: stop,
                                    orden: orden,
                                    tipoParaderoNombre: tipoParaderoNombre,
                                    routeColor: Color(routeHexColor),
                                  );
                                }).toList(),
                                if (showMoreButton)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: TextButton.icon(
                                      onPressed: () {
                                        //_searchFocusNode.unfocus();
                                        showAllStopsModal(route.nombre, detailedStops, Color(routeHexColor), context);
                                      },
                                      icon: const Icon(Icons.keyboard_arrow_down),
                                      label: Text("Ver ${detailedStops.length - 2} paradas más..."),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                  onPressed: () {
                                    onViewRoute(route); 
                                  },
                                    icon: const Icon(Icons.map),
                                    label: const Text("Ver en mapa"),
                                    style: ElevatedButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                  ),
                                ),

                              ],
                            ),       
                        ],
                      ),
                      ),
      
                    ),
                  );
                },
                childCount: routesViewModel.sortedAndFilteredRoutes.length,
              ),
            ),
      
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18.0, 12, 18.0, 12),
                child: TextField(
      
                ),
              ),
            ),
      
          ],
        ),
        ),
      ),
    );
    
  }
}