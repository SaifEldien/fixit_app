import 'dart:async';
import 'dart:ui';
import 'package:fixit_app/app/fixit_app.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

void main() async {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      debugPrint('Flutter Error: ${details.exception}');
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      debugPrint('Platform Error: $error\n$stack');
      return true;
    };

    await Firebase.initializeApp();
    runApp(const FixItApp());
  }, (error, stack) {
    debugPrint('Uncaught Error: $error\n$stack');
  });
}

