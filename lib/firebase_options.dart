import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
/// Generated for project `sabhaya-parivar-c7323`.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web - '
        'you can reconfigure this by running the FlutterFire CLI again.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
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

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBLpzverWMJK-FebXVCcJgld9SFb_iHDGk',
    appId: '1:82228159564:android:967f78a4dd23154a7ec0e9',
    messagingSenderId: '82228159564',
    projectId: 'sabhaya-parivar-c7323',
    storageBucket: 'sabhaya-parivar-c7323.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCtmnViF32742OGL1BNFi--O0xEIjgtJmI',
    appId: '1:82228159564:ios:5b10663fc9fdaa6a7ec0e9',
    messagingSenderId: '82228159564',
    projectId: 'sabhaya-parivar-c7323',
    storageBucket: 'sabhaya-parivar-c7323.firebasestorage.app',
    iosBundleId: 'com.sabhayaparivar.app',
  );
}
