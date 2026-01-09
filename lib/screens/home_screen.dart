import 'package:flutter/material.dart';
import 'recipe_list_screen.dart';
import 'photo_gallery_screen.dart';
import 'upload_photo_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('FoodieQuest'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Recipes'),
              Tab(text: 'Photos'),
              Tab(text: 'Upload'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            RecipeListScreen(),
            PhotoGalleryScreen(),
            UploadPhotoScreen(),
          ],
        ),
      ),
    );
  }
}
