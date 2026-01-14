import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for ios - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyBh0sOL7-bIAGDf1kU4mWxNxAdpJlx4oSU",
    appId: "1:852709060454:web:f2ae8321ac73a1231262a7",
    messagingSenderId: "852709060454",
    projectId: "whatbytes-task-manager-63ded",
    authDomain: "whatbytes-task-manager-63ded.firebaseapp.com",
    storageBucket: "whatbytes-task-manager-63ded.firebasestorage.app",
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBDR0juCfvZmOrb4vHDPncgUJj-CjzXPII',
    appId: '1:852709060454:android:e4374a56421e70451262a7',
    messagingSenderId: '852709060454',
    projectId: 'whatbytes-task-manager-63ded',
    storageBucket: 'whatbytes-task-manager-63ded.firebasestorage.app',
  );
}
