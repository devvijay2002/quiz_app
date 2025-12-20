import 'dart:convert'; // Required for jsonEncode/jsonDecode
import 'dart:developer';
import 'package:cio_instructions/model/QuestionsModel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../local_storage/local_storage.dart';
import '../../../service/assessment_api.dart';



class AssessmentController extends GetxController {

  List<QuestionsModel> questions = [];




  var currentPageIndex = 0.obs;






   @override
  void onInit() {
     initializeRawQuestions();
    super.onInit();
  }

  void initializeQuestions() async {
    questions.clear();
    questions = _rawQuestionsList.map((e) => e.copyWith()).toList();
    update(['page_wrapper']);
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



  List<QuestionsModel> get rawQuestions => _rawQuestionsList;

  set setRawQuestions(List<QuestionsModel> value) {
    _rawQuestionsList = value;
  }

  List<QuestionsModel> _rawQuestionsList=[];


  Future<void> initializeRawQuestions()async{
    try{
      if(rawQuestions.isEmpty){
        List<QuestionsModel> questions = await AssessmentAPI.getQuestions();
        if(questions.isNotEmpty){
          _rawQuestionsList=questions;
          initializeQuestions();
        }else{
          log("error while getting question");
        }
      }
      log("already have raw questions");
    }catch(e){
      log("something went wrong ${e.toString()}");
    }
  }

}