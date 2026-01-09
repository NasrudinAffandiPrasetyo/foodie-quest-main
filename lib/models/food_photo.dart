class FoodPhoto {
  final int id;
  final String imageUrl;
  final String? caption;
  final String? uploadedBy;

  FoodPhoto({
    required this.id,
    required this.imageUrl,
    this.caption,
    this.uploadedBy,
  });

  factory FoodPhoto.fromJson(Map<String, dynamic> json) {
    return FoodPhoto(
      id: (json['id'] as num).toInt(),
      imageUrl: (json['image_url'] ?? '') as String,
      caption: json['caption'] as String?,
      uploadedBy: json['uploaded_by'] as String?,
    );
  }
}
