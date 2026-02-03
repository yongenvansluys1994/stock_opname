import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get_storage/get_storage.dart';
import 'package:stock_opname/app/modules/stok_opname/models/bahan_model.dart';
import 'package:stock_opname/app/modules/stok_opname/models/laporan_model.dart';
import 'package:stock_opname/app/modules/stok_opname/models/history_model.dart';
import 'package:stock_opname/app/modules/stok_opname/models/user_model.dart';

class ApiService {
  // Laravel API Base URL
  // Use https://stokopname.yb-backend.my.id/api for Android Emulator
  // Use http://localhost:8000/api for iOS Simulator or physical device on same network
  // Use https://your-domain.com/api for production
  static String baseUrl = 'https://stokopname.yb-backend.my.id/api';

  static Future<List<Bahan>> getBahan({int? tokoId}) async {
    // Get toko_id from storage if not provided
    if (tokoId == null) {
      try {
        final storage = GetStorage();
        final user = storage.read('saved_user');
        print('DEBUG saved_user: $user');
        if (user != null && user is Map) {
          print('DEBUG user[toko_id] = ${user['toko_id']}');
          tokoId = user['toko_id'];
        }
      } catch (e) {
        print('Error getting toko_id: $e');
      }
    }

    if (tokoId == null) {
      print('❌ toko_id not found, cannot fetch bahan');
      return [];
    }

    final uri = Uri.parse('$baseUrl/bahan?toko_id=$tokoId');
    try {
      print('📡 Fetching bahan from: $uri');
      final res = await http
          .get(uri)
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw Exception('Request timeout - pastikan Internet tersedia.');
            },
          );

      print('📥 Response status: ${res.statusCode}');
      print('📥 Response body: ${res.body}');

