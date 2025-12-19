import 'dart:convert';
import 'dart:developer';

import 'package:cio_instructions/components/kcustom_button.dart';
import 'package:cio_instructions/model/QuestionsModel.dart';
import 'package:cio_instructions/routes/routes.dart';
import 'package:cio_instructions/screens/assessment/controller/assessment_controller.dart';
import 'package:cio_instructions/screens/dashboard/controller/controller/dashboard_controller.dart';
import 'package:cio_instructions/service/assessment_api.dart';
import 'package:cio_instructions/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../constants/colors.dart';



class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  final DashboardController controller = Get.find<DashboardController>();
  final AssessmentController assessmentController = Get.find<AssessmentController>();

  Future<bool?> _showExitDialog() async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Confirm Exit", style: TextStyle(fontWeight: FontWeight.bold, color: kDeepPurple)),
        content: const Text("Are you sure you want to exit the app?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("No", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: kNeonPurple,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => SystemNavigator.pop(),
            child: const Text("Exit", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }


  @override
  void initState() {
    super.initState();
    initializeRawQuestions();
  }

  Future<void> initializeRawQuestions()async{
    try{
      if(assessmentController.rawQuestions.isEmpty){
        List<QuestionsModel> questions = await AssessmentAPI.getQuestions();
        if(questions.isNotEmpty){
          assessmentController.setRawQuestions=questions;
          assessmentController.initializeQuestions();
        }else{
        log("error while getting question");
        }
      }
      log("already have raw questions");
    }catch(e){
      log("something went wrong ${e.toString()}");
    }
  }


  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _showExitDialog() ?? false;
        if (shouldPop && context.mounted) {
          SystemNavigator.pop();
        }
      },
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          backgroundColor: kLightPurpleBg,
          body: SingleChildScrollView(
            child: Column(
              children: [
                // 1. Attractive Header Section
                _buildHeader(),

                // 2. The Form Card (Overlapping the header)
                Transform.translate(
                  offset: const Offset(0, -60), // Pull up to overlap
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: kNeonPurple.withOpacity(0.15),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Welcome Details",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey[800],
                                ),
                              ),
                              GetBuilder<DashboardController>(
                                id: 'otpSection',
                                builder: (controller) {
                                  if(controller.isOtpVerified){
                                    return TextButton(
                                      onPressed: () {
                                        controller.cleanDashboardController(isUpdate: true);
                                      },
                                        child: Text(
                                          "Clear",
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.red.shade700,),
                                      ),
                                    );
                                  }
                                 return SizedBox();
                                }
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          _buildNameField(),
                          const SizedBox(height: 20),
                          _buildCompanyDropdown(),
                          const SizedBox(height: 20),
                          _buildMobileFieldWithOtp(),
                          const SizedBox(height: 20),

                     /*     GetBuilder<DashboardController>(
                            id: 'otpSection',
                            builder: (ctrl) {
                              if (ctrl.isOtpSent && !ctrl.isOtpVerified) {
                                return _buildOtpField(ctr: ctrl);
                              }
                              return const SizedBox.shrink();
                            },
                          ),*/

                          GetBuilder<DashboardController>(
                            id: 'successMessage',
                            builder: (ctrl) {
                              if (ctrl.isOtpVerified) {
                                return _buildSuccessMessage();
                              }
                              return const SizedBox.shrink();
                            },
                          ),

                          const SizedBox(height: 30),

                          SizedBox(
                            width: double.infinity,
                            child: GetBuilder<DashboardController>(
                              id: 'nextButton',
                              builder: (_) {
                                return ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: controller.isSubmitting?Colors.grey[200]:kNeonPurple,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    elevation: 4,
                                    shadowColor: kNeonPurple.withOpacity(0.4),
                                  ),
                                  onPressed: ()async {
                                    FocusScope.of(context).unfocus();
                                    if(controller.isSubmitting)return;
                                    if (controller.mobileController.text.isEmpty) {
                                      Utils.showSnack(context, "Please enter mobile number");
                                      return;
                                    }

                                    try{
                                      controller.isSubmitting=true;
                                      controller.update(['nextButton']);

                                      var result =await AssessmentAPI.submitAssessData(
                                          name: controller.nameController.text,
                                          mobile: controller.mobileController.text,
                                          otp: controller.otpController.text.trim(),
                                          companyName: controller.companyController.text,
                                          questions: []);
                                      if(result){
                                        Navigator.pushNamed(context, Routes.assessmentScreen);
                                      }
                                    }catch(e){
                                      log("error # $e");
                                      Utils.showSnack(context, e.toString());
                                    }finally{
                                      controller.isSubmitting=false;
                                      controller.update(['nextButton']);
                                    }
                                  },
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                       Text(
                                        "Next Step",
                                        style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color:controller.isSubmitting?Colors.black87: Colors.white
                                        ),
                                      ),

                                      SizedBox(width: 10,),
                                      if(controller.isSubmitting)...[
                                        SizedBox(height: 20,width: 20,
                                        child: CircularProgressIndicator(strokeWidth: 2,),)
                                      ]
                                    ],
                                  ),
                                );
                              }
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- Header Builder ---
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      height: 230,
      decoration: const BoxDecoration(
        gradient:kPrimaryGradient,
      ),
      child: Stack(
        children: [
          // Decorative circle 1
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Decorative circle 2
          Positioned(
            bottom: 40,
            left: -30,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 60.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      "Let's Play",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Fill your details to begin",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                      ),

                    ),
                  ],
                ),
                // Initials Circle
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: Colors.white24,
                    shape: BoxShape.circle,
                  ),
                  child: const CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white,
                    child: Text(
                      "CIO",
                      style: TextStyle(
                          color: kNeonPurple,
                          fontWeight: FontWeight.bold
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Name Field
  Widget _buildNameField() {
    return _buildLabeledField(
      label: 'Name',
      isRequired: false,
      child: _buildTextField(
        hint: 'Enter your name',
        controller: controller.nameController,
        onChanged: controller.updateName,
      ),
    );
  }

  /// Company Field
  Widget _buildCompanyDropdown() {
    return _buildLabeledField(
      label: 'Company Name',
      isRequired: false,
      child: _buildTextField(
        hint: 'Enter Company Name',
        controller: controller.companyController,
        onChanged: controller.updateCompany,
      ),
    );
  }

  // Mobile & OTP
  Widget _buildMobileFieldWithOtp() {
    return _buildLabeledField(
      label: 'Mobile Number',
      isRequired: false,
      child: Row(
        children: [
          Expanded(
            child: GetBuilder<DashboardController>(
              id: 'mobileField',
              builder: (ctrl) => _buildTextField(
                hint: '10-digit mobile',
                inputType: TextInputType.phone,
               // isEnabled: !ctrl.isOtpVerified,
                controller: controller.mobileController,
                onChanged:(value) =>  controller.updateMobile(value),
                formatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
              ),
            ),
          ),
         /* const SizedBox(width: 12),
          GetBuilder<DashboardController>(
            id: 'sendOtpButton',
            builder: (ctrl) {
              if (ctrl.isOtpVerified) {
                return Container(
                  height: 52,
                  width: 52,
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.green),
                  ),
                  child: const Icon(Icons.check, color: Colors.green),
                );
              }
              return SizedBox(
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ctrl.isMobileValid && !ctrl.isSendingOtp ? kNeonPurple : Colors.grey[200],
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  onPressed:() =>  ctrl.isMobileValid ? controller.sendOtp(context: context) : null,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ctrl.isSendingOtp ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: Center(child: CircularProgressIndicator(color: Colors.black87,strokeWidth: 2),))
                        : Text(ctrl.isOtpSent ? "Resend" : "Send",style: TextStyle( color:  ctrl.isMobileValid && !ctrl.isSendingOtp ? Colors.white : Colors.black87),),

                    ],
                  ),
                ),
              );
            },
          ),*/
        ],
      ),
    );
  }

  Widget _buildOtpField({required DashboardController ctr}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Verification Code',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                hint: '******',
                inputType: TextInputType.number,
                controller: controller.otpController,
                onChanged: controller.updateOtp,
                formatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                textAlign: TextAlign.center,
                letterSpacing: 2.0,
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: ctr.isVerifyingOtp?Colors.grey[300]:kNeonPurple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => controller.verifyOtp(context: context),
                child: ctr.isVerifyingOtp?SizedBox(height: 20,width: 20,child: CircularProgressIndicator(color: Colors.black87,strokeWidth: 2,),):const Text("Verify"),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  // --- Helper Widgets for Consistency ---

  Widget _buildLabeledField({required String label, required bool isRequired, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87)),
            if (isRequired) const Text(' *', style: TextStyle(color: Colors.red)),
          ],
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }

  Widget _buildTextField({
    required String hint,
    TextEditingController? controller,
    Function(String)? onChanged,
    TextInputType inputType = TextInputType.text,
    List<TextInputFormatter>? formatters,
    bool isEnabled = true,
    TextAlign textAlign = TextAlign.start,
    double? letterSpacing,
    Widget? suffix,
  }) {
    final outline =OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: kNeonPurple, width: 0.5),
    );
    return TextFormField(
      controller: controller,
      onChanged: onChanged,
      keyboardType: inputType,
      inputFormatters: formatters,
      enabled: isEnabled,
      textAlign: textAlign,
      style: TextStyle(letterSpacing: letterSpacing, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14, letterSpacing: 0),
        filled: true,
        fillColor: isEnabled ? Colors.grey[100] : Colors.grey[200],
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        suffix: suffix,
        border: outline,
        enabledBorder:outline,
        focusedBorder: outline,
      ),
    );
  }

  Widget _buildSuccessMessage() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.green),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Verified Successfully',
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                ),
                Text(
                  'Welcome, ${controller.nameController.text}',
                  style: TextStyle(fontSize: 13, color: Colors.green[800]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}