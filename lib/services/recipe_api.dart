import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/recipe.dart';
import 'supabase_service.dart';

class RecipeApi {
  final SupabaseClient _client = SupabaseService.client;

  Future<List<Recipe>> getRecipes() async {
    final response = await _client
        .from('recipes')
        .select()
        .order('created_at', ascending: false);

    final List data = response as List;
    return data.map((e) => Recipe.fromJson(e)).toList();
  }
}
