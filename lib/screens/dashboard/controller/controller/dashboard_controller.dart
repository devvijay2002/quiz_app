import 'dart:developer';

import 'package:cio_instructions/model/cio_model.dart';
import 'package:cio_instructions/service/assessment_api.dart';
import 'package:cio_instructions/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

class DashboardController extends GetxController{
  CIOModel cioModel=CIOModel();

  // Text editing controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController companyController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController otpController = TextEditingController();



  // OTP state
  bool isOtpSent = false;
  bool isOtpVerified = false;
  bool isSendingOtp =false;
  bool isVerifyingOtp =false;
  bool isSubmitting =false;

  // Company list
  final List<String> companies = [
    'Tech Solutions Inc.',
    'Global Innovations Ltd.',
    'Digital Dynamics Corp.',
    'NextGen Technologies',
    'Smart Systems LLC',
    'Cloud Computing Co.',
    'AI Research Labs',
    'Cyber Security Solutions',
  ];

  // Update name
  void updateName(String value) {
    cioModel.name=value;
    update(['nameField']);
  }

  // Update company
 void updateCompany(String? value) {
    if (value != null) {
      cioModel.companyName=value;
    }
  }


  // Update mobile

  void updateMobile(String value) {
     cioModel.mobile=value;
    update(['mobileField', 'sendOtpButton']);
  }

  bool get isMobileValid => mobileController.text.length == 10;

  // Update OTP
  void updateOtp(String value) {
    otpController.text = value;
    update(['otpField']);
  }

  // Send OTP
  Future<void> sendOtp({required BuildContext context}) async {
    FocusScope.of(context).unfocus();
    if(isSendingOtp)return;
    if (mobileController.text.isEmpty || mobileController.text.length < 10) {
      Utils.showSnack(
         Get.context!,
        'Please enter a valid mobile number',
      );
      return;
    }
   log('sent otp called');

    try{
      isSendingOtp=true;
      update(['otpSection', 'sendOtpButton']);
     var result =await AssessmentAPI.sendOtp(mobile: mobileController.text.trim());
     if(result){
       isOtpSent = true;
     }else{
       isOtpSent = false;
     }
    }catch(e){
      log("error $e");
    }finally{
      isSendingOtp=false;
      update(['otpSection', 'sendOtpButton']);
    }
  }

  // Verify OTP
  Future<void> verifyOtp({required BuildContext context}) async {
    FocusScope.of(context).unfocus();
    if (otpController.text.isEmpty || otpController.text.length < 4) {

      return;
    }
    log('verify otp called');
    if(isVerifyingOtp)return;

     try{
       isVerifyingOtp=true;
       update(['otpSection']);
       // Simulate OTP verification (in real app, verify with backend)
       var result =await AssessmentAPI.verify(mobile: mobileController.text.trim(), otp: otpController.text.trim());
       if(result){
         isOtpVerified = true;
         cioModel.name = nameController.text.trim();
         cioModel.companyName = companyController.text.trim();
         cioModel.mobile = mobileController.text.trim();
       }
     }catch(e) {
     log("error $e");
     }finally {
       isVerifyingOtp = false;
       update(['otpSection', 'sendOtpButton', 'mobileField', 'successMessage']);
     }


  }

  // Reset OTP state
  void resetOtp() {
    FocusScope.of(Get.context!).unfocus();
    isOtpSent = false;
    isOtpVerified = false;
    otpController.text = '';
    update(['otpSection', 'sendOtpButton', 'mobileField', 'successMessage']);
  }


  void cleanDashboardController({bool isUpdate=false}){

    isOtpSent = false;
    isOtpVerified = false;
    cioModel=CIOModel();

    // Clear text editing controllers
    nameController.clear();
    companyController.clear();
    mobileController.clear();
    otpController.clear();

    if(isUpdate){
      update(['nameField', 'companyDropdown', 'mobileField', 'otpSection', 'sendOtpButton', 'successMessage', 'otpField']);
    }
  }

  @override
  void onClose() {
    // Dispose controllers when the controller is destroyed
    nameController.dispose();
    companyController.dispose();
    mobileController.dispose();
    otpController.dispose();
    super.onClose();
  }
}