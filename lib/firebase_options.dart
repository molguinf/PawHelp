import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

FirebaseOptions get firebaseOptions {
  if (kIsWeb) return _web;
  if (defaultTargetPlatform == TargetPlatform.android) return _android;
  throw UnsupportedError('PawHelp está disponible en Android y web.');
}

const _android = FirebaseOptions(
  apiKey: 'AIzaSyBZkudHRvxtmaVg3OECyyC2-uHafQ3m2d4',
  appId: '1:252310647748:android:8004d0c9b7a5b7ee87ea91',
  messagingSenderId: '252310647748',
  projectId: 'pawhelp-45219',
  storageBucket: 'pawhelp-45219.firebasestorage.app',
);

const _web = FirebaseOptions(
  apiKey: 'AIzaSyACnoMSihxTOMJKRQeAdyXUWj93PrueOok',
  appId: '1:252310647748:web:2488b75d73f9380087ea91',
  messagingSenderId: '252310647748',
  projectId: 'pawhelp-45219',
  authDomain: 'pawhelp-45219.firebaseapp.com',
  storageBucket: 'pawhelp-45219.firebasestorage.app',
);
