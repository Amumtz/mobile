// file: lib/services/video_service.dart
import '../../database/databaseHelper.dart';
import '../../service/shared_preferences_service.dart';
import '../../database/dummy_video.dart';

class VideoService {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Get all videos
  Future<List<Map<String, dynamic>>> getAllVideos() async {
    return await _dbHelper.getAllVideos();
  }

  // Get videos by category
  Future<List<Map<String, dynamic>>> getVideosByCategory(String category) async {
    return await _dbHelper.getVideosByCategory(category);
  }

  // Get favorite videos
  Future<List<Map<String, dynamic>>> getFavoriteVideos() async {
    return await _dbHelper.getFavoriteVideos();
  }

  // Toggle video favorite
  Future<void> toggleFavorite(int videoId, bool isFavorite) async {
    await _dbHelper.toggleVideoFavorite(videoId, isFavorite);
  }

  // Get video by ID
  Future<Map<String, dynamic>?> getVideoById(int id) async {
    return await _dbHelper.getVideoById(id);
  }

  // Increment video views
  Future<void> incrementViews(int videoId) async {
    await _dbHelper.incrementVideoViews(videoId);
  }

  // Search videos
  Future<List<Map<String, dynamic>>> searchVideos(String query) async {
    return await _dbHelper.searchVideos(query);
  }

  // Get all categories
  Future<List<String>> getCategories() async {
    // Use dummy data for categories
    return DummyVideoData.getAllCategories();
  }

  // Get recent videos
  Future<List<Map<String, dynamic>>> getRecentVideos({int limit = 10}) async {
    final allVideos = await getAllVideos();
    return allVideos.take(limit).toList();
  }

  // Get popular videos
  Future<List<Map<String, dynamic>>> getPopularVideos({int limit = 10}) async {
    final allVideos = await getAllVideos();
    allVideos.sort((a, b) => (b['views'] as int).compareTo(a['views'] as int));
    return allVideos.take(limit).toList();
  }

  // Video playlist methods
  Future<List<Map<String, dynamic>>> getUserVideoPlaylists() async {
    final userId = await SharedPreferencesService.getUserId();
    if (userId == null) return [];
    return await _dbHelper.getUserVideoPlaylists(userId);
  }

  Future<int> createVideoPlaylist({
    required String name,
    String? description,
  }) async {
    final userId = await SharedPreferencesService.getUserId();
    if (userId == null) return 0;
    
    return await _dbHelper.createVideoPlaylist(
      userId: userId,
      name: name,
      description: description,
    );
  }

  Future<void> addVideoToPlaylist(int playlistId, int videoId) async {
    await _dbHelper.addVideoToPlaylist(
      playlistId: playlistId,
      videoId: videoId,
    );
  }

  Future<List<Map<String, dynamic>>> getVideoPlaylistVideos(int playlistId) async {
    return await _dbHelper.getVideoPlaylistVideos(playlistId);
  }
}