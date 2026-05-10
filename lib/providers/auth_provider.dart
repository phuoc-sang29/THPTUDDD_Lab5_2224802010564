import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthProvider with ChangeNotifier {
  final _supabase = Supabase.instance.client;
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // Đăng nhập
  Future<String?> login(String email, String password) async {
    _setLoading(true);
    try {
      await _supabase.auth.signInWithPassword(email: email, password: password);
      _setLoading(false);
      return null; // Null nghĩa là thành công, không có lỗi
    } on AuthException catch (e) {
      _setLoading(false);
      return e.message;
    }
  }

  // Đăng ký
  Future<String?> register(String email, String password) async {
    _setLoading(true);
    try {
      await _supabase.auth.signUp(email: email, password: password);
      _setLoading(false);
      return null;
    } on AuthException catch (e) {
      _setLoading(false);
      return e.message;
    }
  }

  // Quên mật khẩu (Gửi mã OTP về mail)
  Future<String?> resetPassword(String email) async {
    _setLoading(true);
    try {
      await _supabase.auth.resetPasswordForEmail(email);
      _setLoading(false);
      return null;
    } on AuthException catch (e) {
      _setLoading(false);
      return e.message;
    }
  }

  // Đăng xuất
  Future<void> logout() async {
    await _supabase.auth.signOut();
  }
}