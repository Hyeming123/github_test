import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/database_service.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final usernameCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final confirmPassCtrl = TextEditingController();
  bool loading = false;
  String? usernameError;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('회원가입')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: usernameCtrl,
                decoration: InputDecoration(
                  labelText: '아이디 (3자 이상)',
                  errorText: usernameError,
                ),
                onChanged: (_) {
                  setState(() => usernameError = null);
                },
              ),
              const SizedBox(height: 8),
              TextField(
                controller: passCtrl,
                decoration: const InputDecoration(labelText: '비밀번호 (6자 이상)'),
                obscureText: true,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: confirmPassCtrl,
                decoration: const InputDecoration(labelText: '비밀번호 확인'),
                obscureText: true,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: loading ? null : _signUp,
                child: loading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('계정 만들기'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _signUp() async {
    final username = usernameCtrl.text.trim();
    final pass = passCtrl.text.trim();
    final confirmPass = confirmPassCtrl.text.trim();

    // 유효성 검사
    if (username.isEmpty || username.length < 3) {
      setState(() => usernameError = '아이디는 3자 이상이어야 합니다.');
      return;
    }

    if (pass.isEmpty || pass.length < 6) {
      _showSnackBar('비밀번호는 6자 이상이어야 합니다.');
      return;
    }

    if (pass != confirmPass) {
      _showSnackBar('비밀번호가 일치하지 않습니다.');
      return;
    }

    setState(() => loading = true);
    try {
      // 아이디 중복 확인
      debugPrint('Checking username availability: $username');
      final available = await DatabaseService.isUsernameAvailable(username);
      debugPrint('Username available: $available');

      if (available == null) {
        // DB 읽기/권한 오류 등으로 확인할 수 없음
        _showSnackBar('서버 오류: 아이디 확인에 실패했습니다. 규칙/네트워크를 확인하세요.');
        setState(() => loading = false);
        return;
      }

      if (!available) {
        setState(() {
          usernameError = '이미 사용 중인 아이디입니다.';
          loading = false;
        });
        return;
      }

      // Firebase 계정 생성 (내부 사용 이메일)
      final internalEmail = '$username@linkstore.local';
      debugPrint('Creating Firebase account: $internalEmail');
      final userCred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: internalEmail,
        password: pass,
      );
      debugPrint('Firebase account created, UID: ${userCred.user!.uid}');

      // 사용자 정보 저장 (아이디 연결)
      debugPrint('Saving user info for username: $username');
      await DatabaseService.saveUserInfo(userCred.user!.uid, username);
      debugPrint('User info saved successfully');

      if (mounted) {
        _showSnackBar('회원가입 성공! 로그인해 주세요.');
        Navigator.of(context).pop();
      }
    } on FirebaseAuthException catch (e) {
      debugPrint('Firebase Auth Error: ${e.code} - ${e.message}');
      _showSnackBar(e.message ?? '회원가입 실패');
    } catch (e) {
      debugPrint('General Error: $e');
      _showSnackBar('오류: $e');
    } finally {
      setState(() => loading = false);
    }
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  void dispose() {
    usernameCtrl.dispose();
    passCtrl.dispose();
    confirmPassCtrl.dispose();
    super.dispose();
  }
}