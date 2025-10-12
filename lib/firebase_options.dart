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
          'Las opciones de Firebase predeterminadas no han sido configuradas para iOS. '
          'Puedes reconfigurarlas ejecutando el CLI de FlutterFire de nuevo.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'Las opciones de Firebase predeterminadas no han sido configuradas para macOS. '
          'Puedes reconfigurarlas ejecutando el CLI de FlutterFire de nuevo.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'Las opciones de Firebase predeterminadas no han sido configuradas para Windows. '
          'Puedes reconfigurarlas ejecutando el CLI de FlutterFire de nuevo.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'Las opciones de Firebase predeterminadas no han sido configuradas para Linux. '
          'Puedes reconfigurarlas ejecutando el CLI de FlutterFire de nuevo.',
        );
      default:
        throw UnsupportedError(
          'Las opciones de Firebase predeterminadas no son compatibles con esta plataforma.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyB4L0ZtLgyI6IuQE6YRwPfQG8T5_kY-0qU',
    appId: '1:1002027361685:web:ea52b4e1586fd34ccb829c',
    messagingSenderId: '1002027361685',
    projectId: 'sosertiappinventario',
    authDomain: 'sosertiappinventario.firebaseapp.com',
    storageBucket: 'sosertiappinventario.appspot.com',
    measurementId: 'G-THJ4N2SZ4T',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDx1RuQP_c3ZYGafBGDjetu6ESs7k-Rokk',
    appId: '1:1002027361685:android:74f0b93e0f16305dcb829c',
    messagingSenderId: '1002027361685',
    projectId: 'sosertiappinventario',
    storageBucket: 'sosertiappinventario.appspot.com',
  );
}
