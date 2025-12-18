import 'dart:convert'; // Required for jsonEncode/jsonDecode
import 'dart:developer';
import 'package:cio_instructions/model/QuestionsModel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../local_storage/local_storage.dart';



class AssessmentController extends GetxController {

  List<QuestionsModel> questions = [];




  var currentPageIndex = 0.obs;






   @override
  void onInit() {
     initializeQuestions();
    super.onInit();
  }

  void initializeQuestions() async {
     questions.clear();
     questions= _questionsList.isEmpty?[]:(jsonDecode(_questionsList) as List<dynamic>).map((e) => QuestionsModel.fromJson(e)).toList();
  }




  Map<String, int> getProgressForPage(int pageIndex) {
    log("getProgressForPage $pageIndex");
    int total = 0;
    int attempted = 0;

    total = questions.length;
    attempted =pageIndex+1;

    return {'total': total, 'current': attempted};
  }



  void setInput(String val,quesIndex) {
    questions[quesIndex].answer=val;
    update(['page_wrapper']);
  }

/*  void setChoice(String category, String val) {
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
  }*/



  final _questionsList='''[
  {
    "id": 1,
    "type": "text_input",
    "question": "What is the primary goal of your IT strategy for the upcoming fiscal year?",
    "answer": "",
    "icon":"",
    "choices": []
  },
  {
    "id": 2,
    "type": "single_choice",
    "question": "Which cybersecurity framework is your organization currently aligned with?",
    "answer": "",
    "icon":"",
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
    "icon":"",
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
    "icon":"",
    "choices": []
  },
  {
    "id": 5,
    "type": "single_choice",
    "question": "How is the IT department structured regarding cloud adoption?",
    "answer": "",
    "icon":"",
    "choices": [
      "Fully On-Premise",
      "Hybrid Cloud",
      "Cloud First",
      "Cloud Native"
    ]
  },
  {
    "id": 6,
    "type": "single_choice",
    "question": "Which of the following emerging technologies are you piloting? (Select all that apply)",
    "answer": "",
    "icon":"",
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