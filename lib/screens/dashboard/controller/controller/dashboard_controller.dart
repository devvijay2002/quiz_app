import 'dart:developer';

import 'package:cio_instructions/model/cio_model.dart';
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

  // Form fields
  String name = '';
  String selectedCompany = '';
  String mobile = '';
  String otp = '';

  // OTP state
  bool isOtpSent = false;
  bool isOtpVerified = false;
  bool isSendingOtp =false;
  bool isVerifyingOtp =false;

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
    name = value;
    update(['nameField']);
  }

  // Update company
  void updateCompany(String? value) {
    if (value != null) {
      selectedCompany = value;
      update(['companyDropdown']);
    }
  }

  // Update mobile

  void updateMobile(String value) {
    mobile = value;
    name = value; // Keep your existing logic if needed
    update(['mobileField', 'sendOtpButton']); // Update both mobile field and button
  }

  bool get isMobileValid => mobile.length == 10;

  // Update OTP
  void updateOtp(String value) {
    otp = value;
    update(['otpField']);
  }

  // Send OTP
  Future<void> sendOtp({required BuildContext context}) async {
    FocusScope.of(context).unfocus();
    if(isSendingOtp)return;
    if (mobile.isEmpty || mobile.length < 10) {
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
      await Future.delayed(const Duration(seconds: 1));
      isOtpSent = true;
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
    if (otp.isEmpty || otp.length < 4) {

      return;
    }
    log('verify otp called');
    if(isVerifyingOtp)return;

     try{
       isVerifyingOtp=true;
       update(['otpSection']);
       // Simulate OTP verification (in real app, verify with backend)
       await Future.delayed(const Duration(seconds: 5));

       // For demo, accept any 4-6 digit OTP
       if (otp.length >= 4) {
         isOtpVerified = true;

         // Save to CIO Model
         cioModel = CIOModel(
           name: name,
           companyName: selectedCompany,
           mobile: mobile,
         );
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
    otp = '';
    update(['otpSection', 'sendOtpButton', 'mobileField', 'successMessage']);
  }


  void cleanDashboardController({bool isUpdate=false}){
    name = '';
    selectedCompany = '';
    mobile = '';
    otp = '';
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