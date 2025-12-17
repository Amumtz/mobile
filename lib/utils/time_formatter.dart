// file: lib/utils/time_formatter.dart
import 'package:intl/intl.dart';

class TimeFormatter {
  static String formatRelativeTime(dynamic timeInput) {
    try {
      DateTime time;
      
      if (timeInput is DateTime) {
        time = timeInput;
      } else if (timeInput is String) {
        // Coba parse berbagai format waktu
        if (timeInput.contains('T')) {
          // ISO 8601 format
          time = DateTime.parse(timeInput);
        } else if (timeInput.contains('-') && timeInput.contains(':')) {
          // Format "yyyy-MM-dd HH:mm:ss"
          try {
            time = DateFormat('yyyy-MM-dd HH:mm:ss').parse(timeInput);
          } catch (e) {
            // Coba format lain
            time = DateFormat('dd/MM/yyyy HH:mm:ss').parse(timeInput);
          }
        } else if (timeInput.contains('/')) {
          // Format "dd/MM/yyyy"
          time = DateFormat('dd/MM/yyyy').parse(timeInput);
        } else {
          // Default to current time
          return 'Baru saja';
        }
      } else {
        return 'Baru saja';
      }
      
      return _calculateRelativeTime(time);
      
    } catch (e) {
      print('Error in formatRelativeTime: $e');
      return 'Baru saja';
    }
  }
  
  static String _calculateRelativeTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);
    
    // Jika waktu di masa depan (tidak valid)
    if (difference.isNegative) {
      return 'Segera';
    }
    
    // Jika kurang dari 1 menit
    if (difference.inSeconds < 60) {
      return 'Baru saja';
    }
    
    // Jika kurang dari 1 jam
    if (difference.inMinutes < 60) {
      final minutes = difference.inMinutes;
      return '$minutes ${minutes == 1 ? 'menit' : 'menit'} lalu';
    }
    
    // Jika kurang dari 24 jam
    if (difference.inHours < 24) {
      final hours = difference.inHours;
      return '$hours ${hours == 1 ? 'jam' : 'jam'} lalu';
    }
    
    // Jika kurang dari 7 hari
    if (difference.inDays < 7) {
      final days = difference.inDays;
      if (days == 1) {
        return 'Kemarin';
      }
      return '$days hari lalu';
    }
    
    // Jika kurang dari 30 hari
    if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      if (weeks == 1) {
        return '1 minggu lalu';
      }
      return '$weeks minggu lalu';
    }
    
    // Jika kurang dari 365 hari
    if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      if (months == 1) {
        return '1 bulan lalu';
      }
      return '$months bulan lalu';
    }
    
    // Lebih dari setahun - tampilkan tanggal
    return DateFormat('dd/MM/yyyy').format(time);
  }
  
  // Format untuk waktu mendatang (untuk reminder konsultasi)
  static String formatUpcomingTime(String timeString) {
    try {
      DateTime time;
      
      if (timeString.contains('T')) {
        time = DateTime.parse(timeString);
      } else if (timeString.contains('-') && timeString.contains(':')) {
        time = DateFormat('yyyy-MM-dd HH:mm:ss').parse(timeString);
      } else {
        return timeString;
      }
      
      final now = DateTime.now();
      final difference = time.difference(now);
      
      // Jika sudah lewat
      if (difference.isNegative) {
        return 'Sudah berlalu';
      }
      
      // Jika dalam 1 menit
      if (difference.inSeconds < 60) {
        return 'Segera';
      }
      
      // Jika dalam 1 jam
      if (difference.inMinutes < 60) {
        return '${difference.inMinutes} menit lagi';
      }
      
      // Jika dalam 24 jam
      if (difference.inHours < 24) {
        return '${difference.inHours} jam lagi';
      }
      
      // Jika dalam 7 hari
      if (difference.inDays < 7) {
        if (difference.inDays == 1) {
          return 'Besok';
        }
        return '${difference.inDays} hari lagi';
      }
      
      // Format tanggal lengkap
      return DateFormat('dd MMM yyyy', 'id_ID').format(time);
      
    } catch (e) {
      return timeString;
    }
  }
}