import 'package:cio_instructions/screens/assessment/controller/assessment_controller.dart';
import 'package:cio_instructions/screens/dashboard/controller/controller/dashboard_controller.dart';
import 'package:get/get.dart';

class AppBindings extends Bindings{
  @override
  void dependencies() {
   Get.put(AssessmentController(),permanent: true);
   Get.put(DashboardController(),permanent: true);
  }

}