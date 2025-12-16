  
  import 'package:app_transportes_unap_estudiantes/students/models/route_models.dart';
import 'package:app_transportes_unap_estudiantes/utils/theme.dart';
import 'package:flutter/material.dart';

  
  Widget legend_modal(BuildContext context, List<RouteModel> _selectedRoutes) {
    return Padding(
        padding: EdgeInsets.only(
          bottom: 18,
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
                const Text(
                  "Leyenda",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
            

            Row(
              children: [
              Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                    border: Border.fromBorderSide(BorderSide(color: Colors.white, width: 2)),
                  ),
                ),                
                const SizedBox(width: 8),
                const Text("Mi ubicación", style: TextStyle(fontSize: 14)),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.green, 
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
                          size: 9,
                        ),
                        Text(
                          '1',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 7,
                          ),
                        ),

                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Text("Paradero Inicial", style: TextStyle(fontSize: 14)),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.red, 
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
                          size: 9,
                        ),
                        Text(
                          '1',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 7,
                          ),
                        ),

                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Text("Paradero Final", style: TextStyle(fontSize: 14)),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.blue, 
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
                          size: 9,
                        ),
                        Text(
                          '1',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 7,
                          ),
                        ),

                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Text("Paradero de múltiples rutas", style: TextStyle(fontSize: 14)),
              ],
            ),

          ],
        ),
      );
  }