import 'dart:convert';
import 'dart:developer';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/assessment_model.dart';

class LocalStorageData {

  static const String _assessmentSuffix = "-assessmentModel";

  /// Save Assessment Data
  static Future<void> saveAssessmentData({
    required String patientId,
    required AssessmentModel assessmentModel,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String assessmentModelString =
      jsonEncode(assessmentModel.toJson());

      await prefs.setString(
        "$patientId$_assessmentSuffix",
        assessmentModelString,
      );

      log("AssessmentModel saved successfully");
    } catch (e) {
      log("Error saving AssessmentModel: ${e.toString()}");
    }
  }

  /// Get Assessment Data
  static Future<AssessmentModel?> getAssessmentData({
    required String patientId,
  }) async {
    try {
      log("Getting AssessmentModel from local storage");

      final prefs = await SharedPreferences.getInstance();
      final String? assessmentModelString =
      prefs.getString("$patientId$_assessmentSuffix");

      if (assessmentModelString != null) {
        final Map<String, dynamic> assessmentModelMap =
        jsonDecode(assessmentModelString);
        return AssessmentModel.fromJson(assessmentModelMap);
      }
      return null;
    } catch (e) {
      log("Error getting AssessmentModel: ${e.toString()}");
      return null;
    }
  }

  /// Clear Assessment Data
  static Future<void> clearAssessmentData({
    required String patientId,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove("$patientId$_assessmentSuffix");

      log("AssessmentModel cleared successfully");
    } catch (e) {
      log("Error clearing AssessmentModel: ${e.toString()}");
    }
  }
}
