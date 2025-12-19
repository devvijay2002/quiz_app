import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:get/get.dart';

import 'package:http/http.dart' as http;
import '../../utils/utils.dart';


class BaseAPIService {


  // GET Method
  static Future<dynamic> getRequest({required String apiURL, Map<String,String>? header,bool showErrorMsg =true,bool showSuccessMsg=true}) async {
    final url = Uri.parse(apiURL);
    log("This is url :$url");
    try {
      final response = await http.get(
          url,
          headers: header
      ).timeout(const Duration(seconds: 50));
      return handleResponse(response: response,showErrorMsg: showErrorMsg, showSuccessMsg: showSuccessMsg,);
    } on SocketException {
    log('socket exception');
    } on FormatException {
     log('formate exception');
    } on TimeoutException {
      log('timeout');
    }catch (e) {
      Utils.showSnack(
        Get.context,
      returnExceptionMsg(e.toString()),

      );
    }
  }

  // POST Method
  static Future<dynamic> postRequest({ required String apiURL, Map<String, dynamic>? data,Map<String,String>? header,bool? showErrorMsg=true,bool? showSuccessMsg=true}) async {
    final url = Uri.parse(apiURL);
    log("This is url :$url");
    log("this is request body :$data");
    log("this is request header :$header");
    try {

      final response = await http.post(
        url,
        headers: header,
        body: json.encode(data),
      ).timeout(const Duration(seconds: 15));
      return handleResponse(response: response,showErrorMsg: showErrorMsg, showSuccessMsg: showSuccessMsg);
    } on SocketException {
    log('socket exception');
    } on FormatException {
     log('formate exception');
    } on TimeoutException {
    log('timeout');
    } catch (e) {
      Utils.showSnack(
        Get.context,
         returnExceptionMsg(e.toString()),

      );
    }
  }


  // POST Method
  static Future<dynamic> postWithImageRequest({ required String apiURL, Map<String, String>? data,Map<String,String>? header,bool? showErrorMsg=true,bool? showSuccessMsg=true,required String imagePath}) async {
    final url = Uri.parse(apiURL);
    log("This is url :$url");
    try {
      var request = http.MultipartRequest('POST', url);
      request.fields.addAll(data!);
      request.files.add(await http.MultipartFile.fromPath('profile_image', imagePath));
      request.headers.addAll(header!);

      var response = await request.send();
      var responseString = await response.stream.bytesToString();
      log("Raw Response: $responseString");

      var responseBody = jsonDecode(await response.stream.bytesToString());
      log("responseBody11 :$responseBody");
      return handleResponse(response: responseBody,showErrorMsg: showErrorMsg, showSuccessMsg: showSuccessMsg);
    } on SocketException {
     log('socket exception');
    } on FormatException {
      log('formate exception');

    } on TimeoutException {
      log('timeout');

    } catch (e) {
      Utils.showSnack(
        Get.context,
         returnExceptionMsg(e.toString()),

      );
    }
  }

  // PUT Method
  static Future<dynamic> putRequest({required String apiURL,required Map<String, dynamic> data,bool? showErrorMsg=true,bool? showSuccessMsg=true}) async {
    final url = Uri.parse(apiURL);
    log("This is url :$url");
    try {
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(data),
      ).timeout(const Duration(seconds: 15));
      return handleResponse(response: response,showErrorMsg: showErrorMsg, showSuccessMsg: showSuccessMsg);
    } on SocketException {
     log('socket exception');
    } on FormatException {
     log('formate exception');
    }on TimeoutException {
     log('timeout');
    } catch (e) {
      Utils.showSnack(
        Get.context,
        returnExceptionMsg(e.toString()),
      );
    }
  }

  // DELETE Method
  static Future<void> deleteRequest({required String apiURL,bool? showErrorMsg=true,bool? showSuccessMsg=true}) async {
    final url = Uri.parse(apiURL);
    log("This is url :$url");
    try {
      final response = await http.delete(url).timeout(const Duration(seconds: 15));
       var result= handleResponse(response: response,showErrorMsg: showErrorMsg, showSuccessMsg: showSuccessMsg);
       return result['success'];
    } on SocketException catch (e){
    log('socket exception $e');
    } on FormatException catch (e) {
     log('formate exception $e');
    } on TimeoutException catch(e) {
     log('timeout $e');
    }catch (e) {
      Utils.showSnack(
        Get.context,
        returnExceptionMsg(e.toString()),
      );
    }
  }

  // Private method to handle API responses

  static Map<String, dynamic> handleResponse({
    required http.Response response,
     bool? showErrorMsg =false,

     bool? showSuccessMsg=false,
  }) {
    log("Status Code : ${response.statusCode}");
    log("RespBody : ${response.body}");

    Map<String, dynamic> body = {};
    try {
      body = json.decode(response.body);
    } catch (_) {}

    final message = body['message'] ?? "Something went wrong";

    if ((response.statusCode == 200 || response.statusCode == 201) && showSuccessMsg! && message.isNotEmpty) {
      log('showing success msg');
      Utils.showSnack(Get.context, message);
    }else if (response.statusCode != 200 && response.statusCode != 201 && showErrorMsg! && message.isNotEmpty) {
      log("showing error msg");
      Utils.showSnack(Get.context, message);
    }
    return {
      "success": response.statusCode == 200 || response.statusCode == 201,
      "statusCode": response.statusCode,
      "message": message,
      "data": body['data'] ?? body,
    };
  }

  static String returnExceptionMsg(String exception){
    var errorMessage = exception.toString().replaceFirst('Exception: ', '');
    return errorMessage;
  }
}


