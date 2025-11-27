class Konsultasi {
  final int id;
  final int idPsikolog;
  final int idClient;
  final String tglKonsul;
  final String jamKonsul;
  final String? status;
  final String? metode;
  final String? catatan;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? psikolog;
  final Map<String, dynamic>? klien;

  Konsultasi({
    required this.id,
    required this.idPsikolog,
    required this.idClient,
    required this.tglKonsul,
    required this.jamKonsul,
    this.status,
    this.metode,
    this.catatan,
    this.createdAt,
    this.updatedAt,
    this.psikolog,
    this.klien, required String namaPsikolog,
  });

  factory Konsultasi.fromJson(Map<String, dynamic> json) {
    return Konsultasi(
      id: json['id'] ?? 0,
      idPsikolog: json['id_psikolog'] ?? 0,
      idClient: json['id_client'] ?? 0,
      tglKonsul: json['tgl_konsul'] ?? '',
      jamKonsul: json['jam_konsul'] ?? '',
      status: json['status'],
      metode: json['metode'],
      catatan: json['catatan'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
      psikolog: json['psikolog'] is Map ? json['psikolog'] : null,
      klien: json['klien'] is Map ? json['klien'] : null, namaPsikolog: '',
    );
  }

  get namaPsikolog => null;

  Map<String, dynamic> toJson() {
    return {
      'id_psikolog': idPsikolog,
      'tgl_konsul': tglKonsul,
      'jam_konsul': jamKonsul,
      if (status != null) 'status': status,
      if (metode != null) 'metode': metode,
      if (catatan != null) 'catatan': catatan,
    };
  }
}