// models/jurusan.dart
class Jurusan {
  final int id;
  final String namaJurusan;
  final String? deskripsi;

  Jurusan({
    required this.id,
    required this.namaJurusan,
    this.deskripsi,
  });

  factory Jurusan.fromJson(Map<String, dynamic> json) {
    return Jurusan(
      id: int.tryParse(json['id'].toString()) ?? 0,
      namaJurusan: json['nama_jurusan'] ?? '',
      deskripsi: json['deskripsi'],
    );
  }
}
