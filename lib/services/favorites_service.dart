import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/amiibo.dart';

class FavoritesService extends ChangeNotifier {
  static const _key = 'favorites';
  final List<Amiibo> _favorites = [];
  SharedPreferences? _prefs;

  List<Amiibo> get favorites => List.unmodifiable(_favorites);

  Future<void> loadFavorites() async {
    _prefs ??= await SharedPreferences.getInstance();
    final list = _prefs!.getStringList(_key) ?? [];
    _favorites.clear();
    for (final s in list) {
      final m = json.decode(s) as Map<String, dynamic>;
      _favorites.add(Amiibo.fromJson(m));
    }
    notifyListeners();
  }

  Future<void> add(Amiibo item) async {
    if (isFavorite(item)) return;
    _favorites.add(item);
    await _save();
    notifyListeners();
  }

  Future<void> remove(Amiibo item) async {
    _favorites.removeWhere((e) => e.head == item.head && e.tail == item.tail);
    await _save();
    notifyListeners();
  }

  bool isFavorite(Amiibo item) {
    return _favorites.any((e) => e.head == item.head && e.tail == item.tail);
  }

  Future<void> _save() async {
    _prefs ??= await SharedPreferences.getInstance();
    final list = _favorites.map((e) => json.encode(e.toJson())).toList();
    await _prefs!.setStringList(_key, list);
  }
}
