import 'package:flutter/material.dart';

class WishlistProvider extends ChangeNotifier {
  final Set<String> _ids = {};
  bool contains(String id) => _ids.contains(id);
  Set<String> get ids => _ids;

  void toggle(String id) {
    _ids.contains(id) ? _ids.remove(id) : _ids.add(id);
    notifyListeners();
  }
}
