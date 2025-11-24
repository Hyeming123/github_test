import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final usernameCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('로그인')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: usernameCtrl,
                decoration: const InputDecoration(labelText: '아이디'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: passCtrl,
                decoration: const InputDecoration(labelText: '비밀번호'),
                obscureText: true,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: loading ? null : _signIn,
                child: loading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('로그인'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _signIn() async {
    final username = usernameCtrl.text.trim();
    final pass = passCtrl.text.trim();

    if (username.isEmpty || pass.isEmpty) {
      _showSnackBar('아이디와 비밀번호를 입력해주세요.');
      return;
    }

    setState(() => loading = true);
    try {
      // 내부 사용 이메일로 로그인
      final internalEmail = '$username@linkstore.local';
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: internalEmail,
        password: pass,
      );

      if (mounted) {
        Navigator.of(context).pop();
      }
    } on FirebaseAuthException catch (e) {
      String errorMsg = '로그인 실패';
      if (e.code == 'user-not-found') {
        errorMsg = '존재하지 않는 아이디입니다.';
      } else if (e.code == 'wrong-password') {
        errorMsg = '비밀번호가 틀렸습니다.';
      } else {
        errorMsg = e.message ?? errorMsg;
      }
      _showSnackBar(errorMsg);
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
    super.dispose();
  }
}
