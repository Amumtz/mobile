import 'package:flutter/material.dart';
import '../screen/beranda/beranda_screen.dart';
import '../screen/artikel/recommendation_page.dart';
import '../screen/profile/profile_screen.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  const BottomNavBar({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildBottomNavItem(
            context,
            iconUrl: 'https://storage.googleapis.com/codeless-app.appspot.com/uploads%2Fimages%2F0Rvjcy1OR9Q_Wgp2LFGg%2Fd1a72f7d-cf4b-4309-b718-0274934e3f8a.png',
            isActive: currentIndex == 0,
            onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Beranda())),
          ),
          _buildBottomNavItem(
            context,
            iconUrl: 'https://storage.googleapis.com/codeless-app.appspot.com/uploads%2Fimages%2F0Rvjcy1OR9Q_Wgp2LFGg%2Ff876840a-c4a4-41ae-b2c9-68f6c124ec37.png',
            isActive: currentIndex == 1,
            onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => RecommendationPage())),
          ),
          _buildBottomNavItem(
            context,
            iconUrl: 'https://storage.googleapis.com/codeless-app.appspot.com/uploads%2Fimages%2F0Rvjcy1OR9Q_Wgp2LFGg%2Fcdc176ab-0d0a-4c01-8da3-c0bb4ad5feed.png',
            isActive: currentIndex == 2,
          ),
          _buildBottomNavItem(
            context,
            iconUrl: 'https://storage.googleapis.com/codeless-app.appspot.com/uploads%2Fimages%2F0Rvjcy1OR9Q_Wgp2LFGg%2Fd2702d87-6748-4e72-bd4e-4f5147b8cedf.png',
            isActive: currentIndex == 3,
            onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ProfileScreen())),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavItem(BuildContext context,
      {required String iconUrl, bool isActive = false, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF7AD8FE).withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Image.network(
          iconUrl,
          width: 24,
          height: 24,
          color: isActive ? const Color(0xFF7AD8FE) : Colors.black.withOpacity(0.6),
        ),
      ),
    );
  }
}