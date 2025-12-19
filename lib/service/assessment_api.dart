import 'dart:developer';

import 'package:cio_instructions/model/QuestionsModel.dart';

import '../constants/api_routes.dart';
import 'base_api_service/base_api_service.dart';

class AssessmentAPI{
  static Future<bool> submitAssessData({
    required String name,
    required String mobile,
    required String otp,
    required String companyName,
    required List<QuestionsModel> questions
  }) async {
    try{




      final result = await BaseAPIService.postRequest(
        apiURL: submitAssessUrl,
        data: {
          "first_name":name,
          "mobile":mobile,
          "otp":otp,
          "companyName":companyName,
          "form_submission":  questions,
         },
          showErrorMsg: true,
          showSuccessMsg: false,

        header: {
         ...headerJson
        }
      );
      if (result['success']) {
        log("SUCCESS DATA: ${result['data']}");
        return true;
      } else {
        log("ERROR MESSAGE: ${result['message']}");
        return false;
      }
    }catch(e){
      log("error $e");
      return false;
    }
  }


  static Future<bool> sendOtp({
    required String mobile,
  }) async {
    try{
      final result = await BaseAPIService.postRequest(
        apiURL: sendOtoUrl,
        data:{
          "mobile": mobile
        },
          showErrorMsg: true,
          showSuccessMsg: false,
        header: {
         ...headerJson
        }
      );
      if (result['success']) {
        log("SUCCESS DATA: ${result['data']}");
        return true;
      } else {
        log("ERROR MESSAGE: ${result['message']}");
        return false;
      }
    }catch(e){
      log("error $e");
      return false;
    }
  }

  static Future<bool>  verify({
    required String mobile,
    required String otp,

  }) async {
    try{
      final result = await BaseAPIService.postRequest(
          apiURL: submitAssessUrl,
          data: {
            "mobile":mobile,
            "otp":otp
          },
          showErrorMsg: true,
          showSuccessMsg: false,
          header: {
            ...headerJson
          }
      );
      if (result['success']) {
        log("SUCCESS DATA: ${result['data']}");
        return true;
      } else {
        log("ERROR MESSAGE: ${result['message']}");
        return false;
      }
    }catch(e){
      log("error $e");
      return false;
    }
  }



  static Future<List<QuestionsModel>>  getQuestions() async {
    try{
      final result = await BaseAPIService.getRequest(
          apiURL: questionsListUrl,
          showErrorMsg: true,
          showSuccessMsg: false,
          header: {
            ...headerJson
          }
      );
      if (result['success']) {
        log("SUCCESS DATA: ${result['data']}");
        List<QuestionsModel> questions =[];
        for(var question in result['data']['Data'] as List){
          questions.add(QuestionsModel.fromJson(question));
        }
        return questions;
      } else {
        log("ERROR MESSAGE: ${result['message']}");
        return [];
      }
    }catch(e){
      log("error $e");
      return [];
    }
  }



}