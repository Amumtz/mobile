// file: lib/model/podcast.dart
class Podcast {
  final int id;
  final String title;
  final String speaker;
  final String audioUrl;
  final String imageUrl;
  final String duration;
  final String category;
  final String description;
  final String publishDate;
  final bool isFavorite;

  Podcast({
    required this.id,
    required this.title,
    required this.speaker,
    required this.audioUrl,
    required this.imageUrl,
    required this.duration,
    required this.category,
    required this.description,
    required this.publishDate,
    required this.isFavorite,
  });

  // Convert to Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'speaker': speaker,
      'audio_url': audioUrl,
      'image_url': imageUrl,
      'duration': duration,
      'category': category,
      'description': description,
      'publish_date': publishDate,
      'is_favorite': isFavorite ? 1 : 0,
    };
  }

  // Create from Map
  factory Podcast.fromMap(Map<String, dynamic> map) {
    return Podcast(
      id: map['id'],
      title: map['title'],
      speaker: map['speaker'],
      audioUrl: map['audio_url'],
      imageUrl: map['image_url'],
      duration: map['duration'],
      category: map['category'],
      description: map['description'],
      publishDate: map['publish_date'],
      isFavorite: map['is_favorite'] == 1,
    );
  }
}