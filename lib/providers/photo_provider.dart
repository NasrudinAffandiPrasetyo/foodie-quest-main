import 'dart:io';
import 'package:flutter/material.dart';
import '../models/food_photo.dart';
import '../services/photo_api.dart';

class PhotoProvider extends ChangeNotifier {
  final PhotoApi _api = PhotoApi();

  List<FoodPhoto> _photos = [];
  bool _loading = false;

  List<FoodPhoto> get photos => _photos;
  bool get loading => _loading;

  Future<void> fetchPhotos() async {
    _loading = true;
    notifyListeners();

    try {
      final data = await _api.fetchPhotos();
      _photos = data.map((e) => FoodPhoto.fromJson(e)).toList();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> uploadPhoto({
    required File file,
    String? caption,
  }) async {
    _loading = true;
    notifyListeners();

    try {
      await _api.uploadToStorageAndInsertRow(file: file, caption: caption);
      await fetchPhotos(); // ✅ refresh supaya langsung muncul di tab Photos
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
