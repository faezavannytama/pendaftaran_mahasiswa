// models/prodi.dart
class Prodi {
  final int id;
  final int jurusanId;
  final String namaProdi;
  final String? deskripsi;

  Prodi({
    required this.id,
    required this.jurusanId,
    required this.namaProdi,
    this.deskripsi,
  });

  factory Prodi.fromJson(Map<String, dynamic> json) {
    return Prodi(
      id: int.tryParse(json['id'].toString()) ?? 0,
      jurusanId: int.tryParse(json['jurusan_id'].toString()) ?? 0,
      namaProdi: json['nama_prodi'] ?? '',
      deskripsi: json['deskripsi'],
    );
  }
}
