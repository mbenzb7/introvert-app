import 'package:flutter/material.dart' hide Text;
import '../l10n/app_lang.dart';
import '../services/app_messenger.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// หน้าเข้าสู่ระบบ / สมัครสมาชิก (เปิดจากหน้าโปรไฟล์ และปิดตัวเองเมื่อสำเร็จ)
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isRegisterMode = false;
  bool _isLoading = false;
  String? _errorText;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() => _errorText = 'กรุณากรอกอีเมลและรหัสผ่าน');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorText = null;
    });

    final result = _isRegisterMode
        ? await AuthService.instance.register(email: email, password: password)
        : await AuthService.instance.signIn(email: email, password: password);

    if (!mounted) return;
    if (result.ok) {
      if (_isRegisterMode) {
        appMessengerKey.currentState
          ?..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            duration: const Duration(seconds: 7),
            content: Text(
                'สมัครแล้ว ส่งลิงก์ยืนยันไปที่ $email แล้ว ตรวจกล่องจดหมาย (รวมถึงสแปม) แล้วกดลิงก์เพื่อยืนยัน'),
          ));
      }
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _isLoading = false;
      _errorText = result.error;
    });
  }

  Future<void> _google() async {
    setState(() {
      _isLoading = true;
      _errorText = null;
    });
    final result = await AuthService.instance.signInWithGoogle();
    if (!mounted) return;
    if (result.ok) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _isLoading = false;
      _errorText = result.isCancelled ? null : result.error;
    });
  }

  InputDecoration _decoration(String label, {Widget? suffix}) {
    return InputDecoration(
      labelText: tr(label),
      filled: true,
      fillColor: AppColors.card,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      suffixIcon: suffix,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: AppColors.textStrong),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.person_rounded, size: 56, color: AppColors.berry),
            const SizedBox(height: 12),
            Text(
              _isRegisterMode ? 'สมัครสมาชิก' : 'เข้าสู่ระบบ',
              style: AppTextStyles.greeting,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: _decoration('อีเมล'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              decoration: _decoration(
                'รหัสผ่าน',
                suffix: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                    color: AppColors.slateSoft,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 12),
              Text(
                _errorText!,
                style: AppTextStyles.body.copyWith(color: AppColors.berry),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.berry,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(_isRegisterMode ? 'สมัครสมาชิก' : 'เข้าสู่ระบบ'),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: Divider(color: AppColors.paperSoft)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text('หรือ', style: AppTextStyles.body),
                ),
                Expanded(child: Divider(color: AppColors.paperSoft)),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              child: OutlinedButton(
                onPressed: _isLoading ? null : _google,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textStrong,
                  backgroundColor: AppColors.card,
                  side: BorderSide(color: AppColors.paperSoft),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.slateSoft),
                      ),
                      child: Text('G',
                          style: AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.textStrong,
                              height: 1.1)),
                    ),
                    const SizedBox(width: 10),
                    const Text('ต่อด้วย Google'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _isLoading
                  ? null
                  : () => setState(() {
                        _isRegisterMode = !_isRegisterMode;
                        _errorText = null;
                      }),
              child: Text(
                _isRegisterMode
                    ? 'มีบัญชีอยู่แล้ว? เข้าสู่ระบบ'
                    : 'ยังไม่มีบัญชี? สมัครสมาชิก',
                style: AppTextStyles.body.copyWith(color: AppColors.slate),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
