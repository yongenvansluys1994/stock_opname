import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:stock_opname/app/modules/stok_opname/models/laporan_model.dart';
import 'package:intl/intl.dart';

class ExcelExportService {
  static String formatTanggalIndonesia(String tanggal) {
    try {
      // Parse tanggal dari format YYYY-MM-DD
      final date = DateFormat('yyyy-MM-dd').parse(tanggal);

      // Nama hari dalam bahasa Indonesia
      final hariList = [
        'Senin',
        'Selasa',
        'Rabu',
        'Kamis',
        'Jumat',
        'Sabtu',
        'Minggu',
      ];
      final hari = hariList[date.weekday - 1];

      // Nama bulan dalam bahasa Indonesia
      final bulanList = [
        'Januari',
        'Februari',
        'Maret',
        'April',
        'Mei',
        'Juni',
        'Juli',
        'Agustus',
        'September',
        'Oktober',
        'November',
        'Desember',
      ];
      final bulan = bulanList[date.month - 1];

      return '$hari, ${date.day} $bulan ${date.year}';
    } catch (e) {
      return tanggal;
    }
  }

  static Future<void> exportLaporanToExcel(
    String tanggal,
    LaporanSummary summary,
    List<LaporanItem> items,
  ) async {
    try {
      // Create Excel
      final excel = Excel.createExcel();
      final sheet = excel['Laporan Stok'];

      // Remove default sheet
      excel.delete('Sheet1');

      // Style for header
      final headerStyle = CellStyle(
        bold: true,
        fontSize: 12,
        horizontalAlign: HorizontalAlign.Center,
        verticalAlign: VerticalAlign.Center,
        backgroundColorHex: ExcelColor.fromHexString('FF4A90E2'),
        fontColorHex: ExcelColor.fromHexString('FFFFFFFF'),
      );

      // Style for summary
      final summaryStyle = CellStyle(
        bold: true,
        fontSize: 11,
        backgroundColorHex: ExcelColor.fromHexString('FFE8F4F8'),
      );

      // Title
      sheet.merge(CellIndex.indexByString('A1'), CellIndex.indexByString('F1'));
      var titleCell = sheet.cell(CellIndex.indexByString('A1'));
      titleCell.value = TextCellValue('LAPORAN STOK OPNAME');
      titleCell.cellStyle = CellStyle(
        bold: true,
        fontSize: 14,
        horizontalAlign: HorizontalAlign.Center,
        verticalAlign: VerticalAlign.Center,
      );

      // Date
      final formattedDate = formatTanggalIndonesia(tanggal);
      sheet.merge(CellIndex.indexByString('A2'), CellIndex.indexByString('F2'));
      var dateCell = sheet.cell(CellIndex.indexByString('A2'));
      dateCell.value = TextCellValue('Tanggal: $formattedDate');
      dateCell.cellStyle = CellStyle(
        fontSize: 11,
        horizontalAlign: HorizontalAlign.Center,
      );

      // Summary
      sheet.cell(CellIndex.indexByString('A4')).value = TextCellValue(
        'Total Bahan:',
      );
      sheet.cell(CellIndex.indexByString('B4')).value = IntCellValue(
        summary.totalBahan,
      );
      sheet.cell(CellIndex.indexByString('A4')).cellStyle = summaryStyle;

      sheet.cell(CellIndex.indexByString('D4')).value = TextCellValue(
        'Total Masuk:',
      );
      sheet.cell(CellIndex.indexByString('E4')).value = IntCellValue(
        summary.totalMasuk,
      );
      sheet.cell(CellIndex.indexByString('D4')).cellStyle = summaryStyle;

      sheet.cell(CellIndex.indexByString('A5')).value = TextCellValue(
        'Total Keluar:',
      );
      sheet.cell(CellIndex.indexByString('B5')).value = IntCellValue(
        summary.totalKeluar,
      );
      sheet.cell(CellIndex.indexByString('A5')).cellStyle = summaryStyle;

      // Table Headers
      final headers = [
        'No',
        'Nama Bahan',
        'Stok Awal',
        'Masuk',
        'Keluar',
        'Stok Akhir',
      ];
      for (var i = 0; i < headers.length; i++) {
        var cell = sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 6),
        );
        cell.value = TextCellValue(headers[i]);
        cell.cellStyle = headerStyle;
      }

      // Data Rows
      for (var i = 0; i < items.length; i++) {
        final item = items[i];
        final rowIndex = 7 + i;

        sheet
            .cell(
              CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex),
            )
            .value = IntCellValue(
          i + 1,
        );
        sheet
            .cell(
              CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex),
            )
            .value = TextCellValue(
          item.nama,
        );
        sheet
            .cell(
              CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: rowIndex),
            )
            .value = IntCellValue(
          item.stokAwalHari,
        );
        sheet
            .cell(
              CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: rowIndex),
            )
            .value = IntCellValue(
          item.masuk,
        );
        sheet
            .cell(
              CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: rowIndex),
            )
            .value = IntCellValue(
          item.keluar,
        );
        sheet
            .cell(
              CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: rowIndex),
            )
            .value = IntCellValue(
          item.stokAkhir,
        );
      }

      // Set column widths
      sheet.setColumnWidth(0, 8); // No
      sheet.setColumnWidth(1, 25); // Nama Bahan
      sheet.setColumnWidth(2, 15); // Stok Awal
      sheet.setColumnWidth(3, 12); // Masuk
      sheet.setColumnWidth(4, 12); // Keluar
      sheet.setColumnWidth(5, 15); // Stok Akhir

      // Save to file
      final directory = await getTemporaryDirectory();
      final filePath = '${directory.path}/Laporan_Stok_$tanggal.xlsx';
      final file = File(filePath);
      await file.writeAsBytes(excel.encode()!);

      // Share file
      await Share.shareXFiles(
        [XFile(filePath)],
        subject: 'Laporan Stok $tanggal',
        text: 'Laporan Stok Opname tanggal $tanggal',
      );
    } catch (e, stackTrace) {
      print('=== EXCEL EXPORT ERROR ===');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      rethrow;
    }
  }
}
