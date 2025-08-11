class HealthTestCategory {
  final String name;
  final String description;
  final String imageUrl;

  HealthTestCategory({
    required this.name,
    required this.description,
    required this.imageUrl,
  });
}



List<HealthTestCategory> healthTestCategories = [
  HealthTestCategory(
    name: 'Tes Kesehatan Mental',
    description: 'Mengukur tingkat kesehatan mental Anda.',
    imageUrl: 'https://example.com/image1.png',
  ),
  HealthTestCategory(
    name: 'Tes Kesehatan Fisik',
    description: 'Mengukur tingkat kesehatan tubuh Anda.',
    imageUrl: 'https://example.com/image2.png',
  ),
  HealthTestCategory(
    name: 'Tes Kesehatan Gigi',
    description: 'Mengukur kondisi kesehatan gigi Anda.',
    imageUrl: 'https://example.com/image3.png',
  ),
];
