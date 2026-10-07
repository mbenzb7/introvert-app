import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/journal_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        elevation: 0,
        title: Text('โปรไฟล์', style: AppTextStyles.sectionHeading),
        iconTheme: const IconThemeData(color: AppColors.textStrong),
      ),
      body: StreamBuilder<User?>(
        stream: AuthService.instance.authStateChanges,
        builder: (context, snapshot) {
          final user = snapshot.data;
          if (user == null) {
            return const _AuthForm();
          }
          return _ProfileBody(user: user);
        },
      ),
    );
  }
}

// ---------------- เข้าสู่ระบบ / สมัครสมาชิก ----------------

class _AuthForm extends StatefulWidget {
  const _AuthForm();

  @override
  State<_AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<_AuthForm> {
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
    setState(() {
      _isLoading = false;
      _errorText = result.ok ? null : result.error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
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
          const SizedBox(height: 6),
          Text(
            'เก็บข้อมูลของคุณไว้ให้ปลอดภัย และใช้งานต่อได้ในอนาคต',
            style: AppTextStyles.body,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: 'อีเมล',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              labelText: 'รหัสผ่าน',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              suffixIcon: IconButton(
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
    );
  }
}

// ---------------- หน้าโปรไฟล์หลังล็อกอิน ----------------

class _ProfileBody extends StatefulWidget {
  final User user;
  const _ProfileBody({required this.user});

  @override
  State<_ProfileBody> createState() => _ProfileBodyState();
}

class _ProfileBodyState extends State<_ProfileBody> {
  int _journalCount = 0;
  bool _isLoadingStats = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final entries = await JournalService.instance.getAllEntriesSorted();
    if (!mounted) return;
    setState(() {
      _journalCount = entries.length;
      _isLoadingStats = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final email = widget.user.email ?? 'ไม่ทราบอีเมล';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.berrySoft,
                child: Text(
                  email.isNotEmpty ? email[0].toUpperCase() : '?',
                  style: AppTextStyles.greeting.copyWith(color: AppColors.berry),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('เข้าสู่ระบบด้วย', style: AppTextStyles.eyebrow),
                    Text(email, style: AppTextStyles.sectionHeading),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _StatTile(
                    icon: Icons.menu_book_rounded,
                    label: 'บันทึกทั้งหมด',
                    value: _isLoadingStats ? '-' : '$_journalCount วัน',
                  ),
                ),
                Container(width: 1, height: 36, color: AppColors.paperSoft),
                Expanded(
                  child: _StatTile(
                    icon: Icons.favorite_rounded,
                    label: 'ใช้งานแอป',
                    value: 'ต่อเนื่อง',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () => AuthService.instance.signOut(),
              icon: const Icon(Icons.logout_rounded, color: AppColors.berry),
              label: Text(
                'ออกจากระบบ',
                style: AppTextStyles.body.copyWith(color: AppColors.berry),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.berry),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppColors.berry, size: 20),
        const SizedBox(height: 6),
        Text(value, style: AppTextStyles.sectionHeading),
        Text(label, style: AppTextStyles.eyebrow),
      ],
    );
  }
}
