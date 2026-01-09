import 'package:flutter/material.dart';
import '../models/recipe.dart';

class RecipeDetailScreen extends StatelessWidget {
  final Recipe recipe;
  const RecipeDetailScreen({super.key, required this.recipe});

  List<String> _toLines(String raw) {
    final t = raw.trim();
    if (t.isEmpty) return [];
    return t
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  // ✅ FIXED: parsing steps robust (handle "\n" literal + "1." "2." patterns)
  List<String> _toSteps(String raw) {
    final t = raw.trim();
    if (t.isEmpty) return [];

    // kalau di DB tersimpan "\n" literal, ubah jadi newline beneran
    final normalized = t.replaceAll(r'\n', '\n');

    // 1) coba split by newline dulu
    var parts = normalized
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    // 2) kalau masih satu baris, split berdasarkan pola "1." / "2)" dst
    if (parts.length <= 1) {
      parts = normalized
          .split(RegExp(r'\s*(?=\d+\s*[\.\)])')) // pecah sebelum "1." "2."
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    // 3) bersihkan prefix "1." / "2)" dst
    final cleaned = parts
        .map((line) =>
            line.replaceFirst(RegExp(r'^\d+\s*[\.\)]\s*'), '').trim())
        .where((line) => line.isNotEmpty)
        .toList();

    // 4) kalau masih 1 paragraf, pecah berdasarkan titik
    if (cleaned.length <= 1) {
      final splitByDot = normalized
          .split(RegExp(r'\.\s+'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .map((e) => e.endsWith('.') ? e : '$e.')
          .toList();
      return splitByDot.length >= 2 ? splitByDot : cleaned;
    }

    return cleaned;
  }

  List<String> _toIngredients(String raw) {
    final lines = _toLines(raw);
    if (lines.length == 1 && lines.first.contains(',')) {
      return lines.first
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return lines;
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = recipe.imageUrl.trim().isNotEmpty;
    final ingredients = _toIngredients(recipe.ingredients);
    final steps = _toSteps(recipe.instructions);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 280,
            centerTitle: true,
            iconTheme: const IconThemeData(color: Colors.white),
            backgroundColor: Colors.black,
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: true,
              titlePadding:
                  const EdgeInsets.only(left: 16, right: 16, bottom: 14),
              title: _HeaderTitle(title: recipe.title),
              background: hasImage
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          recipe.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: Colors.black12,
                            child: const Center(
                              child: Icon(Icons.broken_image, size: 56),
                            ),
                          ),
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return Container(
                              color: Colors.black12,
                              child: const Center(
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              ),
                            );
                          },
                        ),
                        // gradient biar judul putih kebaca
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0x55000000),
                                Color(0x00000000),
                                Color(0x99000000),
                                Color(0xE6000000),
                              ],
                              stops: [0.0, 0.35, 0.7, 1.0],
                            ),
                          ),
                        ),
                      ],
                    )
                  : Container(
                      color: Colors.black12,
                      child: const Center(
                        child: Icon(Icons.restaurant, size: 56),
                      ),
                    ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ✅ About / Description card modern
                  _InfoCard(
                    title: 'About',
                    icon: Icons.info_outline_rounded,
                    child: Text(
                      recipe.description.trim().isEmpty
                          ? 'No description available.'
                          : recipe.description.trim(),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 15.5,
                            height: 1.55,
                            color: Colors.black87,
                          ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // ✅ Ingredients Card
                  _SectionCard(
                    title: 'Ingredients',
                    icon: Icons.shopping_basket_outlined,
                    child: ingredients.isEmpty
                        ? const Text('-')
                        : Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: ingredients
                                .map(
                                  (ing) => Chip(
                                    label: Text(ing),
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                )
                                .toList(),
                          ),
                  ),

                  const SizedBox(height: 14),

                  // ✅ Steps Card (lebih rapi)
                  _SectionCard(
                    title: 'Steps',
                    icon: Icons.format_list_numbered_rounded,
                    child: steps.isEmpty
                        ? const Text('-')
                        : Column(
                            children: List.generate(steps.length, (i) {
                              final stepNo = i + 1;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _StepBadge(number: stepNo),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          color: const Color(0xFFF6F6F6),
                                          border: Border.all(
                                              color: Colors.black12),
                                        ),
                                        child: Text(
                                          steps[i],
                                          style: const TextStyle(
                                            fontSize: 15.5,
                                            height: 1.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderTitle extends StatelessWidget {
  final String title;
  const _HeaderTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: const Color(0x66000000),
          border: Border.all(color: const Color(0x22FFFFFF)),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 16.5,
            height: 1.2,
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _InfoCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Colors.white,
        border: Border.all(color: Colors.black12),
        boxShadow: const [
          BoxShadow(
            blurRadius: 14,
            offset: Offset(0, 6),
            color: Color(0x14000000),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black12),
        color: Colors.white,
        boxShadow: const [
          BoxShadow(
            blurRadius: 12,
            offset: Offset(0, 5),
            color: Color(0x12000000),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _StepBadge extends StatelessWidget {
  final int number;
  const _StepBadge({required this.number});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.black87,
      ),
      alignment: Alignment.center,
      child: Text(
        '$number',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
