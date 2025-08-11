// import 'package:flutter/material.dart';
// import 'package:video_player/video_player.dart';
// import 'package:chewie/chewie.dart';

// class VideoPlayerScreen extends StatefulWidget {
//   final Map<String, dynamic> content;

//   const VideoPlayerScreen({super.key, required this.content});

//   @override
//   State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
// }

// class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
//   late VideoPlayerController _videoPlayerController;
//   ChewieController? _chewieController;
//   bool _isLoading = true;
//   String? _errorMessage;

//   @override
//   void initState() {
//     super.initState();
//     _initializeVideo();
//   }

//   void _initializeVideo() async {
//     try {
//       // Cek apakah video dari network atau assets
//       if (widget.content['videoUrl'].startsWith('http')) {
//         _videoPlayerController = VideoPlayerController.network(
//           'https://www.youtube.com/watch?v=_edfOCo8XZY', // Ganti URL nyata
//         );
//       } else {
//         _videoPlayerController = VideoPlayerController.asset(
//           'assets/video/videoplayback.mp4', // Sesuaikan path
//         );
//       }

//       await _videoPlayerController.initialize();

//       _chewieController = ChewieController(
//         videoPlayerController: _videoPlayerController,
//         autoPlay: true,
//         looping: false,
//         aspectRatio: 16 / 9,
//         showControls: true,
//         materialProgressColors: ChewieProgressColors(
//           playedColor: const Color(0xFF7AD8FE),
//           handleColor: const Color(0xFF7AD8FE),
//           backgroundColor: Colors.grey,
//           bufferedColor: Colors.grey[300]!,
//         ),
//       );

//       setState(() {
//         _isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         _errorMessage = 'Gagal memuat video: ${e.toString()}';
//         _isLoading = false;
//       });
//     }
//   }

//   @override
//   void dispose() {
//     _videoPlayerController.dispose();
//     _chewieController?.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: Text(widget.content['title']),
//       ),
//       body: FutureBuilder<List<Video>>(
//         future: _videosFuture,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           } else if (snapshot.hasError) {
//             return Center(child: Text('Error: ${snapshot.error}'));
//           } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
//             return const Center(child: Text('No videos available'));
//           }

//           final videos = snapshot.data!;

//           return Column(
//             children: [
//               // Video Info
//               Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       widget.content['title'],
//                       style: const TextStyle(
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       '${widget.content['author']} • ${widget.content['views']} • ${widget.content['uploadTime']}',
//                       style: TextStyle(fontSize: 14, color: Colors.grey[600]),
//                     ),
//                     const SizedBox(height: 16),

//                     // Action Buttons
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceAround,
//                       children: [
//                         _buildActionButton(
//                           Icons.thumb_up,
//                           '${widget.content['likes']}',
//                         ),
//                         _buildActionButton(Icons.thumb_down, 'Dislike'),
//                         _buildActionButton(Icons.share, 'Share'),
//                         _buildActionButton(Icons.download, 'Download'),
//                         _buildActionButton(Icons.save, 'Save'),
//                       ],
//                     ),
//                     const SizedBox(height: 16),

//                     // Description
//                     Container(
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: Colors.grey[100],
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             widget.content['description'],
//                             style: const TextStyle(fontSize: 14),
//                           ),
//                           const SizedBox(height: 8),
//                           Text(
//                             'Show more',
//                             style: TextStyle(
//                               color: Colors.blue[600],
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 24),

//                     // Comments Section
//                     const Text(
//                       'Comments',
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                       ),
//                       z,
//                     ),
//                     const SizedBox(height: 8),
//                     _buildComment(
//                       'User123',
//                       'This video helped me relax so much!',
//                       '2 days ago',
//                       'https://randomuser.me/api/portraits/men/1.jpg',
//                     ),
//                     _buildComment(
//                       'HappyViewer',
//                       'Great content as always!',
//                       '1 week ago',
//                       'https://randomuser.me/api/portraits/women/2.jpg',
//                     ),
//                     const SizedBox(height: 16),
//                     TextField(
//                       decoration: InputDecoration(
//                         hintText: 'Add a comment...',
//                         suffixIcon: Icon(Icons.send, color: Colors.blue[600]),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(24),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }

// Widget _buildActionButton(IconData icon, String label) {
//   return Column(
//     children: [
//       Icon(icon, color: Colors.grey[700]),
//       const SizedBox(height: 4),
//       Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[700])),
//     ],
//   );
// }

// Widget _buildComment(
//   String username,
//   String comment,
//   String time,
//   String avatar,
// ) {
//   return Padding(
//     padding: const EdgeInsets.symmetric(vertical: 8),
//     child: Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         CircleAvatar(radius: 20, backgroundImage: NetworkImage(avatar)),
//         const SizedBox(width: 12),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 username,
//                 style: const TextStyle(fontWeight: FontWeight.bold),
//               ),
//               Text(comment),
//               const SizedBox(height: 4),
//               Text(
//                 time,
//                 style: TextStyle(fontSize: 12, color: Colors.grey[600]),
//               ),
//             ],
//           ),
//         ),
//         Icon(Icons.thumb_up_outlined, size: 16, color: Colors.grey[600]),
//       ],
//     ),
//   );
// }

// Future<List<Video>> get _videosFuture async {
//   // Simulasi pengambilan data video
//   await Future.delayed(const Duration(seconds: 2));
//   return [
//     Video(
//       id: 1,
//       judul: 'Contoh Video',
//       deskripsi: 'Ini adalah deskripsi contoh video.',
//       thumbnail: 'https://via.placeholder.com/150',
//       videoPath: 'https://www.youtube.com/watch?v=_edfOCo8XZY',
//     ),
//   ];
// }
