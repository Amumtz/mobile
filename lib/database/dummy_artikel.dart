// file: lib/database/dummy_artikel.dart
import '../model/artikel.dart';

class DummyArtikelData {
  static final List<Artikel> semuaArtikel = [
    Artikel(
      id: 1,
      title: 'Memahami Depresi dan Cara Mengatasinya',
      content: '''
Depresi adalah kondisi kesehatan mental yang serius yang memengaruhi perasaan, cara berpikir, dan tindakan seseorang. Gejala depresi dapat bervariasi, namun umumnya mencakup:
• Perasaan sedih, kosong, atau putus asa yang berlangsung lebih dari dua minggu
• Kehilangan minat atau kesenangan dalam aktivitas yang biasa dinikmati
• Perubahan nafsu makan dan berat badan
• Gangguan tidur (insomnia atau terlalu banyak tidur)
• Kelelahan dan kekurangan energi
• Perasaan tidak berharga atau rasa bersalah yang berlebihan
• Kesulitan berkonsentrasi atau mengambil keputusan
• Pikiran tentang kematian atau bunuh diri

**Cara Mengatasi Depresi:**
1. **Konsultasi Profesional**: Temui psikolog atau psikiater untuk diagnosis dan pengobatan yang tepat.
2. **Terapi**: Terapi kognitif-perilaku (CBT) terbukti efektif mengatasi depresi.
3. **Obat-obatan**: Antidepresan dapat membantu menyeimbangkan bahan kimia di otak.
4. **Gaya Hidup Sehat**: Olahraga teratur, pola makan seimbang, dan tidur cukup.
5. **Dukungan Sosial**: Berbagi perasaan dengan orang yang dipercaya.
6. **Meditasi dan Mindfulness**: Teknik relaksasi untuk mengurangi stres.

Jika Anda atau orang terdekat mengalami gejala depresi, segera cari bantuan profesional.''',
      category: 'Kesehatan Mental',
      author: 'Dr. Sarah Wijaya',
      createdAt: DateTime(2024, 1, 15),
      images: [ArticleImage(id: 1, path: 'assets/images/artikel (1).png')],
      comments: [],
    ),
    Artikel(
      id: 2,
      title: 'Teknik Mengelola Stres dalam Kehidupan Sehari-hari',
      content: '''
Stres adalah respons alami tubuh terhadap tekanan, namun jika berlangsung lama dapat berdampak buruk pada kesehatan. Berikut teknik mengelola stres:

**Teknik Pernapasan:**
1. Pernapasan 4-7-8: Tarik napas 4 detik, tahan 7 detik, buang napas 8 detik
2. Pernapasan perut: Fokus pada perut yang mengembang saat menarik napas

**Manajemen Waktu:**
• Buat prioritas tugas dengan matriks Eisenhower
• Gunakan teknik Pomodoro (25 menit kerja, 5 menit istirahat)
• Belajar mengatakan "tidak" untuk mengurangi beban

**Aktivitas Fisik:**
• Olahraga ringan 30 menit sehari (jalan kaki, yoga, stretching)
• Aktivitas luar ruangan untuk meningkatkan vitamin D

**Digital Detox:**
• Batasi waktu layar sebelum tidur
• Matikan notifikasi yang tidak penting
• Alokasikan waktu tanpa gadget

**Mindfulness:**
• Meditasi 10 menit sehari
• Latihan kesadaran penuh (mindful eating, mindful walking)
• Journaling untuk mengekspresikan perasaan''',
      category: 'Stres',
      author: 'Budi Santoso, M.Psi',
      createdAt: DateTime(2024, 1, 10),
      images: [ArticleImage(id: 2, path: 'assets/images/artikel (2).png')],
      comments: [],
    ),
    Artikel(
      id: 3,
      title: 'Pentingnya Tidur Berkualitas untuk Kesehatan Mental',
      content: '''
Tidur berkualitas adalah fondasi kesehatan mental yang baik. Berikut manfaat dan tips untuk tidur yang lebih baik:

**Manfaat Tidur Berkualitas:**
1. **Regulasi Emosi**: Tidur cukup membantu mengelola emosi dengan lebih baik
2. **Kognitif Optimal**: Memori, konsentrasi, dan kreativitas meningkat
3. **Stabilisasi Mood**: Mengurangi risiko kecemasan dan depresi
4. **Detoksifikasi Otak**: Sistem glymphatic membersihkan racun saat tidur

**Tips Tidur Berkualitas:**
1. **Jadwal Konsisten**: Tidur dan bangun di waktu yang sama setiap hari
2. **Rutinitas Malam**: Aktivitas relaksasi 1 jam sebelum tidur (baca buku, mandi air hangat)
3. **Lingkungan Tidur**: Ruangan gelap, sejuk, dan tenang
4. **Batasi Kafein**: Hindari kafein setelah jam 2 siang
5. **Matikan Gadget**: Hindari layar 1 jam sebelum tidur
6. **Olahraga Teratur**: Tapi hindari olahraga berat 3 jam sebelum tidur

**Tanda-tanda Gangguan Tidur:**
• Kesulitan tidur lebih dari 30 menit
• Sering terbangun di malam hari
• Bangun terlalu pagi tanpa bisa tidur lagi
• Merasa lelah meski sudah tidur 7-8 jam

Jika mengalami gangguan tidur, konsultasikan dengan profesional kesehatan.''',
      category: 'Tidur',
      author: 'Dr. Anita Rahman',
      createdAt: DateTime(2024, 1, 5),
      images: [ArticleImage(id: 3, path: 'assets/images/artikel (3).png')],
      comments: [],
    ),
    Artikel(
      id: 4,
      title: 'Membangun Resilience: Kekuatan Mental untuk Hadapi Tantangan',
      content: '''
Resilience adalah kemampuan untuk bangkit kembali dari kesulitan dan tumbuh lebih kuat. Berikut cara membangunnya:

**7 Pilar Resilience:**
1. **Self-Awareness**: Kenali emosi dan pola pikir Anda
2. **Self-Regulation**: Kelola emosi dengan sehat
3. **Optimism**: Lihat tantangan sebagai peluang belajar
4. **Mental Agility**: Fleksibilitas berpikir dan beradaptasi
5. **Strengths Focus**: Fokus pada kekuatan bukan kelemahan
6. **Connection**: Jaringan sosial yang mendukung
7. **Purpose**: Tujuan hidup yang bermakna

**Latihan Harian:**
• **Gratitude Journal**: Tulis 3 hal yang disyukuri setiap hari
• **Growth Mindset**: Ganti "Saya gagal" dengan "Saya belajar"
• **Self-Compassion**: Perlakukan diri seperti sahabat terbaik
• **Problem-Solving**: Pecah masalah besar menjadi langkah kecil

**Contoh Resilience dalam Kehidupan:**
1. **Setelah PHK**: Alih-alih menyerah, gunakan waktu untuk mengembangkan skill baru
2. **Hubungan Berakhir**: Lihat sebagai kesempatan untuk pertumbuhan personal
3. **Kegagalan Proyek**: Analisis penyebab dan buat rencana perbaikan

Ingat: Resilience bukan tentang tidak pernah jatuh, tapi tentang bangkit setiap kali jatuh.''',
      category: 'Resilience',
      author: 'Prof. Dr. Rina Hartati',
      createdAt: DateTime(2024, 1, 1),
      images: [ArticleImage(id: 4, path: 'assets/images/artikel (4).png')],
      comments: [],
    ),
    Artikel(
      id: 5,
      title: 'Mengenal Gejala Kecemasan Berlebihan',
      content: '''
Kecemasan berlebihan dapat mengganggu kehidupan sehari-hari. Kenali gejala dan cara mengatasinya.

**Gejala Kecemasan:**
• Jantung berdebar-debar
• Keringat berlebihan
• Gemetar
• Sesak napas
• Rasa takut tanpa alasan jelas
• Sulit berkonsentrasi

**Cara Mengatasi:**
1. Teknik relaksasi
2. Olahraga teratur
3. Batasi kafein
4. Tidur cukup
5. Cari dukungan profesional''',
      category: 'Kecemasan',
      author: 'Dr. Andi Prasetyo',
      createdAt: DateTime(2024, 12, 28),
      images: [ArticleImage(id: 5, path: 'assets/images/artikel (5).png')],
      comments: [],
    ),
    Artikel(
      id: 6,
      title: 'Manfaat Meditasi untuk Kesehatan Mental',
      content: '''
Meditasi terbukti efektif mengurangi stres dan meningkatkan kesehatan mental.

**Manfaat Meditasi:**
• Mengurangi stres dan kecemasan
• Meningkatkan fokus dan konsentrasi
• Meningkatkan kualitas tidur
• Mengembangkan kesadaran diri

**Cara Memulai:**
1. Mulai 5 menit sehari
2. Cari tempat tenang
3. Fokus pada napas
4. Jangan menghakimi diri
5. Konsisten setiap hari''',
      category: 'Meditasi',
      author: 'Yoga Pratama',
      createdAt: DateTime(2024, 12, 25),
      images: [ArticleImage(id: 6, path: 'assets/images/artikel (6).png')],
      comments: [],
    ),
  ];

  static List<Artikel> getArticles() {
    return semuaArtikel;
  }

  static Artikel? getArticleById(int id) {
    try {
      return semuaArtikel.firstWhere((artikel) => artikel.id == id);
    } catch (e) {
      return null;
    }
  }

  static List<Artikel> getArticlesByCategory(String category) {
    if (category == 'Semua') return semuaArtikel;
    return semuaArtikel
        .where((artikel) => artikel.category == category)
        .toList();
  }

  static List<String> getCategories() {
    final categories = semuaArtikel.map((artikel) => artikel.category).toSet();
    return ['Semua', ...categories];
  }
}
