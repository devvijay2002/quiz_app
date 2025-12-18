import 'package:flutter/material.dart';

import '../constants/colors.dart';

class SectionProgressCard extends StatelessWidget {
  final int totalQuestion;
  final int currentQuestion;
  const SectionProgressCard({
    super.key,
    required this.totalQuestion,
    required this.currentQuestion,
  });

  @override
  Widget build(BuildContext context) {
    return  Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.grey.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child:Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: totalQuestion == 0 ? 0 : currentQuestion / totalQuestion,
                backgroundColor: kSecondaryColor,
                valueColor: const AlwaysStoppedAnimation(kPrimaryColor),
                minHeight: 10,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text("$currentQuestion / $totalQuestion ",style: TextStyle(color: kPrimaryColor,fontWeight: FontWeight.bold,fontSize: 16),)
        ],
      ),
    );
  }


}