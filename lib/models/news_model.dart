class NewsModel {
  final String title;
  final String description;
  final String author;
  final String url;
  final String imageUrl;
  final String createdAt;
  final String category;

  const NewsModel({
    required this.title,
    required this.description,
    required this.author,
    required this.url,
    required this.imageUrl,
    required this.createdAt,
    required this.category,
  });

  factory NewsModel.fromJson(Map<String, dynamic> json) {
    return NewsModel(
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      author: json['source_name'] ?? 'Unknown',
      url: json['link'] ?? '',
      imageUrl: json['image_url'] ?? '',
      createdAt: json['pubDate'] ?? '',
      category: json['category'] is List && json['category'].isNotEmpty
          ? json['category'][0].toString()
          : 'General',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'source_name': author,
      'link': url,
      'image_url': imageUrl,
      'pubDate': createdAt,
      'category': [category],
    };
  }
}