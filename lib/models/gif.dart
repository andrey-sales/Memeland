class Gif {
  const Gif({
    required this.id,
    required this.title,
    required this.previewUrl,
    required this.fullUrl,
    required this.aspectRatio,
    this.seenUrl,
  });

  final String id;
  final String title;
  final String previewUrl;
  final String fullUrl;
  final double aspectRatio;
  final String? seenUrl;

  static Gif? fromJson(Map<String, dynamic> json) {
    final images = json['images'] as Map<String, dynamic>? ?? const {};
    final preview = images['fixed_width'] as Map<String, dynamic>? ?? const {};
    final full = images['downsized_large'] as Map<String, dynamic>? ?? const {};
    final previewUrl = preview['webp'] ?? preview['url'];
    if (previewUrl is! String || previewUrl.isEmpty) return null;

    final width = double.tryParse('${preview['width']}') ?? 0;
    final height = double.tryParse('${preview['height']}') ?? 0;
    final fullUrl = full['url'];
    final title = '${json['title'] ?? ''}'.trim();

    return Gif(
      id: json['id'] as String,
      title: title.isEmpty ? 'GIF' : title,
      previewUrl: previewUrl,
      fullUrl: fullUrl is String && fullUrl.isNotEmpty ? fullUrl : previewUrl,
      aspectRatio: width > 0 && height > 0 ? width / height : 1,
      seenUrl: json['analytics']?['onload']?['url'] as String?,
    );
  }
}
