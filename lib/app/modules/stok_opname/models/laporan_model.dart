class LaporanItem {
  final int id;
  final String nama;
  final String satuan;
  final int stokAwalHari;
  final int masuk;
  final int keluar;
  final int stokAkhir;

  LaporanItem({
    required this.id,
    required this.nama,
    required this.satuan,
    required this.stokAwalHari,
    required this.masuk,
    required this.keluar,
    required this.stokAkhir,
  });

  factory LaporanItem.fromJson(Map<String, dynamic> json) => LaporanItem(
        id: json['id'],
        nama: json['nama'],
        satuan: json['satuan'],
        stokAwalHari: json['stok_awal_hari'],
        masuk: json['masuk'],
        keluar: json['keluar'],
        stokAkhir: json['stok_akhir'],
      );
}

class LaporanResponse {
  final bool success;
  final String tanggal;
  final LaporanSummary summary;
  final List<LaporanItem> data;

  LaporanResponse({
    required this.success,
    required this.tanggal,
    required this.summary,
    required this.data,
  });

  factory LaporanResponse.fromJson(Map<String, dynamic> json) => LaporanResponse(
        success: json['success'],
        tanggal: json['tanggal'],
        summary: LaporanSummary.fromJson(json['summary']),
        data: (json['data'] as List)
            .map((e) => LaporanItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class LaporanSummary {
  final int totalBahan;
  final int totalMasuk;
  final int totalKeluar;

  LaporanSummary({
    required this.totalBahan,
    required this.totalMasuk,
    required this.totalKeluar,
  });

  factory LaporanSummary.fromJson(Map<String, dynamic> json) => LaporanSummary(
        totalBahan: json['total_bahan'],
        totalMasuk: json['total_masuk'],
        totalKeluar: json['total_keluar'],
      );
}
