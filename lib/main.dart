import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';

import 'app.dart';


Future<void> main() async {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();


    runApp(App());
  }, (error, stack) async {
    log('Caught Dart Error ${error.toString()}', error: error, stackTrace: stack);


  });
}

