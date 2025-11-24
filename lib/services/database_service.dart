import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class DatabaseService {
  static final db = FirebaseDatabase.instance.ref();

  /// 아이디 중복 확인
  /// 반환값: true = 사용 가능, false = 사용 중, null = 확인 실패(네트워크/권한 오류)
  static Future<bool?> isUsernameAvailable(String username) async {
    try {
      final snapshot = await db.child('usernames/$username').get();
      debugPrint('isUsernameAvailable: snapshot.exists=${snapshot.exists}, value=${snapshot.value}');
      return !snapshot.exists;
    } catch (e) {
      debugPrint('Error checking username: $e');
      return null;
    }
  }

  /// 사용자 정보 저장 (아이디와 uid 연결)
  static Future<void> saveUserInfo(String uid, String username) async {
    try {
      // usernames 목록에 아이디 등록 (중복 방지)
      await db.child('usernames/$username').set(uid);
      // users 정보 저장
      await db.child('users/$uid/username').set(username);
      await db.child('users/$uid/createdAt').set(DateTime.now().toIso8601String());
    } catch (e) {
      debugPrint('Error saving user info: $e');
      throw Exception('사용자 정보 저장 실패: $e');
    }
  }

  static Stream<DatabaseEvent> getUserLinks(String uid) {
    return db.child('users/$uid/links').onValue;
  }

  static Future<void> addLink(String uid, String url, BuildContext context) async {
    try {
      final linkId = DateTime.now().millisecondsSinceEpoch.toString();
      await db.child('users/$uid/links/$linkId').set({
        'url': url,
        'title': _extractDomain(url),
        'createdAt': DateTime.now().toIso8601String(),
      });
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('링크가 추가되었습니다.')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('오류: \$e')));
      }
    }
  }

  static Future<void> deleteLink(String uid, String linkId, BuildContext context) async {
    try {
      await db.child('users/$uid/links/$linkId').remove();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('링크가 삭제되었습니다.')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('삭제 실패: \$e')));
      }
    }
  }

  static String _extractDomain(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.host.replaceFirst('www.', '');
    } catch (_) {
      return url;
    }
  }
}
