// lib/students/viewmodels/map_view_model.dart
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:app_transportes_unap_estudiantes/students/models/route_models.dart';
import 'package:app_transportes_unap_estudiantes/students/models/stop_models.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geocoding/geocoding.dart' as geo;
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:latlong2/latlong.dart' as latlong;
import 'package:shared_preferences/shared_preferences.dart';

extension PositionConverter on Position {
  latlong.LatLng toLatLng() {
    return latlong.LatLng(latitude, longitude);
  }
}

class StopDistanceResult {
  final double distanceInMeters;
  final String stopName;

  StopDistanceResult({
    required this.distanceInMeters,
    required this.stopName,
  });
}

class AddressSuggestion {
  final Placemark placemark;
  final Location location;

  AddressSuggestion({required this.placemark, required this.location});

  String get displayName {
    final String street = placemark.street ?? placemark.name ?? '';
    final String locality = placemark.locality ?? placemark.subLocality ?? '';
    
    if (street.isNotEmpty && locality.isNotEmpty) {
      return "$street, $locality";
    } else if (street.isNotEmpty) {
      return street;
    } else if (locality.isNotEmpty) {
      return locality;
    }
    
    return 'Ubicación seleccionada en el mapa';
  }
}

class MapViewModel extends ChangeNotifier {

  List<RouteModel> _allRoutes = [];
  Set<String> _favoriteRoutes = {};
  final FocusNode routeSelectorFocusNode = FocusNode();

  final DatabaseReference _busActivoRef =
      FirebaseDatabase.instance.ref('bus_activo');
  Map<String, dynamic> _activeBuses = {};
  bool _isLoading = true;

  List<String> _selectedRouteIds = [];
  Set<String> _temporaryNonFavoriteSelection = {};
  bool _isShortcutMode = false;

  bool _isLocatingUser = false;
  bool get isLocatingUser => _isLocatingUser;

  latlong.LatLng _fixedPosition =
      const latlong.LatLng(-15.851952080580206, -70.01052371847132);

  double _currentMapZoom = 15.5;

  LatLng get fixedPosition => _fixedPosition;
  double get currentMapZoom => _currentMapZoom;

  StreamSubscription<Position>? _locationSubscription;
  StreamSubscription<ServiceStatus>? _serviceStatusSubscription;

  Position? _currentUserLocation; 
  Position? get currentUserLocation => _currentUserLocation;

  bool _needsGpsEnabled = false;
  bool get needsGpsEnabled => _needsGpsEnabled;

  

//journey
  final FocusNode originFocusNode = FocusNode();

  final TextEditingController originController = TextEditingController();

  LatLng? _originPoint;

  AddressSuggestion? _origin;
  bool _showRecommendedRoutes = false;
  List<RouteModel> _recommendedRoutes = [];
  String _searchOriginText = '';

  LatLng? get originPoint => _originPoint;
  bool get showRecommendedRoutes => _showRecommendedRoutes;
  List<RouteModel> get recommendedRoutes => _recommendedRoutes;
  String get searchOriginText => _searchOriginText;

  List<AddressSuggestion> _addressSuggestions = [];
  List<AddressSuggestion> get addressSuggestions => _addressSuggestions;

  List<Placemark> _addressPlacemarkSuggestions = [];
  List<Placemark> get addressPlacemarkSuggestions => _addressPlacemarkSuggestions;

  double get minSheetSize {
    return _originPoint == null ? 0.0 : 0.30; 
  }

