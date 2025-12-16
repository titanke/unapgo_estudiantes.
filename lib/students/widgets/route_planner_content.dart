import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_transportes_unap_estudiantes/students/viewmodels/map_view_model.dart';
import 'package:app_transportes_unap_estudiantes/utils/theme.dart';

class RoutePlannerContent extends StatelessWidget {
 final ScrollController scrollController;

 const RoutePlannerContent({super.key, required this.scrollController});

 @override
 Widget build(BuildContext context) {
  final viewModel = context.watch<MapViewModel>();

  return Column(
   crossAxisAlignment: CrossAxisAlignment.start,
   children: [
    Align(
     alignment: Alignment.center,
     child: Container(
      width: 40,
      height: 5,
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
       color: Colors.grey[300],
       borderRadius: BorderRadius.circular(5),
      ),
     ),
    ),

    Padding(
     padding: const EdgeInsets.symmetric(horizontal: 16.0),
     child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
       const Text(
        'Rutas Recomendadas',
        style: TextStyle(
         fontSize: 20,
         fontWeight: FontWeight.bold,
         color: AppTheme.primaryColor,
        ),
       ),
       IconButton(
        icon: const Icon(Icons.close, color: AppTheme.primaryColor),
        onPressed: () {
         viewModel.collapseSelector();
        },
       ),
      ],
     ),
    ),

    Expanded(
     child: Scrollbar(
      controller: scrollController,
      thumbVisibility: true,
      child: ListView.builder(
       padding: EdgeInsets.zero,
       controller: scrollController,
       itemCount: viewModel.recommendedRoutes.length,
        itemBuilder: (context, index) {
          final route = viewModel.recommendedRoutes[index];
          final bool isSelected = viewModel.selectedRoutes.contains(route);
          final int hexColor = int.parse('0xFF${route.color.substring(1)}');
          
          final status = viewModel.getRouteStatus(route.horarios);
          final String statusText = status['text'];
          final Color statusColor = status['color'];

          String title = route.nombre;
          if (index == 0) {
            title += ' (Más Cercana)';
          }
          
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
            leading: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: Color(hexColor),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            title: Text(title),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Paradero más cercano: ${viewModel.findClosestStop(route.paradas, viewModel.originPoint!).stopName}"
                ),
                const SizedBox(height: 2),
                Text(
                  statusText, 
                  style: TextStyle(
                    color: statusColor, 
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            trailing: Switch(
              value: isSelected,
              onChanged: (_) => viewModel.toggleRouteSelection(route),
              activeColor: Color(hexColor),
            ),
          );
        },
      ),
     ),
    ),
   ],
  );
 }
}