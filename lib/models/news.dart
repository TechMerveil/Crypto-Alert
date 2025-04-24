class CryptoNews {
  final String title;
  final String description;
  final String url;
  final String imageUrl;
  final String source;
  final DateTime publishedAt;

  CryptoNews({
    required this.title,
    required this.description,
    required this.url,
    required this.imageUrl,
    required this.source,
    required this.publishedAt,
  });

  factory CryptoNews.fromJson(Map<String, dynamic> json) {
    return CryptoNews(
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      url: json['url'] ?? '',
      imageUrl: json['urlToImage'] ?? '',
      source: json['source']?['name'] ?? '',
      publishedAt:
          json['publishedAt'] != null
              ? DateTime.parse(json['publishedAt'])
              : DateTime.now(),
    );
  }
}
