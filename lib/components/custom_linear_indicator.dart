import 'package:flutter/material.dart';

import '../constants/colors.dart';

class SectionProgressCard extends StatelessWidget {
  final String title;
  final String stepInfo;
  final int total;
  final int attempted;

  const SectionProgressCard({
    super.key,
    required this.title,
    required this.stepInfo,
    required this.total,
    required this.attempted,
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
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(color: Colors.black, fontSize: 14)),
              Text(stepInfo, style: const TextStyle(color: kPrimaryColor, fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : attempted / total,
              backgroundColor: kPrimaryColor,
              valueColor: const AlwaysStoppedAnimation(kPrimaryColor),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildCountBox("Total", total.toString(), false),
              const SizedBox(width: 12),
              _buildCountBox("Attempted", attempted.toString(), true),
            ],
          )
        ],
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