  void clearAndUnfocus() {
    originController.clear();
    originFocusNode.unfocus();
    notifyListeners();
  }

bool _isSearching = false;
bool get isSearching => _isSearching;

String? _lastSearchedOrigin; 
String? get lastSearchedOrigin => _lastSearchedOrigin;

static const String _keyLastOriginName = 'last_origin_name';
static const String _keyLastOriginLat = 'last_origin_lat';
static const String _keyLastOriginLon = 'last_origin_lon';

Timer? _debounceTimer;

final String locationIQApiKey = 'pk.6e64b4047edde1b2fa5d5028c923aaf0';
final Map<String, List<AddressSuggestion>> _addressCache = {};

int _timeToMinutes(String time) {
  try {
    final parts = time.split(':');
    final hours = int.parse(parts[0]);
    final minutes = int.parse(parts[1]);
    return hours * 60 + minutes;
  } catch (e) {
    print("Error al parsear el tiempo: $time");
    return 0;
  }

}

Map<String, dynamic> getRouteStatus(List<Map<String, dynamic>> horarios) {
  final now = DateTime.now();
  final currentMinutes = now.hour * 60 + now.minute;

  for (var horario in horarios) {
    final startMinutes = _timeToMinutes(horario['inicio'] as String);
    final endMinutes = _timeToMinutes(horario['fin'] as String);

    if (currentMinutes >= startMinutes && currentMinutes <= endMinutes) {
      return {
        'text': 'En servicio',
        'color': Colors.green[700],
      };
    }
  }

  return {
    'text': 'Fuera de servicio',
    'color': Colors.red[700], 
  };
}

Future<void> searchAddresses(String query) async {
    if (query.isEmpty) {
      _addressSuggestions = [];
      _isSearching = false;
      _debounceTimer?.cancel();
      notifyListeners();
      return;
    }

    if (query.length < 3) {
      _debounceTimer?.cancel();
      return;
    }
    
    if (_addressCache.containsKey(query)) {
        _debounceTimer?.cancel();
        _addressSuggestions = _addressCache[query]!;
        _isSearching = false;
        notifyListeners();
        return;
    }

    _debounceTimer?.cancel();

    _debounceTimer = Timer(const Duration(milliseconds: 500), () async {
    _isSearching = true;
    notifyListeners();
    
      try {
        final String fullQuery = '$query, Puno';
        final String encodedQuery = Uri.encodeComponent(fullQuery);

        final String url = 'https://us1.locationiq.com/v1/search?key=$locationIQApiKey&q=$encodedQuery&format=json&countrycodes=pe&limit=5&viewbox=-70.05271476702798,-15.806746974291649,-69.96416156443486,-15.877928919688&accept-language=es';

        final response = await http.get(Uri.parse(url));

        if (response.statusCode == 200) {
          final List data = json.decode(response.body);

          List<AddressSuggestion> tempSuggestions = [];
          for (final item in data) {
            final double lat = double.parse(item['lat']);
            final double lng = double.parse(item['lon']);
            final String displayName = item['display_name'] ?? '';

            if (displayName.toLowerCase().contains('puno')) {
               final Placemark placemark = Placemark(
                  name: displayName.split(',').first,
                  street: displayName.split(',').length > 1 ? displayName.split(',')[1].trim() : '',
                  locality: displayName.split(',').length > 2 ? displayName.split(',')[2].trim() : '',
              );

              final Location location = Location(
                latitude: lat,
                longitude: lng,
                timestamp: DateTime.now(),
              );

              tempSuggestions.add(
                AddressSuggestion(
                  placemark: placemark,
                  location: location,
                ),
              );
            }
          }

          _addressSuggestions = tempSuggestions;
          
          _addressCache[query] = tempSuggestions; 

        } else {
          print("Error en la búsqueda con LocationIQ: ${response.statusCode}");
          _addressSuggestions = []; 
        }

      } catch (e) {
        print("Error en la búsqueda de dirección con LocationIQ: $e");
        _addressSuggestions = [];
     } finally {
        _isSearching = false;
        notifyListeners();
    }
    });
}

AddressSuggestion? _lastSearchedAddress;
AddressSuggestion? get lastSearchedAddress => _lastSearchedAddress;

Future<void> _saveLastOrigin(String name, double lat, double lon) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLastOriginName, name);
    await prefs.setDouble(_keyLastOriginLat, lat);
    await prefs.setDouble(_keyLastOriginLon, lon);
  } catch (e) {
    debugPrint("Error al guardar en SharedPreferences: $e");
  }
}
Future<void> _loadLastOrigin() async {
  final prefs = await SharedPreferences.getInstance();
  final name = prefs.getString(_keyLastOriginName);
  final lat = prefs.getDouble(_keyLastOriginLat);
  final lon = prefs.getDouble(_keyLastOriginLon);

  if (name != null && lat != null && lon != null) {
    _lastSearchedOrigin = name;
    
    _lastSearchedAddress = AddressSuggestion(
      location: Location(latitude: lat, longitude: lon, timestamp: DateTime.now()), 
      placemark: Placemark(name: name) 
    );
    
    notifyListeners(); 
  } else {
    _lastSearchedAddress = null; 
    _lastSearchedOrigin = null;
    notifyListeners(); 
  }
}

