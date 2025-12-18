import 'package:flutter/material.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';

import '../../../components/custom_linear_indicator.dart';
import '../../../constants/colors.dart';
import '../controller/assessment_controller.dart';


Widget buildPageWrapper(AssessmentController c, int pageIndex, String question,Widget content) {
  return SingleChildScrollView(
    child: Column(
      children: [
        /// Progress Card specific to this section
        GetBuilder<AssessmentController>(
          id: 'progress_card',
          builder: (_) {
            final progress = c.getProgressForPage(pageIndex);
            return SectionProgressCard(
              totalQuestion: progress['total']??0,
              currentQuestion:  progress['current']??0,
            );
          },
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Text(question, style: const TextStyle(color: kPrimaryColor, fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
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
