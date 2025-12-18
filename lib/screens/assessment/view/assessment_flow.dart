

import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';


import '../../../components/custom_selection.dart';
import '../../../components/global_app_bar.dart';
import '../../../components/input_field.dart';

import '../../../constants/colors.dart';
import '../../../utils/utils.dart';
import '../widgets/page_wrapper.dart';
import '../../../model/assessment_model.dart';
import '../controller/assessment_controller.dart';


class AssessmentScreen extends StatefulWidget {
  final bool? isReassess;
  const AssessmentScreen({super.key, this.isReassess=false});

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  late final PageController pageController;

  final AssessmentController c = Get.find<AssessmentController>();




  Future<void> _initializeController() async {

    c.currentPageIndex.value=0;
    c.data=AssessmentModel();
    pageController = PageController(initialPage: c.currentPageIndex.value);

  }



  /// --- Navigation Logic ---
  void nextPage()async {
    log("CurrentPage Index== ${c.currentPageIndex.value}");
    FocusScope.of(context).unfocus();
    if (c.currentPageIndex.value == 1) {


      bool isHeightInvalid = c.data.height == null || c.data.height.toString().isEmpty;
      bool isWeightInvalid = c.data.weight == null || c.data.weight.toString().isEmpty;

      if (isHeightInvalid || isWeightInvalid) {
        Utils.showSnack(context, "Please enter height and weight");
        return;
      }
    }
    if (c.currentPageIndex.value < 17) {
      c.currentPageIndex.value++;
      pageController.animateToPage(
        c.currentPageIndex.value,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      c.update(['header', 'progress_card']);

    }else{

    }
  }

  void prevPage() {
    if (c.currentPageIndex.value > 0) {
      c.currentPageIndex.value--;
      pageController.animateToPage(
        c.currentPageIndex.value,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );

      c.update(['header', 'progress_card']);
    } else {
      Get.back();
    }
  }


  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {


    return Scaffold(
      appBar: GlobalAppBar(title: "CIO Instructions",isShowLeadingIcon: false,),
      body: SafeArea(
        child: Column(
          children: [


              /// --- SCROLLABLE CONTENT ---
              Expanded(
                child: GetBuilder<AssessmentController>(
                  id: 'page_wrapper',
                  builder: (_) {
                    return PageView(
                      controller: pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                      _pagePhysical3(c),
                      _pageLifestyleDiet1(c),
                      _pageSummary(c),
                    ],
                   );
                  }
                ),
            ),

            /// --- BOTTOM NAV ---
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15,vertical: 20),
              decoration: const BoxDecoration(
                color: Colors.transparent,
                border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: prevPage,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        backgroundColor: Colors.grey.shade300,
                        side: BorderSide(color: Colors.grey.shade500)
                      ),
                      child: const Text("Previous", style: TextStyle(color: Colors.black)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: nextPage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Text("Next", style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),

    );
  }

  /// PAGE BUILDERS
  // ---------------------------------------------------------------------------


  IconData _getIconForPage(int index) {
    if (index == 0) return Icons.person_outline;
    if (index <= 3) return Icons.monitor_weight_outlined;
    if (index <= 6) return Icons.restaurant_menu;
    if (index <= 8) return Icons.directions_run;
    if (index <= 10) return Icons.smoke_free; // Tobacco/Alcohol
    if (index == 11) return Icons.bedtime;
    if (index == 12) return Icons.medical_services_outlined;
    if (index == 13) return Icons.family_restroom;
    return Icons.psychology;
  }






  /// --- 4. Physical 3 Vitals ---
  Widget _pagePhysical3(AssessmentController c) {
    return buildPageWrapper(c, 3, "Vital Signs", "Optional: Add your recent measurements", GetBuilder<AssessmentController>(
      id: 'input_sys',
      builder: (_) => Column(
      children: [
        Row(children: [
          Expanded(child: InputField(label: "Systolic BP", hint: "e.g, 120", onChanged: (v) => c.setInput('sys', v), initialValue: c.data.sysBp)),
          const SizedBox(width: 16),
          Expanded(child: InputField(label: "Diastolic BP", hint: "e.g, 80", onChanged: (v) => c.setInput('dia', v), initialValue: c.data.diaBp)),
        ]),
        InputField(label: "Resting Heart Rate", hint: "e.g., 72", suffix: "bpm", onChanged: (v) => c.setInput('hr', v), initialValue: c.data.heartRate),
        InputField(label: "Oxygen Saturation", hint: "e.g., 98", suffix: "%", onChanged: (v) => c.setInput('o2', v), initialValue: c.data.o2Sat),
        InputField(label: "Fasting Blood Glucose", hint: "e.g., 90", suffix: "mg/dL", onChanged: (v) => c.setInput('gluc', v), initialValue: c.data.glucose),
      ],
    )), "Physical Parameters", "3/3");
  }

  /// --- 5. Lifestyle Diet 1 ---
  Widget _pageLifestyleDiet1(AssessmentController c) {
    return buildPageWrapper(c, 4, "Diet & Nutrition", "Tell us about your eating habits", GetBuilder<AssessmentController>(
      id: 'choice_veg',
      builder: (_) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("How often do you consume fruits/vegetables?", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          const SizedBox(height: 16),
          SelectionCard(label: "Daily", isSelected: c.data.fruitVegFreq == "Daily", onTap: () => c.setChoice('veg', "Daily")),
          SelectionCard(label: "3-5 times/week", isSelected: c.data.fruitVegFreq == "3-5", onTap: () => c.setChoice('veg', "3-5")),
          SelectionCard(label: "Rarely", isSelected: c.data.fruitVegFreq == "Rarely", onTap: () => c.setChoice('veg', "Rarely")),
        ],
      ),
    ), "Lifestyle Habits", "1/10");
  }

/// assessment summary
  Widget _pageSummary(AssessmentController c) {

    return GetBuilder<AssessmentController>(
      builder: (_) {
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Header
                const SizedBox(height: 20),
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: kPrimaryColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_outline,
                    size: 60,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  "CIO Instruction Completed",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: kPrimaryColor,
                  ),
                ),

              ],
            ),
          ),
        );
      }
    );
  }

}

