import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:stock_opname/app/services/api_service.dart';
import 'package:stock_opname/app/modules/stok_opname/models/user_model.dart';
import 'package:stock_opname/widgets/snackbar.dart';

class UserManagementController extends GetxController {
  final GetStorage _storage = GetStorage();

  RxList<User> users = <User>[].obs;
  RxBool loading = false.obs;
  RxBool isCreating = false.obs;
  RxString searchQuery = ''.obs;

  int? tokoId;
  String? currentUserRole;

  @override
  void onInit() {
    super.onInit();

    _loadUserData();
    print(
      'UserManagementController onInit - tokoId: $tokoId, role: $currentUserRole',
    );

    if (tokoId != null && tokoId! > 0) {
      print('✅ TokoId valid: $tokoId, fetching users...');
      fetchUsers();
    } else {
      print('❌ WARNING: tokoId is $tokoId, cannot fetch users');
      print('Forcing reload from storage...');

      // Try reload one more time
      Future.delayed(Duration(milliseconds: 500), () {
        _loadUserData();
        if (tokoId != null && tokoId! > 0) {
          print('✅ After reload: tokoId = $tokoId');
          fetchUsers();
        } else {
          print('❌ Still failed after reload: tokoId = $tokoId');
        }
      });
    }
  }

  void _loadUserData() {
    final user = _storage.read('saved_user');
    print('Loading user data: $user');
    if (user != null && user is Map) {
      print('user[toko_id] type: ${user['toko_id'].runtimeType}');
      print('user[toko_id] value: ${user['toko_id']}');

      // Handle both int and String from database
      final rawTokoId = user['toko_id'];
      if (rawTokoId is int) {
        tokoId = rawTokoId;
      } else if (rawTokoId is String) {
        tokoId = int.tryParse(rawTokoId);
      } else if (rawTokoId != null) {
        tokoId = rawTokoId as int?;
      }

      currentUserRole = user['role'];
      print('Loaded tokoId: $tokoId, role: $currentUserRole');
    } else {
      print('ERROR: No saved_user data found!');
    }
  }

  List<User> get filteredUsers {
    if (searchQuery.value.isEmpty) {
      return users;
    }
    return users.where((user) {
      return user.name.toLowerCase().contains(
            searchQuery.value.toLowerCase(),
          ) ||
          user.username.toLowerCase().contains(searchQuery.value.toLowerCase());
    }).toList();
  }

  Future<void> fetchUsers() async {
    if (tokoId == null) return;

    loading.value = true;
    try {
      final data = await ApiService.getUsers(tokoId!);
      users.value = data;
    } catch (e) {
      SnackbarHelper.errorTop('Error', 'Gagal memuat data user');
    } finally {
      loading.value = false;
    }
  }

  Future<void> createUser({
    required String username,
    required String password,
    required String name,
    required String role,
  }) async {
    if (tokoId == null) {
      print('ERROR: tokoId is null!');
      SnackbarHelper.errorTop(
        'Error',
        'Toko ID tidak ditemukan. Silakan login ulang.',
      );
      return;
    }

    if (isCreating.value) {
      print('Already creating, skipping...');
      return;
    }

    print('Creating user: $username, $name, $role, tokoId: $tokoId');
    isCreating.value = true;
    
    try {
      final result = await ApiService.createUser(
        tokoId: tokoId!,
        username: username,
        password: password,
        name: name,
        role: role,
      );

      print('Create user result: $result');

      if (result['success'] == true) {
        await fetchUsers();
        Get.back(); // Close dialog
        final successMsg = result['message'] ?? 'User berhasil dibuat';
        SnackbarHelper.successTop('Berhasil', successMsg);
      } else {
        final errorMsg = result['message'] ?? 'Tidak bisa membuat user';
        print('❌ Failed to create user: $errorMsg');
        SnackbarHelper.errorTop('Gagal', errorMsg);
      }
    } catch (e) {
      print('ERROR creating user: $e');
      SnackbarHelper.errorTop('Error', e.toString());
    } finally {
      isCreating.value = false;
    }
  }

  Future<void> updateUser({
    required int id,
    String? name,
    String? role,
    bool? isActive,
    String? password,
  }) async {
    try {
      final success = await ApiService.updateUser(
        id: id,
        name: name,
        role: role,
        isActive: isActive,
        password: password,
      );

      if (success) {
        await fetchUsers();
        SnackbarHelper.successTop('Berhasil', 'User berhasil diupdate');
      } else {
        SnackbarHelper.errorTop('Gagal', 'Tidak bisa mengupdate user');
      }
    } catch (e) {
      SnackbarHelper.errorTop('Error', e.toString());
    }
  }

  Future<void> toggleUserActive(User user) async {
    await updateUser(id: user.id, isActive: !user.isActive);
  }

  Future<void> deleteUser(User user) async {
    try {
      final success = await ApiService.deleteUser(user.id);

      if (success) {
        await fetchUsers();
        SnackbarHelper.successTop('Berhasil', 'User "${user.name}" dihapus');
      } else {
        SnackbarHelper.errorTop('Gagal', 'Tidak bisa menghapus user');
      }
    } catch (e) {
      SnackbarHelper.errorTop('Error', e.toString());
    }
  }

  int get totalUsers => users.length;
  int get activeUsers => users.where((u) => u.isActive).length;
  int get inactiveUsers => users.where((u) => !u.isActive).length;
  int get ownerCount => users.where((u) => u.role == 'owner').length;
  int get adminCount => users.where((u) => u.role == 'admin').length;
  int get pegawaiCount => users.where((u) => u.role == 'pegawai').length;
}
