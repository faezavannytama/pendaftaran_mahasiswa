class Dashboard {
  final int totalMahasiswa;
  final int totalJurusan;
  final int sudahVerifikasi;
  final int belumVerifikasi;

  Dashboard({
    required this.totalMahasiswa,
    required this.totalJurusan,
    required this.sudahVerifikasi,
    required this.belumVerifikasi,
  });

  factory Dashboard.fromJson(Map<String, dynamic> json) {
    return Dashboard(
      totalMahasiswa: json['total_mahasiswa'],
      totalJurusan: json['total_jurusan'],
      sudahVerifikasi: json['sudah_verifikasi'],
      belumVerifikasi: json['belum_verifikasi'],
    );
  }
}
