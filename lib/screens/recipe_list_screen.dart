import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/recipe_provider.dart';
import 'recipe_detail_screen.dart';

class RecipeListScreen extends StatefulWidget {
  const RecipeListScreen({super.key});

  @override
  State<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends State<RecipeListScreen> {
  @override
  void initState() {
    super.initState();
    // aman: panggil setelah frame pertama
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RecipeProvider>().fetchRecipes();
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<RecipeProvider>();

    if (p.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (p.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Gagal memuat resep:\n${p.error}'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => context.read<RecipeProvider>().fetchRecipes(),
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (p.recipes.isEmpty) {
      return const Center(child: Text('Resep kosong'));
    }

    return RefreshIndicator(
      onRefresh: () => context.read<RecipeProvider>().fetchRecipes(),
      child: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: p.recipes.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final r = p.recipes[index];

          final imageOk = r.imageUrl.trim().isNotEmpty;

          return InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RecipeDetailScreen(recipe: r),
                ),
              );
            },
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.black12),
              ),
              child: Row(
                children: [
                  // ✅ IMAGE
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(14),
                      bottomLeft: Radius.circular(14),
                    ),
                    child: SizedBox(
                      width: 110,
                      height: 90,
                      child: imageOk
                          ? Image.network(
                              r.imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => _imageFallback(),
                              loadingBuilder: (context, child, progress) {
                                if (progress == null) return child;
                                return const Center(
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                );
                              },
                            )
                          : _imageFallback(),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // ✅ TEXT
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            r.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            r.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ✅ FAVORITE
                  IconButton(
                    icon: Icon(
                      p.isFavorite(r.id) ? Icons.favorite : Icons.favorite_border,
                      color: Colors.red,
                    ),
                    onPressed: () => p.toggleFavorite(r.id),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _imageFallback() {
    return Container(
      color: Colors.black12,
      child: const Center(
        child: Icon(Icons.restaurant, size: 34),
      ),
    );
  }
}
