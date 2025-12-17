// file: lib/screens/beranda/notification_modal.dart
import 'package:flutter/material.dart';
import '../../utils/time_formatter.dart';

class NotificationModal extends StatefulWidget {
  final List<Map<String, dynamic>> notifications;
  final Function(int) onMarkAsRead;
  final Function() onMarkAllAsRead;
  
  const NotificationModal({
    super.key,
    required this.notifications,
    required this.onMarkAsRead,
    required this.onMarkAllAsRead,
  });

  @override
  State<NotificationModal> createState() => _NotificationModalState();
}

class _NotificationModalState extends State<NotificationModal> {
  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.5,
      minChildSize: 0.3,
      maxChildSize: 0.85,
      builder: (context, scrollController) {
        return Column(
          children: [
            Container(
              width: 40,
              height: 5,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 8,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Notifikasi',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      if (widget.notifications.any((n) => !n['isRead']))
                        TextButton(
                          onPressed: widget.onMarkAllAsRead,
                          child: const Text(
                            'Tandai dibaca',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.blue,
                            ),
                          ),
                        ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: widget.notifications.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      controller: scrollController,
                      itemCount: widget.notifications.length,
                      itemBuilder: (context, index) {
                        final notif = widget.notifications[index];
                        final isRead = notif['isRead'] ?? true;
                        
                        return _buildNotificationItem(notif, isRead);
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_off_outlined,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            'Tidak ada notifikasi',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Semua notifikasi akan muncul di sini',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[400],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(Map<String, dynamic> notif, bool isRead) {
    final timeText = TimeFormatter.formatRelativeTime(notif['time'] ?? '');
    
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.grey[200]!,
            width: 1,
          ),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _getNotificationColor(notif['type'] ?? 'default'),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            _getNotificationIcon(notif['type'] ?? 'default'),
            color: Colors.white,
            size: 20,
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    notif['title'] ?? 'Notifikasi',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                      color: isRead ? Colors.black : const Color(0xFF0077B6),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (!isRead)
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              notif['desc'] ?? 'Deskripsi notifikasi',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              timeText,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[500],
              ),
            ),
            if (notif['type'] == 'payment')
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Berhasil',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.green[700],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        onTap: () {
          if (!isRead) {
            widget.onMarkAsRead(notif['id']);
          }
          _handleNotificationTap(notif);
        },
      ),
    );
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'payment':
        return const Color(0xFF4CAF50);
      case 'reminder':
        return const Color(0xFFFF9800);
      case 'article':
        return const Color(0xFF2196F3);
      case 'review':
        return const Color(0xFFFFC107);
      case 'consultation':
        return const Color(0xFF9C27B0);
      case 'promo':
        return const Color(0xFFE91E63);
      default:
        return const Color(0xFF0077B6);
    }
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'payment':
        return Icons.payment;
      case 'reminder':
        return Icons.notifications;
      case 'article':
        return Icons.article;
      case 'review':
        return Icons.star;
      case 'consultation':
        return Icons.people;
      case 'promo':
        return Icons.local_offer;
      default:
        return Icons.notifications_none;
    }
  }

  void _handleNotificationTap(Map<String, dynamic> notif) {
    Navigator.pop(context); // Tutup modal dulu
    
    final type = notif['type'] ?? '';
    // Lakukan navigasi berdasarkan type
    switch (type) {
      case 'payment':
        Navigator.pushNamed(context, '/payment-history');
        break;
      case 'consultation':
        Navigator.pushNamed(
          context, 
          '/consultation-detail',
          arguments: {'consultation_id': notif['consultation_id']},
        );
        break;
      // Tambahkan case lain sesuai kebutuhan
    }
  }
}