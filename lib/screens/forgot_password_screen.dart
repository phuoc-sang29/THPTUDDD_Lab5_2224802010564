import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _newPasswordController = TextEditingController();
  bool _otpSent = false;
  bool _isLoading = false;

  void _sendOtp() async {
    setState(() => _isLoading = true);
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(_emailController.text.trim());
      setState(() => _otpSent = true);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã gửi mã OTP vào Email!'), backgroundColor: Colors.green));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red));
    }
    setState(() => _isLoading = false);
  }

  void _verifyAndReset() async {
    setState(() => _isLoading = true);
    try {
      // 1. Xác thực OTP
      await Supabase.instance.client.auth.verifyOTP(
        type: OtpType.recovery,
        email: _emailController.text.trim(),
        token: _otpController.text.trim(),
      );
      // 2. Đổi mật khẩu mới
      await Supabase.instance.client.auth.updateUser(UserAttributes(password: _newPasswordController.text.trim()));
      
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đổi mật khẩu thành công!'), backgroundColor: Colors.green));
      Navigator.pop(context); // Quay về trang đăng nhập
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Sai mã OTP hoặc lỗi: $e'), backgroundColor: Colors.red));
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Khôi phục mật khẩu')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_reset, size: 80, color: Color(0xFF6C63FF)),
            const SizedBox(height: 20),
            TextField(
              controller: _emailController,
              enabled: !_otpSent,
              decoration: const InputDecoration(labelText: 'Nhập Email của bạn', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 15),
            if (_otpSent) ...[
              TextField(
                controller: _otpController,
                decoration: const InputDecoration(labelText: 'Nhập mã OTP (6 số trong mail)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _newPasswordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Mật khẩu mới', border: OutlineInputBorder()),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity, height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : (_otpSent ? _verifyAndReset : _sendOtp),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6C63FF)),
                child: _isLoading ? const CircularProgressIndicator(color: Colors.white) 
                                  : Text(_otpSent ? "Xác nhận & Đổi mật khẩu" : "Nhận mã OTP", style: const TextStyle(color: Colors.white, fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}