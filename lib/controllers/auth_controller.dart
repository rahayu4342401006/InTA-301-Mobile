import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../routes/app_pages.dart';

class AuthController extends GetxController {
  // Controller input form
  TextEditingController usernameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  RxString selectedRole = "mahasiswa".obs;
  RxBool isLoading = false.obs;

  // ============= LOGIN =============
  Future<void> login() async {
    isLoading.value = true;
    final prefs = await SharedPreferences.getInstance();

    final username = usernameController.text.trim();
    final password = passwordController.text.trim();
    final role = selectedRole.value.toLowerCase();

    if (username.isEmpty || password.isEmpty) {
      isLoading.value = false;
      Get.snackbar("Error", "Username dan password wajib diisi");
      return;
    }

    final response = await AuthService.login(
      username: username,
      password: password,
      role: role,
    );

    isLoading.value = false;

    if (response['success'] == true) {
      // Simpan token
      await prefs.setString("token", response['token'] ?? "");

      // Simpan role
      await prefs.setString("role", role);

      // Redirect sesuai role kamu
      if (role == "mahasiswa") {
        Get.offAllNamed(Routes.home);
      } else if (role == "dosen") {
        Get.offAllNamed(Routes.HOME_DOSEN);
      }

      Get.snackbar("Berhasil", response['message']);
    } else {
      Get.snackbar(
        "Login gagal",
        response['message'] ?? "Terjadi kesalahan",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // ============= LOGOUT =============
  Future<void> logout() async {
    isLoading.value = true;

    // Coba logout ke server
    bool logoutSuccess = false;
    try {
      logoutSuccess = await AuthService.logout();
    } catch (_) {
      logoutSuccess = false; // jika server error / tidak merespon
    }

    isLoading.value = false;

    // Hapus seluruh session lokal
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    // Reset semua controller
    usernameController.clear();
    passwordController.clear();
    selectedRole.value = "mahasiswa";

    // Pindah ke halaman welcome
    Get.offAllNamed(Routes.WELCOME);

    // Notifikasi ke user
    if (logoutSuccess) {
      Get.snackbar(
        "Logout Berhasil",
        "Anda berhasil keluar",
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } else {
      Get.snackbar(
        "Logout",
        "Logout lokal berhasil (server tidak merespon)",
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    }
  }

  // ============= REGISTER =============
  Future<void> register({
    required String nama,
    required String email,
    required String username,
    required String prodi,
    required String password,
    required String passwordConfirmation,
  }) async {
    isLoading.value = true;

    final response = await AuthService.register(
      nama: nama,
      email: email,
      username: username,
      programStudi: prodi,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );

    isLoading.value = false;

    if (response['success'] == true) {
      Get.snackbar(
        "Sukses",
        "Registrasi berhasil, silakan login",
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      Get.back();
    } else {
      Get.snackbar(
        "Gagal",
        response['message'],
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}
