import 'package:firebase_auth/firebase_auth.dart';

/// ครอบ FirebaseAuth ให้ใช้งานง่าย + แปล error message เป็นภาษาไทย
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  /// stream ที่แจ้งเตือนทุกครั้งที่สถานะล็อกอินเปลี่ยน (login/logout)
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<AuthResult> register({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return AuthResult.success();
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_messageFor(e.code));
    } catch (_) {
      return AuthResult.failure('เกิดข้อผิดพลาด ลองใหม่อีกครั้ง');
    }
  }

  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return AuthResult.success();
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_messageFor(e.code));
    } catch (_) {
      return AuthResult.failure('เกิดข้อผิดพลาด ลองใหม่อีกครั้ง');
    }
  }

  Future<void> signOut() => _auth.signOut();

  String _messageFor(String code) {
    switch (code) {
      case 'invalid-email':
        return 'รูปแบบอีเมลไม่ถูกต้อง';
      case 'user-disabled':
        return 'บัญชีนี้ถูกปิดการใช้งาน';
      case 'user-not-found':
        return 'ไม่พบบัญชีนี้ ลองสมัครสมาชิกก่อน';
      case 'wrong-password':
      case 'invalid-credential':
        return 'อีเมลหรือรหัสผ่านไม่ถูกต้อง';
      case 'email-already-in-use':
        return 'อีเมลนี้มีผู้ใช้แล้ว ลองเข้าสู่ระบบแทน';
      case 'weak-password':
        return 'รหัสผ่านสั้นเกินไป (อย่างน้อย 6 ตัวอักษร)';
      case 'network-request-failed':
        return 'เชื่อมต่ออินเทอร์เน็ตไม่ได้ ลองใหม่อีกครั้ง';
      default:
        return 'เกิดข้อผิดพลาด ($code) ลองใหม่อีกครั้ง';
    }
  }
}

class AuthResult {
  final bool ok;
  final String? error;

  AuthResult._(this.ok, this.error);

  factory AuthResult.success() => AuthResult._(true, null);
  factory AuthResult.failure(String message) => AuthResult._(false, message);
}
