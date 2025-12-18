import 'package:flutter/material.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';

import '../../../components/custom_linear_indicator.dart';
import '../../../constants/colors.dart';
import '../controller/assessment_controller.dart';


Widget buildPageWrapper(AssessmentController c, int pageIndex, String? question,Widget content) {
  return SingleChildScrollView(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Text("QA.${pageIndex+1}: ${question ?? 'Not Found'}", style: const TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          const SizedBox(height: 30),
          content,
          const SizedBox(height: 30),
        ],
      ),
    )
  );
}