Future<void> clearSessionData() async {
  final prefs = await SharedPreferences.getInstance();
  
  await prefs.remove(_keyLastOriginName);
  await prefs.remove(_keyLastOriginLat);
  await prefs.remove(_keyLastOriginLon);
  
  _lastSearchedAddress = null;
  _lastSearchedOrigin = null; 
  
  notifyListeners();
}

Future<void> setOriginFromAddress(AddressSuggestion suggestion) async {
  final displayName = suggestion.placemark.name; 
  originController.text = displayName!;
  _lastSearchedOrigin = displayName;
  _lastSearchedAddress = suggestion;
  
  _originPoint = latlong.LatLng(suggestion.location.latitude, suggestion.location.longitude);
  findRecommendedRoutes();
  await _saveLastOrigin(displayName, suggestion.location.latitude, suggestion.location.longitude);
  addressSuggestions.clear();
  collapseSelector();
}

set searchOriginText(String value) {
  _searchOriginText = value;
  notifyListeners();
}

List<StopModel> _convertParadas(List<Map<String, dynamic>> paradasData) {
  return paradasData.map((data) {
    return data['paradero'] as StopModel;
  }).toList();
}

Future<void> reverseGeocode(double latitude, double longitude) async {
  setIsLoading(true);
  
  String? addressResult;


  try {
    final String url = 'https://us1.locationiq.com/v1/reverse.php?key=$locationIQApiKey&lat=$latitude&lon=$longitude&format=json&accept-language=es';
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final String displayName = data['display_name'] ?? '';

      final Placemark placemark = Placemark(
        name: displayName.split(',').first.trim(),
        street: displayName.split(',').length > 1 ? displayName.split(',')[1].trim() : '',
        locality: displayName.split(',').length > 2 ? displayName.split(',')[2].trim() : '',
      );
      
      addressResult = displayName;
      
      final AddressSuggestion selectedAddress = AddressSuggestion(
        placemark: placemark,
        location: Location(latitude: latitude, longitude: longitude, timestamp: DateTime.now()),
      );
      await setOriginPoint(selectedAddress);
      setIsLoading(false);
      return; 

    } else {
      print("LocationIQ API error: Status ${response.statusCode}");
    }
  } catch (e) {
    print("Error de conexión a LocationIQ. Intentando Plan B (Geocoding Nativo): $e");
  }


  if (addressResult == null) {
    try {
      final List<geo.Placemark> placemarks = await geo.placemarkFromCoordinates(latitude, longitude);
      
      if (placemarks.isNotEmpty) {
        final geo.Placemark firstPlacemark = placemarks.first;
        
        final Placemark customPlacemark = Placemark(
          name: '${firstPlacemark.thoroughfare ?? ''} ${firstPlacemark.subThoroughfare ?? ''}'.trim(),
          street: '${firstPlacemark.thoroughfare ?? ''} ${firstPlacemark.subThoroughfare ?? ''}'.trim(),
          locality: firstPlacemark.locality ?? firstPlacemark.subLocality ?? '',
        );
        
        final AddressSuggestion selectedAddress = AddressSuggestion(
          placemark: customPlacemark,
          location: Location(latitude: latitude, longitude: longitude, timestamp: DateTime.now()),
        );
        
        await setOriginPoint(selectedAddress);
        
        originController.text = (customPlacemark.street!.isNotEmpty 
            ? '${customPlacemark.street}, ${customPlacemark.locality}'
            : customPlacemark.locality)!;

      } else {
        await setOriginPoint(null);
        originController.text = 'Ubicación encontrada, dirección desconocida.';
      }
    } catch (e) {
      await setOriginPoint(null);
      originController.text = 'Error de geocodificación (API y nativo fallaron).';
      print("Error en Geocoding Nativo: $e");
    }
  }

  setIsLoading(false);
}

