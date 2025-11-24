// 이 파일은 flutterfire configure 명령어가 실패하여 수동으로 생성되었습니다.
// Firebase 콘솔에서 복사한 설정을 여기에 입력합니다.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (defaultTargetPlatform == TargetPlatform.android) {
      // Android 설정을 여기에 입력하거나, web과 동일하게 처리합니다.
      // (현재 프로젝트는 웹 앱만 등록했으므로, 웹 설정을 사용합니다.)
      return web; 
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // iOS 설정을 여기에 입력하거나, web과 동일하게 처리합니다.
      // (현재 프로젝트는 웹 앱만 등록했으므로, 웹 설정을 사용합니다.)
      return web;
    }
    if (defaultTargetPlatform == TargetPlatform.macOS) {
      // macOS 설정을 여기에 입력하거나, web과 동일하게 처리합니다.
      return web;
    }
    if (defaultTargetPlatform == TargetPlatform.windows) {
      // Windows 설정을 여기에 입력하거나, web과 동일하게 처리합니다.
      return web;
    }
    return web; // 기본적으로 웹 설정을 사용
  }
  // For Firebase JS SDK v7.20.0 and later, measurementId is optional
    static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyD-gd8snTmx2mGwMtALW86mObKYKVl6Ofg", // 콘솔의 apiKey를 여기에 붙여넣으세요.
    appId: "1:216507320560:web:3c49f8ca42afb361735a35", // 콘솔의 appId를 여기에 붙여넣으세요.
    messagingSenderId: "216507320560",
    projectId: "link-store-flutter",
    authDomain: "link-store-flutter.firebaseapp.com",
    storageBucket: "link-store-flutter.firebasestorage.app",
      // Realtime Database root URL (use the project-specific DB root, not the console page URL)
      databaseURL: "https://link-store-flutter-default-rtdb.firebaseio.com",
  );
}