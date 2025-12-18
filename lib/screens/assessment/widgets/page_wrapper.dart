import 'package:flutter/material.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';

import '../../../components/custom_linear_indicator.dart';
import '../../../constants/colors.dart';
import '../controller/assessment_controller.dart';


Widget buildPageWrapper(AssessmentController c, int pageIndex, String title, String subTitle, Widget content, String sectionName, String stepInfo) {
  return SingleChildScrollView(
    child: Column(
      children: [
        /// Progress Card specific to this section
        GetBuilder<AssessmentController>(
          id: 'progress_card',
          builder: (_) {
            final progress = c.getProgressForPage(pageIndex);
            return SectionProgressCard(
              title: sectionName,
              stepInfo: stepInfo,
              total: progress['total']!,
              attempted: progress['attempted']!,
            );
          },
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Text(title, style: const TextStyle(color: kPrimaryColor, fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(subTitle, textAlign: TextAlign.center, style:  TextStyle(fontSize: 17,  color: Colors.black87.withAlpha(170) )),
              const SizedBox(height: 30),
              content,
              const SizedBox(height: 30),
            ],
          ),
        ),

      ],
    ),
  );
}
