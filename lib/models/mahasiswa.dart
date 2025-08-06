import 'jurusan.dart';
import 'prodi.dart';

class Mahasiswa {
  final int id;
  final int userId;
  final String nama;
  final String nim;
  final DateTime? tanggalLahir;
  final String alamat;
  final int jurusanId;
  final int prodiId;
  final String? foto;
  final String status;
  final Jurusan? jurusan;
  final Prodi? prodi;

  Mahasiswa({
    required this.id,
    required this.userId,
    required this.nama,
    required this.nim,
    required this.tanggalLahir,
    required this.alamat,
    required this.jurusanId,
    required this.prodiId,
    this.foto,
    required this.status,
    this.jurusan,
    this.prodi,
  });

  factory Mahasiswa.fromJson(Map<String, dynamic> json) {
    return Mahasiswa(
      id: int.tryParse(json['id'].toString()) ?? 0,
      userId: int.tryParse(json['user_id'].toString()) ?? 0,
      nama: json['nama'] ?? '',
      nim: json['nim'] ?? '',
      tanggalLahir: _parseTanggal(json['tanggal_lahir']),
      alamat: json['alamat'] ?? '',
      jurusanId: int.tryParse(json['jurusan_id'].toString()) ?? 0,
      prodiId: int.tryParse(json['prodi_id'].toString()) ?? 0,
      foto: json['foto'],
      status: json['status'] ?? 'pending',
      jurusan:
          json['jurusan'] != null ? Jurusan.fromJson(json['jurusan']) : null,
      prodi: json['prodi'] != null ? Prodi.fromJson(json['prodi']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    final map = {
      'id': id,
      'user_id': userId,
      'nama': nama,
      'nim': nim,
      'tanggal_lahir': tanggalLahir?.toIso8601String(),
      'alamat': alamat,
      'jurusan_id': jurusanId,
      'prodi_id': prodiId,
      'status': status,
    };

    if (foto != null) {
      map['foto'] = foto;
    }

    return map;
  }

  String get fotoUrl {
    if (foto == null || foto!.isEmpty) {
      return 'https://via.placeholder.com/150';
    }
    return 'https://your-api-domain.com/storage/$foto';
  }

  Mahasiswa copyWith({
    int? id,
    int? userId,
    String? nama,
    String? nim,
    DateTime? tanggalLahir,
    String? alamat,
    int? jurusanId,
    int? prodiId,
    String? foto,
    String? status,
    Jurusan? jurusan,
    Prodi? prodi,
  }) {
    return Mahasiswa(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      nama: nama ?? this.nama,
      nim: nim ?? this.nim,
      tanggalLahir: tanggalLahir ?? this.tanggalLahir,
      alamat: alamat ?? this.alamat,
      jurusanId: jurusanId ?? this.jurusanId,
      prodiId: prodiId ?? this.prodiId,
      foto: foto ?? this.foto,
      status: status ?? this.status,
      jurusan: jurusan ?? this.jurusan,
      prodi: prodi ?? this.prodi,
    );
  }

  static DateTime? _parseTanggal(dynamic value) {
    if (value == null || value.toString().isEmpty) return null;
    try {
      return DateTime.parse(value.toString());
    } catch (_) {
      return null;
    }
  }
}
