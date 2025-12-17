// file: lib/database/dummy_psikolog.dart
import '../model/psikolog.dart';

class DummyPsikologData {
  static final List<Psychologist> semuaPsikolog = [
    Psychologist(
      id: 1,
      name: 'Dr. Sarah Wijaya',
      specialization: 'Psikolog Klinis',
      experience: 10,
      rating: 4.8,
      price: 300000,
      imagePath: 'assets/images/psikolog (1).jpeg',
      tags: ['Depresi', 'Kecemasan', 'Stres', 'Trauma'],
      schedule: {
        'Senin': '09:00 - 17:00',
        'Rabu': '09:00 - 17:00',
        'Jumat': '09:00 - 17:00',
        'Sabtu': '10:00 - 15:00',
      }, userId: null,
    ),
    Psychologist(
      id: 2,
      name: 'Budi Santoso, M.Psi',
      specialization: 'Psikolog Anak & Remaja',
      experience: 8,
      rating: 4.7,
      price: 250000,
      imagePath: 'assets/images/psikolog (2).jpeg',
      tags: ['Anak', 'Remaja', 'Pendidikan', 'Keluarga'],
      schedule: {
        'Selasa': '10:00 - 18:00',
        'Kamis': '10:00 - 18:00',
        'Sabtu': '09:00 - 14:00',
      },
    ),
    Psychologist(
      id: 3,
      name: 'Dr. Anita Rahman',
      specialization: 'Psikoterapis',
      experience: 12,
      rating: 4.9,
      price: 350000,
      imagePath: 'assets/images/psikolog (3).jpeg',
      tags: ['Trauma', 'PTSD', 'Konseling', 'Hubungan'],
      schedule: {
        'Senin': '08:00 - 16:00',
        'Rabu': '08:00 - 16:00',
        'Jumat': '08:00 - 16:00',
      },
    ),
    Psychologist(
      id: 4,
      name: 'Rina Hartati, M.Psi',
      specialization: 'Psikolog Pendidikan',
      experience: 7,
      rating: 4.6,
      price: 200000,
      imagePath: 'assets/images/psikolog (4).jpeg',
      tags: ['Pendidikan', 'Motivasi', 'Karir', 'Pengembangan Diri'],
      schedule: {
        'Selasa': '13:00 - 20:00',
        'Kamis': '13:00 - 20:00',
        'Minggu': '09:00 - 12:00',
      },
    ),
    Psychologist(
      id: 5,
      name: 'Dr. Andi Prasetyo',
      specialization: 'Psikiater & Psikoterapis',
      experience: 15,
      rating: 4.9,
      price: 400000,
      imagePath: 'assets/images/psikolog (5).jpeg',
      tags: ['Depresi', 'Bipolar', 'Skizofrenia', 'Obat'],
      schedule: {
        'Senin': '07:00 - 15:00',
        'Rabu': '07:00 - 15:00',
        'Jumat': '07:00 - 15:00',
      },
    ),
  ];

  static List<Psychologist> getPsikolog() {
    return semuaPsikolog;
  }

  static Psychologist? getPsikologById(int id) {
    try {
      return semuaPsikolog.firstWhere((psikolog) => psikolog.id == id);
    } catch (e) {
      return null;
    }
  }

  static List<Psychologist> getPsikologBySpecialization(String specialization) {
    if (specialization == 'Semua') return semuaPsikolog;
    return semuaPsikolog
        .where((psikolog) => 
            psikolog.specialization.toLowerCase().contains(specialization.toLowerCase()) ||
            psikolog.tags.any((tag) => tag.toLowerCase().contains(specialization.toLowerCase())))
        .toList();
  }

  static List<String> getSpecializations() {
    final specializations = semuaPsikolog.map((p) => p.specialization).toSet();
    return ['Semua', ...specializations];
  }

  static List<String> getAllTags() {
    final allTags = <String>{};
    for (var psikolog in semuaPsikolog) {
      allTags.addAll(psikolog.tags);
    }
    return allTags.toList();
  }
}