import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'edit_profile_page.dart';
import 'update_password_screen.dart';
import '../beranda/beranda_screen.dart';
import 'riwayat.dart';
import '../../widgets/bottom_nav_bar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Data user default
  final Map<String, dynamic> _userData = {
    'name': 'John Doe',
    'email': 'john.doe@example.com',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Profile',
          style: GoogleFonts.kanit(fontSize: 22, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Profile Header
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EditProfilePage(),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(20),
                margin: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF7AD8FE).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.grey[200],
                        border: Border.all(
                          color: const Color(0xFF7AD8FE),
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.person,
                        size: 30,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            _userData['name'],
                            style: GoogleFonts.kanit(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _userData['email'],
                            style: GoogleFonts.kanit(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Edit Profile',
                            style: GoogleFonts.kanit(
                              fontSize: 14,
                              color: const Color(0xFF7AD8FE),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
              ),
            ),

            // Account Settings Section
            _buildSectionTitle('Account Settings'),
            _buildProfileItem(
              context,
              icon: Icons.person_outline,
              title: 'Informasi Pribadi',
              page: EditProfilePage(),
            ),
            _buildProfileItem(
              context,
              icon: Icons.lock_outline,
              title: 'Password & Security',
              page: UpdatePasswordScreen(),
            ),
            _buildProfileItem(
              context,
              icon: Icons.notifications_outlined,
              title: 'Notifikasi',
            ),
            _buildProfileItem(
              context,
              icon: Icons.payment_outlined,
              title: 'Pembayaran',
            ),
            _buildProfileItem(
              context,
              icon: Icons.history_outlined,
              title: 'Riwayat',
              page: RiwayatPage(),
            ),

            // Support Section
            _buildSectionTitle('Support'),
            _buildProfileItem(
              context,
              icon: Icons.help_outline_outlined,
              title: 'FAQ',
            ),
            _buildProfileItem(
              context,
              icon: Icons.support_agent_outlined,
              title: 'Help Center',
            ),

            // Logout Button
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 10,
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.red.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: ListTile(
                  leading: Icon(Icons.logout, color: Colors.red[400]),
                  title: Text(
                    'Logout',
                    style: GoogleFonts.kanit(
                      fontSize: 16,
                      color: Colors.red[400],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  onTap: () {
                    _showLogoutDialog(context);
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 4), 
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Logout',
            style: GoogleFonts.kanit(fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Apakah Anda yakin ingin logout?',
            style: GoogleFonts.kanit(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Batal',
                style: GoogleFonts.kanit(color: Colors.grey),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Tambahkan logika logout di sini
              },
              child: Text(
                'Logout',
                style: GoogleFonts.kanit(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, left: 25, right: 25, bottom: 10),
      child: Text(
        title,
        style: GoogleFonts.kanit(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Colors.grey[600],
        ),
      ),
    );
  }

  Widget _buildProfileItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    Widget? page,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Colors.grey.withOpacity(0.1), width: 1),
          ),
        ),
        child: ListTile(
          leading: Icon(icon, color: const Color(0xFF7AD8FE)),
          title: Text(
            title,
            style: GoogleFonts.kanit(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          trailing: const Icon(Icons.chevron_right, color: Colors.grey),
          onTap: page != null
              ? () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => page),
                  );
                }
              : null,
        ),
      ),
    );
  }

 
}