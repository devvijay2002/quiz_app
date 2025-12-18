import 'package:cio_instructions/routes/routes.dart';
import 'package:flutter/material.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    initializeRoute();
    super.initState();
  }
  Future<void> initializeRoute()async{
    await Future.delayed(const Duration(seconds: 2));
    Navigator.pushNamedAndRemoveUntil(context, Routes.assessmentScreen, (route) => false);
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text("splash"),),
    );
  }
}
