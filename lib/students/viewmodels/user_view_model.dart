// viewmodels/user_view_model.dart

import 'dart:async';
import 'package:app_transportes_unap_estudiantes/auth/models/user_models.dart';
import 'package:app_transportes_unap_estudiantes/services/firestore_service.dart';
import 'package:flutter/material.dart';

class UserViewModel extends ChangeNotifier {
  final FirestoreService _firestoreService;
  UserViewModel({required FirestoreService firestoreService}) : _firestoreService = firestoreService;

  UserModel? _user;
  UserModel? get user => _user;

  StreamSubscription? _userSubscription;
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  void init(String uid) {
    _userSubscription?.cancel();
    _isLoading = true;
    notifyListeners();
    _userSubscription = _firestoreService.getUserStream(uid).listen((userModel) {
      _user = userModel;
      _isLoading = false;
      notifyListeners();
    }, onError: (error) {
      print("Error en UserViewModel: $error");
      _isLoading = false;
      notifyListeners();
    });
  }

  void reset() {
    _userSubscription?.cancel();
    _userSubscription = null;
    _user = null;
    _isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _userSubscription?.cancel();
    super.dispose();
  }
}