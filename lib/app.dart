
import 'dart:io';
import 'package:cio_instructions/app_binding/app_binding.dart';
import 'package:cio_instructions/routes/route_generator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:google_fonts/google_fonts.dart';

import 'constants/colors.dart';




class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {

  @override
  Widget build(BuildContext context) {

    AppBarTheme appBarTheme = AppBarTheme(
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
    return GetMaterialApp(
      title: 'CIO Instructions',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      initialBinding: AppBindings(),
      theme: ThemeData(
        scaffoldBackgroundColor: backgroundColor,
        fontFamily: GoogleFonts.poppins().fontFamily,
        appBarTheme: appBarTheme,
        dividerColor: Colors.transparent,
      ),
      initialRoute: '/',
      onGenerateRoute: RouteGenerator.onGenerateRoute,


    );
  }
}
