import 'dart:developer';

import '../constants/api_routes.dart';
import 'base_api_service/base_api_service.dart';

class AssessmentAPI{
  static Future<bool> submitAssessData({required Map<String, dynamic> data}) async {
    try{
      final result = await BaseAPIService.getRequest(
        apiURL: submitAssessUrl,
        showErrorMsg: true,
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

}