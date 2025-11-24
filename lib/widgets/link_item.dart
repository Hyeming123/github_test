import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:clipboard/clipboard.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/database_service.dart';

class LinkItem extends StatelessWidget {
  final String id;
  final Map<String, dynamic> data;

  const LinkItem({super.key, required this.id, required this.data});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final title = data['title'] ?? data['url'];
    final url = data['url'] ?? '';
    final createdAt = data['createdAt'] ?? '';

    return Container(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(url, style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 6),
                Text('추가됨: $createdAt', style: const TextStyle(fontSize: 12, color: Colors.black54)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.open_in_new),
            onPressed: () => _launchUrl(url),
          ),
          IconButton(
            icon: const Icon(Icons.copy),
            onPressed: () {
              FlutterClipboard.copy(url);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('URL이 복사되었습니다.')));
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  title: const Text('삭제 확인'),
                  content: const Text('이 링크를 삭제하시겠습니까?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.of(c).pop(false), child: const Text('취소')),
                    TextButton(onPressed: () => Navigator.of(c).pop(true), child: const Text('삭제')),
                  ],
                ),
              );
              if (ok == true) {
                await DatabaseService.deleteLink(uid, id, context);
              }
            },
          ),
        ],
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.tryParse(url) ?? Uri();
    if (uri.scheme.isEmpty) {
      // try adding https
      final fixed = Uri.tryParse('https://$url');
      if (fixed != null) {
        await launchUrl(fixed);
      }
    } else {
      await launchUrl(uri);
    }
  }
}
