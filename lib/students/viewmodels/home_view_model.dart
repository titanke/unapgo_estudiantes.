import 'package:flutter/foundation.dart';

// viewmodels/home_view_model.dart

class HomeViewModel extends ChangeNotifier {
  int _selectedIndex = 0;
  bool _isShortcutMode = false;

  int get selectedIndex => _selectedIndex;
  bool get isShortcutMode => _isShortcutMode;

  void setSelectedIndex(int index) {
    _selectedIndex = index;
    if (index == 0) {
      _isShortcutMode = false;
    }
    notifyListeners();
  }

  void enterShortcutMode() {
    _isShortcutMode = true;
    _selectedIndex = 0;
    notifyListeners();
  }

  void exitShortcutMode() {
    _isShortcutMode = false;
    _selectedIndex = 1;
    notifyListeners();
  }

  void reset() {
    _selectedIndex = 0; // Vuelve a la pantalla de mapa (índice 0)
    _isShortcutMode = false;
    notifyListeners();
  }
}