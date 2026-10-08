import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// ครอบ FirebaseAuth ให้ใช้งานง่าย + แปล error message เป็นภาษาไทย
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  /// stream ที่แจ้งเตือนทุกครั้งที่สถานะล็อกอินเปลี่ยน (login/logout)
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// อีเมลของบัญชีที่ล็อกอินอยู่ยืนยันแล้วหรือยัง
  bool get isVerified => _auth.currentUser?.emailVerified ?? false;

  /// ส่งลิงก์ยืนยันอีเมลไปที่กล่องจดหมายของผู้ใช้
  Future<AuthResult> sendVerificationEmail() async {
    final user = _auth.currentUser;
    if (user == null) return AuthResult.failure('ยังไม่ได้เข้าสู่ระบบ');
    try {
      await user.sendEmailVerification();
      return AuthResult.success();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'too-many-requests') {
        return AuthResult.failure('ขอลิงก์บ่อยเกินไป รอสักครู่แล้วลองใหม่');
      }
      return AuthResult.failure(_messageFor(e.code));
    } catch (_) {
      return AuthResult.failure('ส่งอีเมลไม่สำเร็จ ลองใหม่อีกครั้ง');
    }
  }

  /// ดึงสถานะล่าสุดจากเซิร์ฟเวอร์ (หลังผู้ใช้กดลิงก์ในอีเมล) คืน true ถ้ายืนยันแล้ว
  Future<bool> refreshVerified() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    try {
      await user.reload();
      final verified = _auth.currentUser?.emailVerified ?? false;
      if (verified) {
        await _auth.currentUser?.getIdToken(true); // ให้ token ใหม่มีสถานะ email_verified
      }
    } catch (_) {}
    return _auth.currentUser?.emailVerified ?? false;
  }

  /// เข้าสู่ระบบ/สมัครด้วยบัญชี Google (บัญชีใหม่จะถูกสร้างให้อัตโนมัติ)
  /// คืน [AuthResult.cancelled] ถ้าผู้ใช้ปิดหน้าต่างเลือกบัญชีเอง
  Future<AuthResult> signInWithGoogle() async {
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return AuthResult.cancelled();
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      await _auth.signInWithCredential(credential);
      return AuthResult.success();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'account-exists-with-different-credential') {
        return AuthResult.failure(
            'อีเมลนี้สมัครด้วยรหัสผ่านไว้แล้ว ให้เข้าสู่ระบบด้วยอีเมลและรหัสผ่านแทน');
      }
      return AuthResult.failure(_messageFor(e.code));
    } on PlatformException catch (e) {
      if (e.code == 'network_error') {
        return AuthResult.failure('เชื่อมต่ออินเทอร์เน็ตไม่ได้ ลองใหม่อีกครั้ง');
      }
      // sign_in_failed มักเกิดจากยังไม่ได้ใส่ SHA-1 ใน Firebase หรือ google-services.json เก่า
      return AuthResult.failure(
          'เข้าสู่ระบบด้วย Google ไม่สำเร็จ (${e.code}) ตรวจการตั้งค่า SHA-1 ใน Firebase');
    } catch (_) {
      return AuthResult.failure('เกิดข้อผิดพลาด ลองใหม่อีกครั้ง');
    }
  }

  Future<AuthResult> register({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      try {
        await cred.user?.sendEmailVerification();
      } catch (_) {
        // ส่งไม่สำเร็จไม่เป็นไร ผู้ใช้กดขอส่งใหม่ได้ในหน้าโปรไฟล์
      }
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

  Future<void> signOut() async {
    try {
      await GoogleSignIn().signOut(); // ให้ครั้งหน้าเลือกบัญชี Google ได้ใหม่
    } catch (_) {}
    await _auth.signOut();
  }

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

  /// ผู้ใช้ยกเลิกเอง (ไม่ใช่ error)
  final bool isCancelled;

  AuthResult._(this.ok, this.error, {this.isCancelled = false});

  factory AuthResult.success() => AuthResult._(true, null);
  factory AuthResult.failure(String message) => AuthResult._(false, message);
  factory AuthResult.cancelled() => AuthResult._(false, null, isCancelled: true);
}