Future<void> setOriginPoint(AddressSuggestion? suggestion) async {
  _origin = suggestion;
  
  if (suggestion == null) {
    _originPoint = null; 
    _lastSearchedAddress = null;
    _lastSearchedOrigin = null;
    originController.clear();
  } else {
    _originPoint = latlong.LatLng(suggestion.location.latitude, suggestion.location.longitude);
    _lastSearchedAddress = suggestion;
    _lastSearchedOrigin = suggestion.placemark.name; 
    originController.text = suggestion.placemark.name ?? '';

    await _saveLastOrigin(
      suggestion.placemark.name ?? '',
      suggestion.location.latitude,
      suggestion.location.longitude
    );
  }

  collapseSelector();

  if (_originPoint != null) {
    findRecommendedRoutes();
  }

  notifyListeners();
}

Future<bool> _handleLocationPermissions(BuildContext context) async {
  bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    await Geolocator.openLocationSettings();
    return false;
  }

  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      return false;
    }
  }

  if (permission == LocationPermission.deniedForever) {
    if (context.mounted) {
      showDialog(
        context: context,
        builder: (BuildContext dialogContext) => AlertDialog(
          title: const Text('Permiso de ubicación denegado'),
          content: const Text(
            'Para usar esta función, debes habilitar el permiso en la configuración de la aplicación.',
          ),
          actions: [
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            TextButton(
              child: const Text('Ir a Configuración'),
              onPressed: () {
                Geolocator.openAppSettings();
                Navigator.of(dialogContext).pop();
              },
            ),
          ],
        ),
      );
    }
    return false;
  }
  return true;
}

Future<void> setOriginFromLocation(BuildContext context) async {
  setIsLoading(true);
  
  try {
    if (_currentUserLocation == null) {

      await centerOnUserLocation(context);
    }

    if (_currentUserLocation == null) {
      print("No se pudo establecer el origen porque la ubicación es nula.");
      return;
    }
    
    await reverseGeocode(_currentUserLocation!.latitude, _currentUserLocation!.longitude);

  } catch (e) {
    print("Error en setOriginFromLocation: $e");
    await setOriginPoint(null);
  } finally {
    setIsLoading(false);
  }
}

void setOriginFromMap(LatLng point) {
  _originPoint = point;
  _searchOriginText = 'Ubicación en el Mapa';
  findRecommendedRoutes(); 
  _isSelectorExpanded = true;
  notifyListeners();
}

  void resetOriginSelection() {
    _originPoint = null;
    _showRecommendedRoutes = false;
    _recommendedRoutes = [];
    _selectedRouteIds.clear();
    _temporaryNonFavoriteSelection.clear();
    
    _allSelectedParaderos.clear(); 
    _paraderoColors.clear(); 

    originController.clear();
    originFocusNode.unfocus();
    _isSelectorExpanded = false;
    _isSearching = false;
    _addressSuggestions = [];

    notifyListeners();
  }


void findRecommendedRoutes() {
  if (_originPoint == null) {
    _recommendedRoutes = [];
    return;
  }

  final routeDistances = allRoutes.map((route) {
    final closestStop = findClosestStop(route.paradas, _originPoint!);
    return {
      'route': route,
      'distance': closestStop.distanceInMeters,
      'stopName': closestStop.stopName,
    };
  }).toList();
  routeDistances.sort((a, b) => (a['distance'] as double).compareTo(b['distance'] as double));
  _recommendedRoutes = routeDistances.map((e) => e['route'] as RouteModel).toList();

  _selectedRouteIds.clear(); 
  _temporaryNonFavoriteSelection.clear(); 

  if (_recommendedRoutes.isNotEmpty) {
    final firstRoute = _recommendedRoutes.first;
    toggleRouteSelection(firstRoute); 
  }
  
  _showRecommendedRoutes = true;
  notifyListeners();
}

StopDistanceResult findClosestStop(List<Map<String, dynamic>> stopsData, LatLng origin) {
  final stops = _convertParadas(stopsData);
  
  double minDistance = double.infinity;
  StopModel? closestStop;

  for (final stop in stops) {
    final distance = const Distance().as(
      LengthUnit.Meter,
      LatLng(origin.latitude, origin.longitude),
      LatLng(stop.latitud, stop.longitud),
    );
    if (distance < minDistance) {
      minDistance = distance;
      closestStop = stop;
    }
  }

  return StopDistanceResult(
    distanceInMeters: minDistance,
    stopName: closestStop?.nombre ?? 'Sin nombre',
  );
}

bool _isSelectingOnMap = false;
bool get isSelectingOnMap => _isSelectingOnMap;

