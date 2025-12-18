import 'dart:convert'; // Required for jsonEncode/jsonDecode
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../local_storage/local_storage.dart';
import '../../../model/assessment_model.dart';


class AssessmentController extends GetxController {

  List<Map<String, dynamic>> questions = [];


  AssessmentModel data = AssessmentModel();


  var currentPageIndex = 0.obs;











  Map<String, int> getProgressForPage(int pageIndex) {
    log("getProgressForPage $pageIndex");
    int total = 0;
    int attempted = 0;

    // Logic matching the screenshots structure
    if (pageIndex == 0) { /// Demographics
      total = 2;
      if (data.dob != null) attempted++;
      if (data.gender != null) attempted++;
    } else if (pageIndex == 1 ||pageIndex == 2 || pageIndex == 3) { /// Physical 1 (Height/Weight) // Physical 2 (Waist/Hip) // Physical 3 // Vitals
      total = 3;
      if ((data.height != null && data.height!.isNotEmpty) && (data.weight != null && data.weight!.isNotEmpty)) attempted++;

      if ((data.waist != null && data.waist!.isNotEmpty) && (data.hip != null && data.hip!.isNotEmpty)) attempted++;

      if ((data.sysBp != null && data.sysBp!.isNotEmpty)
        && (data.heartRate != null && data.heartRate!.isNotEmpty)
       && (data.o2Sat != null && data.o2Sat!.isNotEmpty)
       && (data.glucose != null && data.glucose!.isNotEmpty)) {
        attempted++;
      }

    } else if (pageIndex >= 4 && pageIndex <= 13) { /// Lifestyle
      if(data.tobaccoStatus?.toLowerCase()=="current" && data.alcoholStatus?.toLowerCase()=="regular"){
        total = 16;
      }else if(data.tobaccoStatus?.toLowerCase()=="current"){
        total=14;
      }else if(data.alcoholStatus?.toLowerCase()=="regular"){
        total=13;
      } else{
        total=11;
      }
      if (data.fruitVegFreq != null) attempted++;
      if (data.fastFoodFreq != null) attempted++;
      if (data.sugarDrinkFreq != null) attempted++;
      if (data.saltIntake != null) attempted++;
      if (data.exerciseWeekly != null) attempted++;
      if (data.activityTypes.isNotEmpty) attempted++;
      attempted++; /// Intensity slider default
      if (data.tobaccoStatus != null) attempted++;
      if(data.tobaccoStatus?.toLowerCase()=='current'){
        if (data.tobaccoDuration != null) attempted++;
        if (data.tobaccoPerday != null) attempted++;
        if (data.tobaccoMode != null) attempted++;
      }
      if(data.alcoholStatus?.toLowerCase()=='regular'){
        if (data.alcoholConsumptionDuration != null) attempted++;
        if (data.alcoholPerweek != null) attempted++;
      }
      if (data.alcoholStatus != null) attempted++;
      if (data.sleepDuration != null) attempted++;
      if (data.sleepQuality != null) attempted++;
    } else if (pageIndex >=14 && pageIndex <=15) { /// Medical History
      total = 4;
      if (data.conditions.values.any((e) => e['status'] as bool)) attempted++;
      if (data.familyHeartHistory != null) attempted++;
      if (data.familyDiabetesHistory != null) attempted++;
      if (data.familyStrokeHistory != null) attempted++;
    }  else if (pageIndex == 16) { /// Mental
      total = 3;
      if (data.stressLevel != null) attempted++;
      if (data.depressionSymptoms != null) attempted++;
      attempted++; /// Mood slider default
    }
   log("HealthData for page $pageIndex: $data");
    return {'total': total, 'attempted': attempted};
  }



  void setInput(String field, String val) {
    switch (field) {
      case 'height': data.height = val; break;
      case 'weight': data.weight = val; break;
      case 'waist': data.waist = val; break;
      case 'hip': data.hip = val; break;
      case 'sys': data.sysBp = val; break;
      case 'dia': data.diaBp = val; break;
      case 'hr': data.heartRate = val; break;
      case 'o2': data.o2Sat = val; break;
      case 'gluc': data.glucose = val; break;
      case 'yrs_duration': data.tobaccoDuration = int.tryParse(val); break;
      case 'perday': data.tobaccoPerday = int.tryParse(val); break;
      case 'alc_yrsduration': data.alcoholConsumptionDuration = int.tryParse(val); break;
      case 'alc_perweek': data.alcoholPerweek = int.tryParse(val); break;
    }
    //saveData();
    update(['input_$field', 'progress_card', 'metrics_calc']);
  }

  void setChoice(String category, String val) {
    switch (category) {
      case 'veg': data.fruitVegFreq = val; break;
      case 'fast': data.fastFoodFreq = val; break;
      case 'sugar': data.sugarDrinkFreq = val; break;
      case 'salt': data.saltIntake = val; break;
      case 'exercise': data.exerciseWeekly = val; break;
      case 'tobacco':data.tobaccoStatus = val;break;
      case 'tobacco_mode': data.tobaccoMode = val; break;
      case 'alcohol': data.alcoholStatus = val; break;
      case 'sleep': data.sleepDuration = val; break;
      case 'sleepQ': data.sleepQuality = val; break;
      case 'stress': data.stressLevel = val; break;
      case 'depression': data.depressionSymptoms = val; break;
      case 'fam_heart': data.familyHeartHistory = val; break;
      case 'fam_dia': data.familyDiabetesHistory = val; break;
      case 'fam_stroke': data.familyStrokeHistory = val; break;
    }
   // saveData();
    update(['choice_$category', 'progress_card']);
  }



  var questionsList='''[
  {
    "id": 1,
    "type": "text_input",
    "question": "What is the primary goal of your IT strategy for the upcoming fiscal year?",
    "answer": "",
    "choices": []
  },
  {
    "id": 2,
    "type": "single_choice",
    "question": "Which cybersecurity framework is your organization currently aligned with?",
    "answer": "",
    "choices": [
      "NIST",
      "ISO 27001",
      "SOC 2",
      "None / In Progress"
    ]
  },
  {
    "id": 3,
    "type": "single_choice",
    "question": "What percentage of the IT budget is allocated to innovation versus maintenance?",
    "answer": "",
    "choices": [
      "Less than 10%",
      "10% - 30%",
      "30% - 50%",
      "More than 50%"
    ]
  },
  {
    "id": 4,
    "type": "text_input",
    "question": "Describe your current disaster recovery time objective (RTO).",
    "answer": "",
    "choices": []
  },
  {
    "id": 5,
    "type": "single_choice",
    "question": "How is the IT department structured regarding cloud adoption?",
    "answer": "",
    "choices": [
      "Fully On-Premise",
      "Hybrid Cloud",
      "Cloud First",
      "Cloud Native"
    ]
  },
  {
    "id": 6,
    "type": "multiple_choice",
    "question": "Which of the following emerging technologies are you piloting? (Select all that apply)",
    "answer": "",
    "choices": [
      "Generative AI / LLMs",
      "Blockchain",
      "IoT (Internet of Things)",
      "Edge Computing",
      "None"
    ]
  }
]''';

}