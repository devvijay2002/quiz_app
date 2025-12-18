import 'dart:developer';
import 'dart:io';
import 'package:cio_instructions/routes/routes.dart';
import 'package:cio_instructions/screens/assessment/view/assessment_flow.dart';
import 'package:cio_instructions/screens/dashboard/view/dashboard_view.dart';
import 'package:cio_instructions/screens/thank_you_screen/view/thank_you_page.dart';
import 'package:flutter/cupertino.dart';
import '../screens/splash/view/splash_view.dart';
import 'fade_route_transition.dart';


class RouteGenerator {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    // ignore: unused_local_variable
    Map<String, dynamic> arguments = <String, dynamic>{};


    if (settings.arguments != null) {
      arguments = settings.arguments as Map<String, dynamic>;
    }

    log(settings.name ?? "Null Route Name");

    ///Helper to navigate from router
    navigateToScreen({required RouteSettings settings, required Widget route}) {

      if (Platform.isIOS) {
        return CupertinoPageRoute(builder: (_) => route);
      }
      return FadeRoute(settings: settings, route: route);
    }


    switch (settings.name) {
      case "/":
        return navigateToScreen(
          settings: settings,
          route: const SplashView(),
        );
        case Routes.assessmentScreen:
        return navigateToScreen(
          settings: settings,
          route: const AssessmentScreen(),
        );

      case Routes.dashboardScreen:
        return navigateToScreen(
          settings: settings,
          route: const DashboardView(),
        );
      default:
        return FadeRoute(
          settings: settings,
          route: const SplashView(),
        );
    }
  }
}
