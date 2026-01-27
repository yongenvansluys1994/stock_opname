class Bahan {
  final int id;
  final String nama;
  final String satuan;
  final int stokAwal;
  final int stokAkhir;
  final int batasHarian;
  final int stokOutHariIni;
  final int jedaHari; // Jeda minimum pengambilan (dalam hari)
  final String? tanggalPengambilanTerakhir; // Tanggal terakhir kali diambil

  Bahan({
    required this.id,
    required this.nama,
    required this.satuan,
    required this.stokAwal,
    required this.stokAkhir,
    required this.batasHarian,
    required this.stokOutHariIni,
    required this.jedaHari,
    this.tanggalPengambilanTerakhir,
  });

  factory Bahan.fromJson(Map<String, dynamic> json) => Bahan(
    id: _parseInt(json['id']),
    nama: json['nama'] ?? '',
    satuan: json['satuan'] ?? '',
    stokAwal: _parseInt(json['stok_awal']),
    stokAkhir: _parseInt(json['stok_akhir']),
    batasHarian: _parseInt(json['batas_harian']),
    stokOutHariIni: _parseInt(json['stok_out_hari_ini']),
    jedaHari: _parseInt(json['jeda_hari']),
    tanggalPengambilanTerakhir: json['tanggal_pengambilan_terakhir'] as String?,
  );

  // Helper method to safely parse int from dynamic (handles both int and String)
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is double) return value.toInt();
    return 0;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'nama': nama,
    'satuan': satuan,
    'stok_awal': stokAwal,
    'stok_akhir': stokAkhir,
    'batas_harian': batasHarian,
    'stok_out_hari_ini': stokOutHariIni,
    'jeda_hari': jedaHari,
  };

  // Cek apakah bahan sudah punya riwayat transaksi
  // Jika stokAwal != stokAkhir, berarti sudah ada transaksi masuk/keluar
  bool get hasHistory => stokAwal != stokAkhir;

  // Cek apakah masih dalam masa jeda pengambilan
  // Returns null jika:
  // - jedaHari = 0, ATAU
  // - belum ada pengambilan, ATAU
  // - batas harian belum habis (masih bisa ambil hari ini)
  // Returns Map dengan info jeda jika batas harian HABIS dan masih dalam masa jeda
  Map<String, dynamic>? getCekJeda() {
    if (jedaHari <= 0) return null;
    if (tanggalPengambilanTerakhir == null) return null;

    try {
      final terakhir = DateTime.parse(tanggalPengambilanTerakhir!);
      final hariIni = DateTime.now();

      // Hitung selisih hari (abaikan jam, hitung beda tanggal saja)
      final terakhirDate = DateTime(terakhir.year, terakhir.month, terakhir.day);
      final hariIniDate = DateTime(hariIni.year, hariIni.month, hariIni.day);
      final selisihHari = hariIniDate.difference(terakhirDate).inDays;

      // Jeda HANYA berlaku jika batas harian sudah HABIS
      // Cek apakah batas harian sudah habis (stokOutHariIni >= batasHarian)
      if (stokOutHariIni >= batasHarian) {
        // Batas harian habis, cek apakah masih dalam jeda
        if (selisihHari < jedaHari) {
          final hariTersisa = jedaHari - selisihHari;
          return {
            'masihJeda': true,
            'selisihHari': selisihHari,
            'hariTersisa': hariTersisa,
            'tanggalTerakhir': terakhirDate,
            'batasHarianHabis': true,
          };
        }
      }

      // Jika batas harian belum habis, tidak perlu enforce jeda
      return null;
    } catch (e) {
      print('Error parsing tanggal: $e');
    }

    return null;
  }
}
