import 'package:app_transportes_unap_estudiantes/students/viewmodels/home_view_model.dart';
import 'package:app_transportes_unap_estudiantes/students/viewmodels/map_view_model.dart';
import 'package:app_transportes_unap_estudiantes/students/viewmodels/routes_view_model.dart';
import 'package:app_transportes_unap_estudiantes/students/views/routes_screen.dart';
import 'package:app_transportes_unap_estudiantes/students/widgets/map_selection_widget.dart';
import 'package:app_transportes_unap_estudiantes/students/widgets/route_planner_content.dart';
import 'package:app_transportes_unap_estudiantes/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:provider/provider.dart';
import 'map_screen.dart';
import 'settings_screen.dart';
import 'account_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin { 

  @override
  void initState() {
    super.initState(); 
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MapViewModel>().setVsync(this);
    });
    FlutterNativeSplash.remove();
  }
  
  final List<IconData> _icons = [
    Icons.map,
    Icons.route,
    Icons.settings,
    Icons.person,
  ];

  final List<String> _labels = [
    'Mapa',
    'Rutas',
    'Ajustes',
    'Mi perfil',
  ];

  final List<String> _titles = [
    '',
    'Rutas disponibles',
    'Ajustes',
    'Mi perfil',
  ];

  @override
  Widget build(BuildContext context) {
    final homeViewModel = context.watch<HomeViewModel>();
    final routeViewModel = context.watch<RoutesViewModel>();

    final mapViewModel = context.watch<MapViewModel>();


    final List<Widget> pages = [
      MapScreen(
        initialRoute: null,
        onSelectedRoutesChanged: (ids) {
        },
      ),
      RoutesScreen(
        onViewRoute: (route) {
          mapViewModel.setInitialShortcutRoute(route);
          homeViewModel.enterShortcutMode();
        },
      ),
      const SettingsScreen(),
      const AccountScreen(),
    ];


    return Scaffold(
      resizeToAvoidBottomInset: false,

      appBar: homeViewModel.isShortcutMode
          ? AppBar(
              title: const Text('Ruta Seleccionada'),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  final homeViewModel = context.read<HomeViewModel>();
                  final mapViewModel = context.read<MapViewModel>();
                  
                  homeViewModel.exitShortcutMode();
                  
                  mapViewModel.exitShortcutMode();                
                  },
              ),
            )
          : (homeViewModel.selectedIndex == 0
              ? null
              : AppBar(
                  title: Text(_titles[homeViewModel.selectedIndex]),
                )),
      body: Stack(
        children: [
          IndexedStack(
            index: homeViewModel.selectedIndex,
            children: pages,
          ),
          if (!homeViewModel.isShortcutMode && !mapViewModel.isSelectingOnMap)
         Positioned(
              bottom: 10,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(_icons.length, (index) {
                    final bool isSelected = homeViewModel.selectedIndex == index;
                    return GestureDetector(
                      onTap: () {
                        routeViewModel.searchFocusNode.unfocus();
                        mapViewModel.routeSelectorFocusNode.unfocus();
                        homeViewModel.setSelectedIndex(index);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF2A3F5F) : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _icons[index],
                              color: isSelected ? Colors.white : AppTheme.primaryColor,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _labels[index],
                              style: TextStyle(
                                color: isSelected ? Colors.white : AppTheme.primaryColor,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),

          
          if (mapViewModel.showRecommendedRoutes )
            AnimatedOpacity(
              opacity: mapViewModel.showRecommendedRoutes ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 300),
              child: DraggableScrollableSheet(
                initialChildSize: 0.30,
                minChildSize: 0.30,
                maxChildSize: 0.60, 

                builder: (BuildContext context, ScrollController scrollController) {
                  return Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 10.0,
                        ),
                      ],
                    ),
                    child: RoutePlannerContent(scrollController: scrollController),
                  );
                },
              ),
            ),

          if (mapViewModel.isSelectingOnMap)           
            MapSelectionWidget(mapController: mapViewModel.mapController)
        ],
      ),
    );
  }
}