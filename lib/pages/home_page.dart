import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/database_service.dart';
import '../widgets/link_item.dart';
import 'signin_page.dart' show SignUpPage;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController urlController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Link Store'),
        actions: [
          if (user != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: Row(
                children: [
                  Text(user.email ?? '', style: const TextStyle(fontSize: 14)),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () async {
                      await FirebaseAuth.instance.signOut();
                      setState(() {});
                    },
                    child: const Text('로그아웃', style: TextStyle(color: Colors.white)),
                  )
                ],
              ),
            )
          else
            TextButton(
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SignUpPage()))
                  .then((_) => setState(() {}));
              },
              child: const Text('로그인', style: TextStyle(color: Colors.white)),
            )
        ],
      ),
      body: user == null ? _buildLoggedOut() : _buildLoggedIn(user.uid),
    );
  }

  Widget _buildLoggedOut() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.lock, size: 48, color: Colors.grey),
          const SizedBox(height: 12),
          const Text('로그인하여 링크를 관리해주세요.'),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SignUpPage()))
                    .then((_) => setState(() {}));
                },
                child: const Text('로그인'),
              ),
              const SizedBox(width: 16),
              OutlinedButton(
                onPressed: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SignUpPage()))
                    .then((_) => setState(() {}));
                },
                child: const Text('회원가입'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLoggedIn(String uid) {
    bool isWeb = MediaQuery.of(context).size.width > 600;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: isWeb ? Row(
            children: [
              Expanded(child: _inputField()),
              const SizedBox(width: 10),
              _addButton(uid),
            ],
          ) : Column(
            children: [
              _inputField(),
              const SizedBox(height: 10),
              _addButton(uid),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder(
            stream: DatabaseService.getUserLinks(uid),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(child: Text('데이터 로드 오류'));
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final event = snapshot.data!;
              final val = event.snapshot.value;
              if (val == null) {
                return const Center(child: Text('아직 저장된 링크가 없습니다.'));
              }
              final map = Map<String, dynamic>.from(val as Map);
              final entries = map.entries.toList()
                ..sort((a, b) {
                  final aDate = a.value['createdAt'] ?? '';
                  final bDate = b.value['createdAt'] ?? '';
                  return bDate.compareTo(aDate);
                });

              return GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isWeb ? 2 : 1,
                  childAspectRatio: isWeb ? 3.5 : 2.8,
                ),
                itemCount: entries.length,
                itemBuilder: (context, index) {
                  final id = entries[index].key;
                  final data = Map<String, dynamic>.from(entries[index].value as Map);
                  return LinkItem(id: id, data: data);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _inputField() {
    return TextField(
      controller: urlController,
      decoration: const InputDecoration(
        hintText: 'URL을 입력하세요',
        border: OutlineInputBorder(),
      ),
    );
  }

  Widget _addButton(String uid) {
    return ElevatedButton(
      onPressed: () async {
        final url = urlController.text.trim();
        if (url.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('URL을 입력해주세요.')));
          return;
        }
        await DatabaseService.addLink(uid, url, context);
        urlController.clear();
      },
      child: const Text('추가'),
    );
  }
}
