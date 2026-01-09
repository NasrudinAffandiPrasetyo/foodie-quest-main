import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../services/recipe_api.dart';

class RecipeProvider extends ChangeNotifier {
  final RecipeApi _api = RecipeApi();

  List<Recipe> _recipes = [];
  final Set<int> _favorites = {};
  bool _loading = false;
  String? _error;

  List<Recipe> get recipes => _recipes;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> fetchRecipes() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _recipes = await _api.getRecipes();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  bool isFavorite(int id) => _favorites.contains(id);

  void toggleFavorite(int id) {
    if (_favorites.contains(id)) {
      _favorites.remove(id);
    } else {
      _favorites.add(id);
    }
    notifyListeners();
  }
}
