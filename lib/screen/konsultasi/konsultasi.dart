import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:camera/camera.dart';
import '../../models/psikolog.dart';

class ConsultationScreen extends StatefulWidget {
  final Psychologist psychologist;

  const ConsultationScreen({super.key, required this.psychologist});

  @override
  State<ConsultationScreen> createState() => _ConsultationScreenState();
}

class _ConsultationScreenState extends State<ConsultationScreen> {
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isCameraInitialized = false;
  CameraDescription? _selectedCamera;

  bool isVideoCall = false;
  bool isVoiceCall = false;
  bool isChat = true;
  Duration remainingTime = const Duration(minutes: 30);
  final TextEditingController _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initCamera(CameraLensDirection.front);
  }

  Future<void> _initCamera([CameraLensDirection direction = CameraLensDirection.front]) async {
    _cameras = await availableCameras();
    if (_cameras != null && _cameras!.isNotEmpty) {
      final camera = _cameras!.firstWhere(
        (cam) => cam.lensDirection == direction,
        orElse: () => _cameras!.first,
      );
      _selectedCamera = camera;
      _cameraController?.dispose();
      _cameraController = CameraController(
        camera,
        ResolutionPreset.high,
      );
      await _cameraController!.initialize();
      setState(() {
        _isCameraInitialized = true;
      });
    }
  }

  void _switchCamera() async {
    if (_cameras == null || _cameras!.length < 2) return;
    final isFront = _selectedCamera?.lensDirection == CameraLensDirection.front;
    final newDirection = isFront ? CameraLensDirection.back : CameraLensDirection.front;
    setState(() {
      _isCameraInitialized = false;
    });
    await _initCamera(newDirection);
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_back, color: Colors.black),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.psychologist.name,
              style: GoogleFonts.kanit(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              widget.psychologist.specialization,
              style: GoogleFonts.kanit(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: CircleAvatar(
              radius: 18,
              backgroundImage: AssetImage(widget.psychologist.imagePath),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (isVideoCall) _buildVideoCallView(),
          if (isVoiceCall) _buildVoiceCallView(),
          if (isChat) _buildChatView(),
          _buildControlButtons(),
        ],
      ),
    );
  }

  Widget _buildChatView() {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFE3F6FD),
              borderRadius: BorderRadius.circular(8),
            ),
            margin: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.timer, size: 16, color: Color(0xFF0077B6)),
                const SizedBox(width: 8),
                Text(
                  'Sesi berakhir dalam ${remainingTime.inMinutes}:${(remainingTime.inSeconds % 60).toString().padLeft(2, '0')}',
                  style: GoogleFonts.kanit(
                    fontSize: 14,
                    color: const Color(0xFF0077B6),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildMessageBubble(
                  isMe: false,
                  message: 'Halo, ada yang bisa saya bantu?',
                  time: '10:30 AM',
                ),
                _buildMessageBubble(
                  isMe: true,
                  message: 'Saya merasa sangat cemas akhir-akhir ini',
                  time: '10:32 AM',
                ),
                _buildMessageBubble(
                  isMe: false,
                  message:
                      'Bisa ceritakan lebih detail apa yang membuat Anda cemas?',
                  time: '10:33 AM',
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.attach_file,
                            color: Color(0xFF7AD8FE),
                          ),
                          onPressed: () {},
                        ),
                        Expanded(
                          child: TextField(
                            controller: _messageController,
                            decoration: InputDecoration(
                              hintText: 'Ketik pesan...',
                              border: InputBorder.none,
                              hintStyle: GoogleFonts.kanit(color: Colors.grey),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.emoji_emotions_outlined,
                            color: Color(0xFF7AD8FE),
                          ),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  radius: 24,
                  backgroundColor: const Color(0xFF7AD8FE),
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: () {
                      if (_messageController.text.isNotEmpty) {
                        // Handle send message
                        _messageController.clear();
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoCallView() {
    return Expanded(
      child: Stack(
        children: [
          // Doctor's video feed (main view)
          Container(
            color: Colors.grey[200],
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundImage: AssetImage(widget.psychologist.imagePath),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.psychologist.name,
                    style: GoogleFonts.kanit(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    widget.psychologist.specialization,
                    style: GoogleFonts.kanit(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    '${remainingTime.inMinutes}:${(remainingTime.inSeconds % 60).toString().padLeft(2, '0')}',
                    style: GoogleFonts.kanit(
                      fontSize: 16,
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // User's small video preview
          Positioned(
            right: 20,
            top: 60,
            child: Container(
              width: 120,
              height: 160,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: _isCameraInitialized && _cameraController != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CameraPreview(_cameraController!),
                    )
                  : const Center(
                      child: Icon(
                        Icons.person,
                        size: 50,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
          Positioned(
            bottom: 8,
            right: 8,
            child: GestureDetector(
              onTap: _switchCamera,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.8),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.cameraswitch,
                  color: Colors.black,
                  size: 22,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceCallView() {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 60,
            backgroundImage: AssetImage(widget.psychologist.imagePath),
          ),
          const SizedBox(height: 24),
          Text(
            widget.psychologist.name,
            style: GoogleFonts.kanit(fontSize: 24, fontWeight: FontWeight.w600),
          ),
          Text(
            widget.psychologist.specialization,
            style: GoogleFonts.kanit(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 32),
          Text(
            '${remainingTime.inMinutes}:${(remainingTime.inSeconds % 60).toString().padLeft(2, '0')}',
            style: GoogleFonts.kanit(
              fontSize: 20,
              color: const Color(0xFF0077B6),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'Sedang berlangsung...',
            style: GoogleFonts.kanit(fontSize: 16, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildControlButtons() {
    if (isChat) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey[200]!)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildCallOptionButton(
              icon: Icons.videocam,
              label: 'Video',
              onPressed: () {
                setState(() {
                  isVideoCall = true;
                  isVoiceCall = false;
                  isChat = false;
                });
              },
            ),
            _buildCallOptionButton(
              icon: Icons.call,
              label: 'Suara',
              onPressed: () {
                setState(() {
                  isVideoCall = false;
                  isVoiceCall = true;
                  isChat = false;
                });
              },
            ),
            _buildCallOptionButton(
              icon: Icons.more_horiz,
              label: 'Lainnya',
              onPressed: () {
                _showMoreOptions(context);
              },
            ),
          ],
        ),
      );
    } else {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey[200]!)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: Colors.grey[200],
              child: IconButton(
                icon: const Icon(Icons.mic_off, color: Colors.black),
                onPressed: () {},
              ),
            ),
            CircleAvatar(
              radius: 28,
              backgroundColor: Colors.grey[200],
              child: IconButton(
                icon: const Icon(Icons.videocam_off, color: Colors.black),
                onPressed: () {},
              ),
            ),
            CircleAvatar(
              radius: 32,
              backgroundColor: const Color(0xFFFE7A7A),
              child: IconButton(
                icon: const Icon(Icons.call_end, color: Colors.white, size: 28),
                onPressed: () {
                  setState(() {
                    isVideoCall = false;
                    isVoiceCall = false;
                    isChat = true;
                  });
                },
              ),
            ),
            CircleAvatar(
              radius: 28,
              backgroundColor: Colors.grey[200],
              child: IconButton(
                icon: const Icon(Icons.volume_up, color: Colors.black),
                onPressed: () {},
              ),
            ),
            CircleAvatar(
              radius: 28,
              backgroundColor: Colors.grey[200],
              child: IconButton(
                icon: const Icon(Icons.more_horiz, color: Colors.black),
                onPressed: () {
                  _showMoreOptions(context);
                },
              ),
            ),
          ],
        ),
      );
    }
  }

  void _showMoreOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.notes, color: Color(0xFF7AD8FE)),
                title: Text('Catatan Konsultasi', style: GoogleFonts.kanit()),
                onTap: () {
                  Navigator.pop(context);
                  // Navigate to notes screen
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.file_present,
                  color: Color(0xFF7AD8FE),
                ),
                title: Text('File & Dokumen', style: GoogleFonts.kanit()),
                onTap: () {
                  Navigator.pop(context);
                  // Navigate to files screen
                },
              ),
              ListTile(
                leading: const Icon(Icons.report, color: Color(0xFF7AD8FE)),
                title: Text('Laporan Sesi', style: GoogleFonts.kanit()),
                onTap: () {
                  Navigator.pop(context);
                  // Navigate to report screen
                },
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.grey),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(
                  'Tutup',
                  style: GoogleFonts.kanit(color: Colors.grey[700]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCallOptionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(icon, size: 28, color: const Color(0xFF7AD8FE)),
          onPressed: onPressed,
        ),
        Text(
          label,
          style: GoogleFonts.kanit(fontSize: 12, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildMessageBubble({
    required bool isMe,
    required String message,
    required String time,
  }) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isMe ? const Color(0xFF7AD8FE) : const Color(0xFFE3F6FD),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isMe ? const Radius.circular(16) : Radius.zero,
            bottomRight: isMe ? Radius.zero : const Radius.circular(16),
          ),
        ),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              message,
              style: GoogleFonts.kanit(
                fontSize: 14,
                color: isMe ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              time,
              style: GoogleFonts.kanit(
                fontSize: 10,
                color: isMe ? Colors.white70 : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}