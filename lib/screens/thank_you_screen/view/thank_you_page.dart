import 'package:cio_instructions/constants/images.dart';
import 'package:cio_instructions/routes/routes.dart';
import 'package:cio_instructions/screens/dashboard/controller/controller/dashboard_controller.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../components/kcustom_button.dart';
import '../../../constants/colors.dart';
import '../../assessment/controller/assessment_controller.dart';

Widget thankYouScreen({required AssessmentController c,required PageController pageController,required BuildContext context,required DashboardController dashboardController}){
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24.0),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
       Spacer(),
        const SizedBox(height: 40),

        // Thank You Text
        Text(
          'Thank You!',
          style: TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.bold,
            color: kSecondaryColor,
            fontStyle: FontStyle.italic,
            fontFamily: GoogleFonts.baskervville().fontFamily,
            letterSpacing: 1.2,
          ),
        ),

        const SizedBox(height: 20),

        // Subtitle message
        const Text(
          "Thank You for your precious time.",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            height: 1.5,
          ),
        ),
        SizedBox(height: 30,),
        // Homepage Button with gradient and arrow
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            KCustomButton(
              horizontalPadding: 20,
              buttonText: 'Start Over',
              buttonColor: kSecondaryColor,
              iconChild: const Icon(
                Icons.arrow_forward,
                color: Colors.white,
                size: 20,
              ),
              radius: 8,
              verticalPadding: 8,
              textStyle: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
              onTap: () {
                c.initializeQuestions();
                c.currentPageIndex.value = 0;
                dashboardController.cleanDashboardController();
                Navigator.pushNamedAndRemoveUntil(context, Routes.dashboardScreen, (route) => false,);
              },
            ),
          ],
        ),
        Spacer()
      ],
    ),
  );
}
/*

class _ThankYouScreenState extends State<ThankYouScreen> {



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Spacer(),
              // Checkmark Icon with teal background
              Image.asset(thankYouIcon,
                height: 90,),

              const SizedBox(height: 40),

              // Thank You Text
              Text(
                'Thank You!',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: kSecondaryColor,
                  fontStyle: FontStyle.italic,
                  fontFamily: GoogleFonts.baskervville().fontFamily,
                  letterSpacing: 1.2,
                ),
              ),

              const SizedBox(height: 20),

              // Subtitle message
              const Text(
                'You\'ll get a callback from our health expert shortly',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 50),

              // Homepage Button with gradient and arrow
              */
/*SizedBox(
                width: 220,
                child: KCustomButton(
                  buttonText: 'Homepage',
                  buttonColor: kSecondaryColor,
                  iconChild: const Icon(
                    Icons.arrow_forward,
                    color: Colors.white,
                    size: 20,
                  ),
                  radius: 8,
                  verticalPadding: 10,
                  textStyle: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                  onTap: () {
                    homeController.currentIndex = 0;
                    Navigator.pushNamedAndRemoveUntil(context, Routes.homeView,(route) => false,);
                  },
                ),
              ),*//*


              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}*/
