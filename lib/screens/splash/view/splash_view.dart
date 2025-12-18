import 'package:cio_instructions/constants/colors.dart';
import 'package:cio_instructions/routes/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
    Navigator.pushNamedAndRemoveUntil(context, Routes.dashboardScreen, (route) => false);
  }
  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle.light,
    );

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: kPrimaryGradient
        ),
        child: Center(child: Text("CIO Instructions",style: TextStyle(fontSize: 17,fontWeight: FontWeight.bold,letterSpacing: 2 ,color: Colors.white),),),
      )
    );
  }
}
