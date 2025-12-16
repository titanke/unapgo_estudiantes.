import 'dart:async';
import 'package:app_transportes_unap_estudiantes/auth/models/user_models.dart';
import 'package:app_transportes_unap_estudiantes/services/firestore_service.dart';
import 'package:app_transportes_unap_estudiantes/students/models/route_models.dart';
import 'package:flutter/material.dart';


class RoutesViewModel extends ChangeNotifier {
  final FirestoreService _firestoreService;

  StreamSubscription? _routesStreamSubscription;
  String? _userId;

  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();

  void clearSearchQuery() {
    searchController.clear();
    setSearchQuery('');
    searchFocusNode.unfocus();
  }

  List<RouteModel> _allRoutes = [];
  Set<String> _favoriteRoutes = {};
  bool _mostrarFavoritosPrimero = false;
  bool _terminosAceptados = false;
  
  String _searchQuery = '';
  bool _isLoading = true;

  // --- Getters (sin cambios) ---
  Set<String> get favoriteRoutes => _favoriteRoutes;
  String get searchQuery => _searchQuery;
  bool get terminosAceptados => _terminosAceptados;
  bool get isLoading => _isLoading;
  List<RouteModel> get sortedAndFilteredRoutes {
    final routesToSort = List.of(_allRoutes);
    if (_mostrarFavoritosPrimero) {
      routesToSort.sort((a, b) {
        final isAFavorite = _favoriteRoutes.contains(a.id);
        final isBFavorite = _favoriteRoutes.contains(b.id);
        if (isAFavorite && !isBFavorite) return -1;
        if (!isAFavorite && isBFavorite) return 1;
        return a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase());
      });
    } else {
      routesToSort.sort((a, b) => a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()));
    }
    final query = _searchQuery.toLowerCase();
    return routesToSort.where((route) => route.nombre.toLowerCase().contains(query)).toList();
  }

  RoutesViewModel({required FirestoreService firestoreService})
      : _firestoreService = firestoreService;


  void init(String userId) {
    if (_userId == userId && _routesStreamSubscription != null) return;
    
    _userId = userId;
    _routesStreamSubscription?.cancel();
    
    _isLoading = true;
    notifyListeners();

    _routesStreamSubscription = _firestoreService.getRutasYParadasStream().listen((routes) {
      _allRoutes = routes;
      if (!_terminosAceptados && _favoriteRoutes.isEmpty) {
      } else {
        _isLoading = false;
      }
      notifyListeners();
    });
  }

  void updateUser(UserModel? user) {
    if (user != null) {
      _mostrarFavoritosPrimero = user.mostrarFavoritosPrimero;
      _favoriteRoutes = user.rutasFavoritas?.toSet() ?? {};
      _terminosAceptados = user.termminosAcceptados;
      _isLoading = _allRoutes.isEmpty; 
    } else {
      _mostrarFavoritosPrimero = false;
      _favoriteRoutes = {};
      _terminosAceptados = false;
      _isLoading = false;
    }
    notifyListeners();
  }

  void reset() {
    _routesStreamSubscription?.cancel();
    _routesStreamSubscription = null;
    _userId = null;
    _allRoutes = [];
    _favoriteRoutes = {};
    _mostrarFavoritosPrimero = false;
    _searchQuery = '';
    _isLoading = false;
    _terminosAceptados = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _routesStreamSubscription?.cancel();

    searchController.dispose();
    searchFocusNode.dispose(); 
    super.dispose();
  }

  Future<void> acceptTermsAndConditions() async {
    if (_userId != null) {
      await _firestoreService.updateUserTermsAccepted(_userId!);
      _terminosAceptados = true;
      notifyListeners();
    }
  }

  void toggleFavorite(String routeId) {
    if (_favoriteRoutes.contains(routeId)) {
      _favoriteRoutes.remove(routeId);
    } else {
      _favoriteRoutes.add(routeId);
    }
    
    _firestoreService.updateUserFavorites(_userId!, _favoriteRoutes.toList());
    
  }  
  
  void setSearchQuery(String query) {
    if (_searchQuery != query) {
      _searchQuery = query;
      notifyListeners();
    }
  }
}