void toggleMapSelectionMode() {
  _isSelectingOnMap = !_isSelectingOnMap;
  notifyListeners();
}

Future<void> confirmSelectedPoint(LatLng selectedPoint) async {
  _isSelectingOnMap = false;
  notifyListeners();
  await reverseGeocode(selectedPoint.latitude, selectedPoint.longitude);
}


void setIsLoading(bool value) {
  _isLoading = value;
  notifyListeners();
}

//journey

  void gpsPromptHandled() {
    _needsGpsEnabled = false;
  }

  void clearRouteSelectorSearch() {
    searchController.clear(); 
    routeSelectorFocusNode.unfocus();
  }

  set currentMapZoom(double value) {
    if (_currentMapZoom != value) {
    _currentMapZoom = value;
    notifyListeners();
    }
  }

  Future<void> centerOnUserLocation(BuildContext context) async {
    if (_currentUserLocation != null) {
      _animatedMove(_currentUserLocation!.toLatLng(), 16);
      return;
    }

    _isLocatingUser = true;
    notifyListeners();

    try {
      final bool permissionsGranted = await _handleLocationPermissions(context);
      if (!permissionsGranted) return;

      setIsLoading(true);
      
      const locationSettings = LocationSettings(accuracy: LocationAccuracy.bestForNavigation);
      final Position position = await Geolocator.getPositionStream(
        locationSettings: locationSettings,
      ).first.timeout(const Duration(seconds: 8));
      
      _currentUserLocation = position;
      _animatedMove(position.toLatLng(), 16);
      
      _startPositionListener();

    } on TimeoutException {
      print("Timeout excedido. No se pudo obtener la ubicación a tiempo.");
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo obtener la ubicación a tiempo.')),
        );
      }
    } catch (e) {
      print("Error obteniendo la ubicación: $e");
    } finally {
      setIsLoading(false);
      _isLocatingUser = false;
      notifyListeners();
    }
  }

  bool _isModalOpen = false;
  bool get isModalOpen => _isModalOpen;

  void openModal() {
    _isModalOpen = true;
    notifyListeners();
  }

  void closeModal() {
    _isModalOpen = false;
    notifyListeners();
  }


  final MapController _mapController = MapController();
  MapController get mapController => _mapController;

  TickerProvider? _vsync; 

  void setVsync(TickerProvider vsync) {
    _vsync = vsync;
  }

  void _animatedMove(latlong.LatLng destCenter, double destZoom) {
    
    if (_vsync == null) {
      // Fallback si no hay vsync
      _mapController.move(destCenter, destZoom);
      return;
    }

    final latTween = Tween<double>(begin: _mapController.camera.center.latitude, end: destCenter.latitude);
    final lonTween = Tween<double>(begin: _mapController.camera.center.longitude, end: destCenter.longitude);
    final zoomTween = Tween<double>(begin: _mapController.camera.zoom, end: destZoom);

    AnimationController controller = AnimationController(
      duration: const Duration(milliseconds: 700),
      vsync: _vsync!,
    );

    Animation<double> animation = CurvedAnimation(
      parent: controller,
      curve: Curves.easeInOut,
    );

    controller.addListener(() {
      _mapController.move(
        latlong.LatLng(latTween.evaluate(animation), lonTween.evaluate(animation)),
        zoomTween.evaluate(animation),
      );
    });

    animation.addStatusListener((status) {
      if (status == AnimationStatus.completed || status == AnimationStatus.dismissed) {
        controller.dispose();
      }
    });

    controller.forward();
  }

  void _resetMapToDefaultPosition() {
    const defaultCenter = latlong.LatLng(-15.84338416605632, -70.01596495716062);
    const defaultZoom = 14.2;

    _animatedMove(defaultCenter, defaultZoom); 
  }

  final TextEditingController searchController = TextEditingController();
  List<RouteModel> _filteredRoutes = [];

  List<StopModel> _allSelectedParaderos = [];
  Map<String, Color> _paraderoColors = {};


  List<StopModel> get allSelectedParaderos => _allSelectedParaderos;
  Map<String, Color> get paraderoColors => _paraderoColors;
  List<RouteModel> get filteredRoutes => _filteredRoutes;

  Map<String, Map<String, dynamic>> _paraderoVisualData = {};
  Map<String, Map<String, dynamic>> get paraderoVisualData => _paraderoVisualData;

  Map<String, dynamic> get activeBuses => _activeBuses;
  bool get isLoading => _isLoading;
  bool get hasSelectedRoutes => _selectedRouteIds.isNotEmpty;
  Set<String> get selectedRouteIds => _selectedRouteIds.toSet();
  List<RouteModel> get selectedRoutes =>
      _allRoutes.where((route) => _selectedRouteIds.contains(route.id)).toList();

 List<RouteModel> get allRoutes => _allRoutes;

  StreamSubscription? _busSubscription;

  MapViewModel() {
    _loadLastOrigin();
  }
  void updateData({
    required List<RouteModel> allRoutes,
    required Set<String> favoriteRoutes,
  }) {
    bool needsNotify = false;

    if (!listEquals(_allRoutes, allRoutes)) {
      _allRoutes = allRoutes;
      _filteredRoutes = _allRoutes;
      needsNotify = true;
    }

    if (!setEquals(_favoriteRoutes, favoriteRoutes)) {
      _favoriteRoutes = favoriteRoutes;
      needsNotify = true;
    }

    _syncFavoritesAndSelection();

    if (_isLoading && _allRoutes.isNotEmpty) {
      _isLoading = false;
      needsNotify = true;
    }

    if (needsNotify) {
      notifyListeners();
    }
  }

  void init() {
    _busSubscription?.cancel();
    _listenToActiveBuses();
    searchController.addListener(_filterRoutes);
    _listenToServiceStatus();

  }

  void reset() {
    _busSubscription?.cancel();
    _busSubscription = null;
    _allRoutes = [];
    _favoriteRoutes = {};
    _activeBuses = {};
    _selectedRouteIds = [];
    _allSelectedParaderos = [];
    _paraderoColors = {};
    _isShortcutMode = false;
    _filteredRoutes = [];
    _temporaryNonFavoriteSelection = {};
    _isLoading = true; 
    _currentUserLocation = null;
    _locationSubscription?.cancel();
    _locationSubscription = null;
    _serviceStatusSubscription?.cancel();
    _serviceStatusSubscription = null;
    _stopPositionListener(); 
    routeSelectorFocusNode.unfocus();

    notifyListeners();
  }

  @override
  void dispose() {
    searchController.removeListener(_filterRoutes);
    searchController.dispose();
    _busSubscription?.cancel();
    _locationSubscription?.cancel();
    _locationSubscription = null;
    _serviceStatusSubscription?.cancel();
    _serviceStatusSubscription = null;
    _stopPositionListener();
    routeSelectorFocusNode.dispose();
    originController.dispose();
    originFocusNode.dispose();

    super.dispose();
  }

  void _listenToServiceStatus() {
    _serviceStatusSubscription?.cancel();
    _serviceStatusSubscription = Geolocator.getServiceStatusStream()
        .listen((ServiceStatus status) {
      
      
      if (status == ServiceStatus.enabled) {
        _needsGpsEnabled = false; 
        _startPositionListener();
      } else {
        _stopPositionListener();
      }
    });
  }

    Future<void> _startPositionListener() async {
    if (_locationSubscription != null) return; // Ya estamos escuchando

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      return;
    }

    final locationSettings = LocationSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: 10,
    );

    _locationSubscription = Geolocator.getPositionStream(locationSettings: locationSettings)
      .listen((Position position) {
        _currentUserLocation = position;
        if (_isLocatingUser) {
          _isLocatingUser = false;
        }
        notifyListeners();
      }, onError: (error) {

        print("Error en getPositionStream: $error");
        _stopPositionListener();
      });
  }

  void _stopPositionListener() {
    _locationSubscription?.cancel();
    _locationSubscription = null;
    _currentUserLocation = null;
    notifyListeners();
  }


  void _syncFavoritesAndSelection() {
    final Set<String> newSelection = _favoriteRoutes.union(_temporaryNonFavoriteSelection);

    if (!setEquals(newSelection, _selectedRouteIds.toSet())) {
      _selectedRouteIds = newSelection.toList();
      _updateMapState();
    }
  }

  void toggleRouteSelection(RouteModel route) {
    final routeId = route.id;
    final isFavorite = _favoriteRoutes.contains(routeId);

    if (_selectedRouteIds.contains(routeId)) {
      _selectedRouteIds.remove(routeId);


      if (!isFavorite) {
        _temporaryNonFavoriteSelection.remove(routeId);
      }
    } else {
      _selectedRouteIds.add(routeId);
      if (!isFavorite) {
        _temporaryNonFavoriteSelection.add(routeId);
      }
      _resetMapToDefaultPosition();

    }
    _updateMapState();
  }

  void _listenToActiveBuses() {
    _busSubscription = _busActivoRef.onValue.listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      _activeBuses = {};
      if (data != null) {
        data.forEach((key, value) {
          _activeBuses[key as String] = value as Map<dynamic, dynamic>;
        });
      }
      notifyListeners();
    });
  }


  void _updateMapState() {
    final selectedRoutesFromIDs =
        _allRoutes.where((r) => _selectedRouteIds.contains(r.id)).toList();
    _updateParaderosAndColors(selectedRoutesFromIDs);
    notifyListeners();
  }

  void _filterRoutes() {
    final query = searchController.text.toLowerCase();
    _filteredRoutes = _allRoutes.where((route) {
      return route.nombre.toLowerCase().contains(query);
    }).toList();
    notifyListeners();
  }
  
 void _updateParaderosAndColors(List<RouteModel> routes) {
  final Map<String, StopModel> tempParaderosMap = {};
  final Map<String, List<RouteModel>> paraderosRoutes = {};

  final Map<String, List<Map<String, dynamic>>> paraderosRouteData = {}; 


  for (var route in routes) {
    final int routeHexColor = int.parse('0xFF${route.color.substring(1)}');
    final Color routeColor = Color(routeHexColor);

    for (int i = 0; i < route.paradas.length; i++) {
      final paraderoData = route.paradas[i];
      final paradero = paraderoData['paradero'] as StopModel;
      final int orden = paraderoData['orden'] as int;
      final String tipo = paraderoData['tipo_paradero_nombre'] as String;

      tempParaderosMap[paradero.id] = paradero;
      
      paraderosRouteData.putIfAbsent(paradero.id, () => []).add({
        'orden': orden,
        'tipo': tipo,
        'routeColor': routeColor,
      });
    }
  }

  final Map<String, Color> newParaderoColors = {};

  paraderosRouteData.forEach((paraderoId, dataList) {
    
    final data = dataList.first; 
    final String tipo = data['tipo'];
    final Color routeColor = data['routeColor'];

    Color finalColor;
    
    if (tipo == 'inicial') {
      finalColor = Colors.green.shade600; // 💚 Inicial: Verde
    } else if (tipo == 'final') {
      finalColor = Colors.red.shade600; // ❤️ Final: Rojo
    } else {
      finalColor = routeColor; // 💙 Intermedio: Color de la ruta
    }

    newParaderoColors[paraderoId] = finalColor;
    
    // Almacenar los datos visuales
    _paraderoVisualData[paraderoId] = {
      'orden': data['orden'],
      'tipo': tipo,
      // Si el paradero es parte de múltiples rutas, podrías querer un color especial (ej: Colors.blue), 
      // pero aquí usamos la lógica simple del tipo de paradero.
    };
  });

  _allSelectedParaderos = tempParaderosMap.values.toList();
  _paraderoColors = newParaderoColors;
  notifyListeners(); 
 }

  bool _isSelectorExpanded = false;

  bool get isSelectorExpanded => _isSelectorExpanded;


  void toggleSelectorExpansion() {
    _isSelectorExpanded = !_isSelectorExpanded;
    notifyListeners();

  }

  bool get isShortcutMode => _isShortcutMode;
  set isShortcutMode(bool value) {
    _isShortcutMode = value;
    notifyListeners();
  }
  void exitShortcutMode() {
    _isShortcutMode = false; 
    _selectedRouteIds = _favoriteRoutes.toList();
    _updateMapState();
    notifyListeners();
  }
  void setInitialShortcutRoute(RouteModel initialRoute) {
    _selectedRouteIds.clear();
    _temporaryNonFavoriteSelection.clear();
    _selectedRouteIds.add(initialRoute.id);
    isShortcutMode = true;
    _resetMapToDefaultPosition();

    _updateMapState();
  }
  // Route selector

  void collapseSelector() {
    _isSelectorExpanded = false;
    originFocusNode.unfocus(); 
  _showRecommendedRoutes = false;

    notifyListeners();
  }

}