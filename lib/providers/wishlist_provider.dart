import 'dart:async';

import 'package:flutter/material.dart';

import '../services/wishlist_service.dart';

class WishlistProvider extends ChangeNotifier {
  final Set<String> _ids = {};
  StreamSubscription<Set<String>>? _wishlistSubscription;
  String? _syncUserId;

  bool contains(String id) => _ids.contains(id);
  Set<String> get ids => _ids;

  Future<void> toggle(String id, {String? userId}) async {
    final isSaved = _ids.contains(id);
    if (isSaved) {
      _ids.remove(id);
    } else {
      _ids.add(id);
    }
    notifyListeners();

    if (userId == null || userId.trim().isEmpty) return;

    try {
      if (isSaved) {
        await WishlistService.instance.remove(userId: userId, productId: id);
      } else {
        await WishlistService.instance.add(userId: userId, productId: id);
      }
    } catch (_) {
      if (isSaved) {
        _ids.add(id);
      } else {
        _ids.remove(id);
      }
      notifyListeners();
      rethrow;
    }
  }

  void syncWishlist(String userId) {
    if (_syncUserId == userId) return;
    _wishlistSubscription?.cancel();
    _syncUserId = userId;
    _wishlistSubscription =
        WishlistService.instance.streamWishlistIds(userId).listen((ids) {
      _ids
        ..clear()
        ..addAll(ids);
      notifyListeners();
    });
  }

  void stopWishlistSync() {
    _wishlistSubscription?.cancel();
    _wishlistSubscription = null;
    _syncUserId = null;
  }

  void clear() {
    _ids.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _wishlistSubscription?.cancel();
    super.dispose();
  }
}