      if (res.statusCode == 200) {
        final List<dynamic> data = jsonDecode(res.body);
        print('✅ Fetched ${data.length} bahan for toko $tokoId');
        return data
            .map((e) => Bahan.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        print('❌ Server error: ${res.statusCode}');
        print('Response: ${res.body}');
        return [];
      }
    } catch (e, stackTrace) {
      print('❌ Error fetching bahan: $e');
      print('Stack trace: $stackTrace');
      rethrow; // Rethrow untuk di-catch di controller
    }
  }

  static Future<bool> tambahStok(
    int bahanId,
    int jumlah,
    String? keterangan,
    String? userName,
  ) async {
    final uri = Uri.parse('$baseUrl/stok/in');
    try {
      // Get local date from device (format: YYYY-MM-DD)
      final now = DateTime.now();
      final tanggalLokal =
          '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      print('=== TAMBAH STOK REQUEST ===');
      print('URL: $uri');
      print('Tanggal lokal: $tanggalLokal');

      final body = {
        'bahan_id': bahanId,
        'jumlah': jumlah,
        'keterangan': keterangan,
        'user_name': userName,
        'tanggal': tanggalLokal,
      };
      print('Body: ${jsonEncode(body)}');

      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              throw Exception(
                'Waktu permintaan habis. Periksa koneksi internet Anda.',
              );
            },
          );

      print('Response status: ${res.statusCode}');
      print('Response body: ${res.body}');

      return res.statusCode == 200;
    } catch (e) {
      print('❌ Error tambah stok: $e');
      rethrow; // Throw error untuk ditangkap controller
    }
  }

  static Future<Map<String, dynamic>> ambilBahan(
    int bahanId,
    int jumlah,
    String? userName,
    String? keterangan,
  ) async {
    final uri = Uri.parse('$baseUrl/stok/out');
    try {
      // Get local date from device (format: YYYY-MM-DD)
      final now = DateTime.now();
      final tanggalLokal =
          '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      final body = {
        'bahan_id': bahanId,
        'jumlah': jumlah,
        'user_name': userName,
        'keterangan': keterangan,
        'tanggal': tanggalLokal,
      };
      print('=== AMBIL BAHAN REQUEST ===');
      print('URL: $uri');
      print('Body: ${jsonEncode(body)}');

      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(
            const Duration(seconds: 50),
            onTimeout: () {
              throw Exception(
                'Koneksi timeout (50 detik). Internet Anda terlalu lambat atau tidak stabil. Silakan coba lagi saat koneksi lebih baik.',
              );
            },
          );

      print('Response status: ${res.statusCode}');
      print('Response body: ${res.body}');

      if (res.statusCode == 200) {
        return {'success': true};
      } else {
        // Parse error response from backend
        try {
          final errorData = jsonDecode(res.body);
          final errorMessage = errorData['message'] ?? 'Server error (HTTP ${res.statusCode})';
          return {
            'success': false,
            'message': errorMessage
          };
        } catch (_) {
          return {
            'success': false,
            'message': 'Server error (HTTP ${res.statusCode}): ${res.body}'
          };
        }
      }
    } catch (e) {
      print('❌ Error ambil bahan: $e');

      // Berikan pesan error yang lebih jelas
      String errorMsg = e.toString();

      // Deteksi jenis error dan berikan pesan user-friendly
      if (errorMsg.contains('SocketException') || errorMsg.contains('Failed host lookup')) {
        errorMsg = 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.';
      } else if (errorMsg.contains('HandshakeException') || errorMsg.contains('CERTIFICATE_VERIFY_FAILED')) {
        errorMsg = 'Masalah keamanan koneksi SSL. Hubungi administrator jika masalah berlanjut.';
      } else if (errorMsg.contains('NetworkInterface') || errorMsg.contains('no address')) {
        errorMsg = 'Tidak ada koneksi internet. Pastikan WiFi/Data aktif.';
      } else if (errorMsg.contains('timeout') || errorMsg.contains('TimeoutException')) {
        errorMsg = 'Koneksi timeout. Internet terlalu lambat. Silakan coba lagi.';
      }

      return {
        'success': false,
        'message': errorMsg
      };
    }
  }

  static Future<bool> addBahan({
    required String nama,
    required String satuan,
    required int stokAwal,
    required int batasHarian,
    int jedaHari = 0,
  }) async {
    // Get toko_id from storage
    int? tokoId;
    try {
      final storage = GetStorage();
      final user = storage.read('saved_user');
      if (user != null && user is Map) {
        tokoId = user['toko_id'];
      }
    } catch (e) {
      print('Error getting toko_id for addBahan: $e');
    }

    if (tokoId == null) {
      print('❌ toko_id not found, cannot add bahan');
      return false;
    }

    final uri = Uri.parse('$baseUrl/bahan');
    try {
      print('Adding bahan for toko_id: $tokoId');
      final res = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'toko_id': tokoId,
          'nama': nama,
          'satuan': satuan,
          'stok_awal': stokAwal,
          'batas_harian': batasHarian,
          'jeda_hari': jedaHari,
        }),
      );
      print('Add bahan response: ${res.statusCode}');
      if (res.statusCode != 201 && res.statusCode != 200) {
        print('Add bahan error: ${res.body}');
      }
      return res.statusCode == 201 || res.statusCode == 200;
    } catch (e) {
      print('Add bahan exception: $e');
      return false;
    }
  }

  static Future<LaporanResponse?> getLaporan(
    String tanggal, {
    int? tokoId,
  }) async {
    // Get toko_id from storage if not provided
    if (tokoId == null) {
      try {
        final storage = GetStorage();
        final user = storage.read('saved_user');
        if (user != null && user is Map) {
          tokoId = user['toko_id'];
        }
      } catch (e) {
        print('Error getting toko_id for laporan: $e');
      }
    }

    if (tokoId == null) {
      print('❌ toko_id not found, cannot fetch laporan');
      return null;
    }

    final uri = Uri.parse('$baseUrl/laporan?tanggal=$tanggal&toko_id=$tokoId');
    try {
      print('Fetching laporan for tanggal: $tanggal, toko_id: $tokoId');
      final res = await http.get(uri);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        print('✅ Fetched laporan for toko $tokoId');
        return LaporanResponse.fromJson(data);
      }
    } catch (e) {
      print('Error fetching laporan: $e');
    }
    return null;
  }

  static Future<bool> editBahan({
    required int id,
    required String nama,
    required String satuan,
    int? stokAwal, // Nullable - hanya dikirim jika ada perubahan stok awal
    required int batasHarian,
    int jedaHari = 0,
  }) async {
    final uri = Uri.parse('$baseUrl/bahan/$id');
    try {
      print('🔄 Editing bahan ID: $id');
      print(
        '📦 Data: nama=$nama, satuan=$satuan, stokAwal=$stokAwal, batasHarian=$batasHarian, jedaHari=$jedaHari',
      );

      // Build request body - HANYA kirim stok_awal jika tidak null
      final Map<String, dynamic> body = {
        'nama': nama,
        'satuan': satuan,
        'batas_harian': batasHarian,
        'jeda_hari': jedaHari,
      };

      // HANYA kirim stok_awal jika ada perubahan (tidak null)
      if (stokAwal != null) {
        body['stok_awal'] = stokAwal;
      }

      final res = await http.put(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      print('📥 Edit response status: ${res.statusCode}');
      print('📥 Edit response body: ${res.body}');

      if (res.statusCode != 200) {
        print('❌ Edit failed with status ${res.statusCode}');
        print('❌ Error response: ${res.body}');
      }

      return res.statusCode == 200;
    } catch (e) {
      print('❌ Edit bahan exception: $e');
      return false;
    }
  }

  static Future<bool> deleteBahan(int id) async {
    final uri = Uri.parse('$baseUrl/bahan/$id');
    try {
      final res = await http.delete(
        uri,
        headers: {'Content-Type': 'application/json'},
      );
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  static Future<HistoryResponse?> getHistory(
    String tanggal, {
    int? tokoId,
  }) async {
    // Get toko_id from storage if not provided
    if (tokoId == null) {
      try {
        final storage = GetStorage();
        final user = storage.read('saved_user');
        print('=== GET HISTORY - USER DATA CHECK ===');
        print('User data type: ${user.runtimeType}');
        print('User data: $user');

        if (user != null && user is Map) {
          // Try to get toko_id from multiple possible locations
          tokoId = user['toko_id'];
          print('toko_id from user[toko_id]: $tokoId');

          // If toko_id is null, try from toko object
          if (tokoId == null && user['toko'] != null) {
            final toko = user['toko'];
            if (toko is Map) {
              tokoId = toko['id'];
              print('toko_id from user[toko][id]: $tokoId');
            }
          }

          print('Final toko_id: $tokoId');
        } else {
          print('❌ User data is null or not a Map');
        }
      } catch (e) {
        print('❌ Error getting toko_id for history: $e');
      }
    }

    if (tokoId == null) {
      print('❌ toko_id not found, cannot fetch history');
      print('💡 Hint: User mungkin belum login atau data user tidak lengkap');
      return null;
    }

    final uri = Uri.parse('$baseUrl/history?tanggal=$tanggal&toko_id=$tokoId');
    try {
      print('=== GET HISTORY REQUEST ===');
      print('📡 URL: $uri');
      print('📅 Tanggal: $tanggal');
      print('🏪 TokoId: $tokoId');

      final res = await http
          .get(uri)
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw Exception('Request timeout fetching history');
            },
          );

      print('📥 Response status: ${res.statusCode}');
      print('📥 Response body length: ${res.body.length} characters');

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        print('✅ JSON decoded successfully');
        print('Root keys: ${data.keys}');
        print('Success: ${data['success']}');

        if (data['data'] != null) {
          final innerData = data['data'];
          print('Inner data keys: ${innerData.keys}');
          print('Tanggal: ${innerData['tanggal']}');
          print('Summary: ${innerData['summary']}');

          if (innerData['data'] != null) {
            final historyList = innerData['data'];
            print('History list type: ${historyList.runtimeType}');
            print('History list length: ${historyList.length}');

            if (historyList.length > 0) {
              print('First item: ${historyList[0]}');
            }
          } else {
            print('⚠️ innerData[data] is null');
          }
        } else {
          print('⚠️ data[data] is null');
        }

        try {
          final historyResponse = HistoryResponse.fromJson(data);
          print('✅ Parsed ${historyResponse.data.length} history items');
          print(
            'Summary: ${historyResponse.summary.totalTransaksi} transaksi, ${historyResponse.summary.totalMasuk} masuk, ${historyResponse.summary.totalKeluar} keluar',
          );

          return historyResponse;
        } catch (parseError, parseStack) {
          print('❌ Error parsing HistoryResponse: $parseError');
          print('Parse stack: $parseStack');
          return null;
        }
      } else {
        print('❌ Server returned status: ${res.statusCode}');
      }
    } catch (e, stackTrace) {
      print('❌ Error get history: $e');
      print('Stack trace: $stackTrace');
    }
    return null;
  }

  /// Delete history item (only for owner)
  static Future<bool> deleteHistory(int historyId) async {
    final uri = Uri.parse('$baseUrl/history/$historyId');
    try {
      print('=== DELETE HISTORY REQUEST ===');
      print('URL: $uri');
      print('History ID: $historyId');

      final res = await http
          .delete(uri)
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              throw Exception('Request timeout - failed to delete history');
            },
          );

      print('📥 Delete history response status: ${res.statusCode}');
      print('📥 Delete history response body: ${res.body}');

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data is Map && data['success'] == true) {
          print('✅ History deleted successfully');
          return true;
        } else {
          print('❌ Delete failed: ${data['message'] ?? 'Unknown error'}');
          return false;
        }
      } else {
        print('❌ Server error: ${res.statusCode}');
        return false;
      }
    } catch (e, st) {
      print('❌ Error deleting history: $e');
      print('Stack trace: $st');
      return false;
    }
  }

  /// Get single toko by id
  static Future<Map<String, dynamic>?> getTokoById(int id) async {
    final uri = Uri.parse('$baseUrl/toko/$id');
    try {
      print('📡 Fetching toko by id: $uri');
      final res = await http
          .get(uri)
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw Exception('Request timeout - failed to get toko');
            },
          );

      print('📥 Toko response status: ${res.statusCode}');
      print('📥 Toko response body: ${res.body}');

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data is Map && data['success'] == true && data['data'] != null) {
          return Map<String, dynamic>.from(data['data']);
        }
      }
    } catch (e, st) {
      print('❌ Error fetching toko by id: $e');
      print(st);
    }
    return null;
  }

  // ==================== AUTHENTICATION ====================

  static Future<Map<String, dynamic>> register({
    required String username,
    required String password,
    required String nama,
    required String namaToko,
    String? alamatToko,
    String? teleponToko,
  }) async {
    final uri = Uri.parse('$baseUrl/register');
    try {
      print('=== REGISTER REQUEST ===');
      print('URL: $uri');
      print('Username: $username');
      print('Nama Toko: $namaToko');

      final bodyData = {
        'username': username,
        'password': password,
        'nama': nama,
        'nama_toko': namaToko,
        if (alamatToko != null && alamatToko.isNotEmpty)
          'alamat_toko': alamatToko,
        if (teleponToko != null && teleponToko.isNotEmpty)
          'telepon_toko': teleponToko,
      };

      print('Body: ${jsonEncode(bodyData)}');

      final res = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(bodyData),
      );

      print('Response status: ${res.statusCode}');
      print('Response body: ${res.body}');

      if (res.statusCode == 201 || res.statusCode == 200) {
        try {
          final decoded = jsonDecode(res.body);
          if (decoded is Map<String, dynamic>) {
            return decoded;
          }
          return {'success': false, 'message': decoded.toString()};
        } catch (e) {
          return {'success': false, 'message': res.body};
        }
      } else {
        // Non-200/201 status
        try {
          final decoded = jsonDecode(res.body);
          if (decoded is Map && decoded['message'] != null) {
            return {'success': false, 'message': decoded['message']};
          }
        } catch (_) {}

        return {
          'success': false,
          'message': res.body.isNotEmpty ? res.body : 'HTTP ${res.statusCode}',
        };
      }
    } catch (e) {
      print('Error register: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    final uri = Uri.parse('$baseUrl/login');
    try {
      print('=== LOGIN REQUEST ===');
      print('URL: $uri');
      print('Username: $username');

      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'username': username, 'password': password}),
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw Exception(
                'Connection timeout - Server tidak merespons dalam 30 detik',
              );
            },
          );

      print('Response status: ${res.statusCode}');
      print('Response body: ${res.body}');

      if (res.statusCode == 200) {
        try {
          final decoded = jsonDecode(res.body);

          // If response is Map, return it
          if (decoded is Map<String, dynamic>) {
            return decoded;
          }

          // If response is plain string/other, wrap it
          return {'success': false, 'message': decoded.toString()};
        } catch (e) {
          // If not valid JSON, treat as plain text error message
          return {'success': false, 'message': res.body};
        }
      } else {
        // Non-200 status
        try {
          final decoded = jsonDecode(res.body);
          if (decoded is Map && decoded['message'] != null) {
            return {'success': false, 'message': decoded['message']};
          }
        } catch (_) {}

        return {
          'success': false,
          'message': res.body.isNotEmpty ? res.body : 'HTTP ${res.statusCode}',
        };
      }
    } catch (e) {
      print('❌ LOGIN ERROR: $e');

      // Provide user-friendly error messages
      String errorMessage = 'Gagal login';
      if (e.toString().contains('SocketException') ||
          e.toString().contains('failed host lookup')) {
        errorMessage =
            'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.';
      } else if (e.toString().contains('TimeoutException')) {
        errorMessage = 'Koneksi timeout. Server tidak merespons.';
      } else if (e.toString().contains('HandshakeException') ||
          e.toString().contains('CERTIFICATE_VERIFY_FAILED')) {
        errorMessage = 'Masalah keamanan SSL. Hubungi administrator.';
      } else {
        errorMessage = 'Terjadi kesalahan: ${e.toString()}';
      }

      return {'success': false, 'message': errorMessage};
    }
  }

  // ==================== USER MANAGEMENT ====================

  static Future<List<User>> getUsers(int tokoId) async {
    final uri = Uri.parse('$baseUrl/users?toko_id=$tokoId');
    try {
      print('=== GET USERS REQUEST ===');
      print('URL: $uri');
      print('TokoId: $tokoId');

      final res = await http.get(uri);
      print('Response status: ${res.statusCode}');
      print('Response body: ${res.body}');

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        print('Decoded data: $data');

        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> users = data['data'];
          print('Total users from API: ${users.length}');

          // Parse each user with detailed error logging
          List<User> parsedUsers = [];
          for (int i = 0; i < users.length; i++) {
            try {
              print('\n--- Parsing user $i ---');
              print('Raw user data: ${users[i]}');
              final user = User.fromJson(users[i] as Map<String, dynamic>);
              parsedUsers.add(user);
              print('✅ User $i parsed successfully: ${user.username}');
            } catch (e, stackTrace) {
              print('❌ Error parsing user $i: $e');
              print('User data that failed: ${users[i]}');
              print('StackTrace: $stackTrace');
              rethrow;
            }
          }

          print('\n✅ Successfully parsed ${parsedUsers.length} users');
          return parsedUsers;
        } else {
          print('❌ API returned success=false or data is null');
        }
      } else {
        print('❌ HTTP error ${res.statusCode}');
      }
    } catch (e, stackTrace) {
      print('❌ Exception in getUsers: $e');
      print('StackTrace: $stackTrace');
    }
    return [];
  }

  static Future<Map<String, dynamic>> createUser({
    required int tokoId,
    required String username,
    required String password,
    required String name,
    required String role,
  }) async {
    final uri = Uri.parse('$baseUrl/users');
    try {
      print('=== CREATE USER REQUEST ===');
      print('URL: $uri');
      final bodyData = {
        'toko_id': tokoId,
        'username': username,
        'password': password,
        'nama': name, // Backend expects 'nama' not 'name'
        'role': role,
      };
      print('Body: ${jsonEncode(bodyData)}');

      final res = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(bodyData),
      );

      print('Response status: ${res.statusCode}');
      print('Response body: ${res.body}');

      if (res.statusCode == 201 || res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['success'] == true) {
          print('✅ User created successfully');
          return {
            'success': true,
            'message': data['message'] ?? 'User berhasil dibuat',
          };
        } else {
          // Handle validation errors from Laravel
          String errorMsg = data['message'] ?? 'Gagal membuat user';

          // Check if there are validation errors
          if (data['errors'] != null && data['errors'] is Map) {
            final errors = data['errors'] as Map;
            final errorMessages = <String>[];

            errors.forEach((field, fieldErrors) {
              if (fieldErrors is List) {
                errorMessages.addAll(fieldErrors.map((e) => e.toString()));
              } else if (fieldErrors is String) {
                errorMessages.add(fieldErrors);
              }
            });

            if (errorMessages.isNotEmpty) {
              errorMsg = errorMessages.join('\n');
            }
          }

          print('❌ Backend returned success=false: $errorMsg');
          return {'success': false, 'message': errorMsg};
        }
      } else if (res.statusCode == 422) {
        // Handle Laravel validation errors (422 Unprocessable Entity)
        try {
          final errorData = jsonDecode(res.body);
          String errorMsg = errorData['message'] ?? 'Validation error';

          if (errorData['errors'] != null && errorData['errors'] is Map) {
            final errors = errorData['errors'] as Map;
            final errorMessages = <String>[];

            errors.forEach((field, fieldErrors) {
              if (fieldErrors is List) {
                errorMessages.addAll(fieldErrors.map((e) => e.toString()));
              } else if (fieldErrors is String) {
                errorMessages.add(fieldErrors);
              }
            });

            if (errorMessages.isNotEmpty) {
              errorMsg = errorMessages.join('\n');
            }
          }

          print('❌ Validation error 422: $errorMsg');
          return {'success': false, 'message': errorMsg};
        } catch (_) {
          print('❌ HTTP error 422: ${res.body}');
          return {'success': false, 'message': 'Validation error: ${res.body}'};
        }
      } else {
        print('❌ HTTP error ${res.statusCode}: ${res.body}');
        String errorMsg = 'HTTP ${res.statusCode}';
        try {
          final errorData = jsonDecode(res.body);
          errorMsg = errorData['message'] ?? errorMsg;
        } catch (_) {
          errorMsg = 'HTTP ${res.statusCode}: ${res.body}';
        }
        return {'success': false, 'message': errorMsg};
      }
    } catch (e) {
      print('❌ Exception in createUser: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<bool> updateUser({
    required int id,
    String? name,
    String? role,
    bool? isActive,
    String? password,
  }) async {
    final uri = Uri.parse('$baseUrl/users/$id');
    try {
      final Map<String, dynamic> body = {};
      if (name != null)
        body['nama'] = name; // Backend expects 'nama' not 'name'
      if (role != null) body['role'] = role;
      if (isActive != null) body['is_active'] = isActive ? 1 : 0;
      if (password != null && password.isNotEmpty) body['password'] = password;

      final res = await http.put(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
      return res.statusCode == 200;
    } catch (e) {
      print('Error update user: $e');
      return false;
    }
  }

  static Future<bool> deleteUser(int id) async {
    final uri = Uri.parse('$baseUrl/users/$id');
    try {
      final res = await http.delete(
        uri,
        headers: {'Content-Type': 'application/json'},
      );
      return res.statusCode == 200;
    } catch (e) {
      print('Error delete user: $e');
      return false;
    }
  }

  // ==================== LICENSE ====================

  Future<Map<String, dynamic>> activateLicenseToken({
    required String token,
    required String deviceId,
  }) async {
    final uri = Uri.parse('$baseUrl/license/activate');
    try {
      final res = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'token': token, 'device_id': deviceId}),
      );

      if (res.statusCode == 200) {
        return jsonDecode(res.body) as Map<String, dynamic>;
      } else {
        return {
          'success': false,
          'message': 'HTTP ${res.statusCode}: ${res.body}',
        };
      }
    } catch (e) {
      print('Error activate license: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> updateUserLicense({
    required String username,
    required String licenseToken,
    required String licenseKey,
  }) async {
    final uri = Uri.parse('$baseUrl/license/update');
    try {
      final res = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'license_token': licenseToken,
          'license_key': licenseKey,
        }),
      );

      if (res.statusCode == 200) {
        return jsonDecode(res.body) as Map<String, dynamic>;
      } else {
        return {
          'success': false,
          'message': 'HTTP ${res.statusCode}: ${res.body}',
        };
      }
    } catch (e) {
      print('Error update user license: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  // ==================== TOKO ====================

  static Future<Map<String, dynamic>> getToko(int tokoId) async {
    final uri = Uri.parse('$baseUrl/toko/$tokoId');
    try {
      final res = await http.get(uri);

      if (res.statusCode == 200) {
        return jsonDecode(res.body) as Map<String, dynamic>;
      } else {
        return {'success': false, 'message': 'HTTP ${res.statusCode}'};
      }
    } catch (e) {
      print('Error get toko: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> updateToko({
    required int id,
    required String namaToko,
    required String alamat,
    required String telepon,
  }) async {
    final uri = Uri.parse('$baseUrl/toko/$id');
    try {
      print('=== UPDATE TOKO REQUEST ===');
      print('URL: $uri');
      print('Data: {nama_toko: $namaToko, alamat: $alamat, telepon: $telepon}');

      final res = await http.put(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nama_toko': namaToko,
          'alamat': alamat,
          'telepon': telepon,
        }),
      );

      print('Response status: ${res.statusCode}');
      print('Response body: ${res.body}');

      if (res.statusCode == 200) {
        final result = jsonDecode(res.body) as Map<String, dynamic>;
        print('✅ Update toko success');
        return result;
      } else {
        print('❌ Update toko failed with status ${res.statusCode}');
        return {'success': false, 'message': 'HTTP ${res.statusCode}'};
      }
    } catch (e, stackTrace) {
      print('❌ Error update toko: $e');
      print('Stack trace: $stackTrace');
      return {'success': false, 'message': e.toString()};
    }
  }

  // ===== CABANG TOKO APIS =====

  static Future<Map<String, dynamic>> getCabangToko(int ownerId) async {
    final uri = Uri.parse('$baseUrl/toko?owner_id=$ownerId');
    try {
      print('=== GET CABANG TOKO REQUEST ===');
      print('URL: $uri');

      final res = await http.get(uri);

      print('Response status: ${res.statusCode}');
      print('Response body: ${res.body}');

      if (res.statusCode == 200) {
        final result = jsonDecode(res.body) as Map<String, dynamic>;
        print('✅ Get cabang toko success');
        return result;
      } else {
        print('❌ Get cabang toko failed with status ${res.statusCode}');
        return {'success': false, 'message': 'HTTP ${res.statusCode}'};
      }
    } catch (e) {
      print('❌ Error get cabang toko: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> createCabangToko({
    required String namaToko,
    required String alamat,
    required String telepon,
    required int ownerId,
  }) async {
    final uri = Uri.parse('$baseUrl/toko');
    try {
      print('=== CREATE CABANG TOKO REQUEST ===');
      print('URL: $uri');
      print(
        'Data: {nama_toko: $namaToko, alamat: $alamat, telepon: $telepon, owner_id: $ownerId}',
      );

      final res = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nama_toko': namaToko,
          'alamat': alamat,
          'telepon': telepon,
          'owner_id': ownerId,
        }),
      );

      print('Response status: ${res.statusCode}');
      print('Response body: ${res.body}');

      if (res.statusCode == 200 || res.statusCode == 201) {
        final result = jsonDecode(res.body) as Map<String, dynamic>;
        print('✅ Create cabang toko success');
        return result;
      } else {
        print('❌ Create cabang toko failed with status ${res.statusCode}');
        return {'success': false, 'message': 'HTTP ${res.statusCode}'};
      }
    } catch (e) {
      print('❌ Error create cabang toko: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> deleteCabangToko(int tokoId) async {
    final uri = Uri.parse('$baseUrl/toko/$tokoId');
    try {
      print('=== DELETE CABANG TOKO REQUEST ===');
      print('URL: $uri');

      final res = await http.delete(uri);

      print('Response status: ${res.statusCode}');
      print('Response body: ${res.body}');

      if (res.statusCode == 200) {
        final result = jsonDecode(res.body) as Map<String, dynamic>;
        print('✅ Delete cabang toko success');
        return result;
      } else {
        print('❌ Delete cabang toko failed with status ${res.statusCode}');
        return {'success': false, 'message': 'HTTP ${res.statusCode}'};
      }
    } catch (e) {
      print('❌ Error delete cabang toko: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  // ===== TRANSFER BAHAN API =====

  static Future<Map<String, dynamic>> transferBahan({
    required int sourceTokoId,
    required int targetTokoId,
    required List<int> bahanIds,
  }) async {
    final uri = Uri.parse('$baseUrl/transfer-bahan');
    try {
      print('=== TRANSFER BAHAN REQUEST ===');
      print('URL: $uri');
      print('Source Toko ID: $sourceTokoId');
      print('Target Toko ID: $targetTokoId');
      print('Bahan IDs: $bahanIds');

      final body = jsonEncode({
        'source_toko_id': sourceTokoId,
        'target_toko_id': targetTokoId,
        'bahan_ids': bahanIds,
      });

      print('Request body: $body');

      final res = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      print('Response status: ${res.statusCode}');
      print('Response body: ${res.body}');

      if (res.statusCode == 200) {
        final result = jsonDecode(res.body) as Map<String, dynamic>;
        print('✅ Transfer bahan success');
        return result;
      } else {
        print('❌ Transfer bahan failed with status ${res.statusCode}');
        final result = jsonDecode(res.body) as Map<String, dynamic>;
        return result;
      }
    } catch (e) {
      print('❌ Error transfer bahan: $e');
      return {'success': false, 'message': e.toString()};
    }
  }
}
