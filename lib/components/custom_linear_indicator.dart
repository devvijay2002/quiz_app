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
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.grey.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child:ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: LinearProgressIndicator(
          value: totalQuestion == 0 ? 0 : currentQuestion / totalQuestion,
          backgroundColor: kPrimaryColor,
          valueColor: const AlwaysStoppedAnimation(kPrimaryColor),
          minHeight: 6,
        ),
      ),
    );
  }

  Widget _buildCountBox(String label, String count, bool active) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFE0F2F1) : const Color(0xFFF5F7FA),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label, style: const TextStyle(fontSize: 15, color: Colors.black)),
            const SizedBox(width: 10),
            Text(
              count,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: active ? kPrimaryColor : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}