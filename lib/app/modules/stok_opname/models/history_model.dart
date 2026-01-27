class HistoryItem {
  final int id;
  final int bahanId;
  final String bahanNama;
  final String satuan;
  final String jenis; // 'in' or 'out'
  final int jumlah;
  final String keterangan;
  final String userName;
  final String tanggal;
  final String createdAt;

  HistoryItem({
    required this.id,
    required this.bahanId,
    required this.bahanNama,
    required this.satuan,
    required this.jenis,
    required this.jumlah,
    required this.keterangan,
    required this.userName,
    required this.tanggal,
    required this.createdAt,
  });

  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    // Helper untuk parsing int yang bisa String atau int
    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      if (value is double) return value.toInt();
      return 0;
    }

    return HistoryItem(
      id: parseInt(json['id']),
      bahanId: parseInt(json['bahan_id']),
      bahanNama: json['bahan_nama']?.toString() ?? '',
      satuan: json['satuan']?.toString() ?? '',
      jenis: json['jenis']?.toString() ?? '',
      jumlah: parseInt(json['jumlah']),
      keterangan: json['keterangan']?.toString() ?? '',
      userName: json['user_name']?.toString() ?? '',
      tanggal: json['tanggal']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}

class HistorySummary {
  final int totalTransaksi;
  final int totalMasuk;
  final int totalKeluar;

  HistorySummary({
    required this.totalTransaksi,
    required this.totalMasuk,
    required this.totalKeluar,
  });

  factory HistorySummary.fromJson(Map<String, dynamic> json) {
    // Helper untuk parsing int yang bisa String atau int
    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      if (value is double) return value.toInt();
      return 0;
    }

    return HistorySummary(
      totalTransaksi: parseInt(json['total_transaksi']),
      totalMasuk: parseInt(json['total_masuk']),
      totalKeluar: parseInt(json['total_keluar']),
    );
  }
}

class HistoryResponse {
  final bool success;
  final String tanggal;
  final HistorySummary summary;
  final List<HistoryItem> data;

  HistoryResponse({
    required this.success,
    required this.tanggal,
    required this.summary,
    required this.data,
  });

  factory HistoryResponse.fromJson(Map<String, dynamic> json) {
    try {
      print('=== PARSING HistoryResponse ===');
      print('JSON keys: ${json.keys}');
      print('success: ${json['success']}');

      final dataJson = json['data'] as Map<String, dynamic>;
      print('dataJson keys: ${dataJson.keys}');
      print('tanggal: ${dataJson['tanggal']}');
      print('summary: ${dataJson['summary']}');
      print('data type: ${dataJson['data'].runtimeType}');
      print('data length: ${(dataJson['data'] as List).length}');

      return HistoryResponse(
        success: json['success'] as bool,
        tanggal: dataJson['tanggal']?.toString() ?? '',
        summary: HistorySummary.fromJson(
          dataJson['summary'] as Map<String, dynamic>,
        ),
        data: (dataJson['data'] as List).map((item) {
          try {
            return HistoryItem.fromJson(item as Map<String, dynamic>);
          } catch (e) {
            print('❌ Error parsing history item: $e');
            print('Item data: $item');
            rethrow;
          }
        }).toList(),
      );
    } catch (e, stack) {
      print('❌ Error in HistoryResponse.fromJson: $e');
      print('Stack: $stack');
      print('JSON: $json');
      rethrow;
    }
  }
}
