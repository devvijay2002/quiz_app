import 'package:cio_instructions/model/cio_model.dart';
import 'package:get/get.dart';

class DashboardController extends GetxController{
  CIOModel cioModel=CIOModel();

  // Form fields
  String name = '';
  String selectedCompany = '';
  String mobile = '';
  String otp = '';

  // OTP state
  bool isOtpSent = false;
  bool isOtpVerified = false;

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
  Future<void> sendOtp() async {
    if (mobile.isEmpty || mobile.length < 10) {
      Get.snackbar(
        'Error',
        'Please enter a valid mobile number',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    // Simulate OTP sending
    await Future.delayed(const Duration(seconds: 1));
    isOtpSent = true;
    update(['otpSection', 'sendOtpButton']);
  }

  // Verify OTP
  Future<void> verifyOtp() async {
    if (otp.isEmpty || otp.length < 4) {

      return;
    }

    // Simulate OTP verification (in real app, verify with backend)
    await Future.delayed(const Duration(seconds: 1));

    // For demo, accept any 4-6 digit OTP
    if (otp.length >= 4) {
      isOtpVerified = true;

      // Save to CIO Model
      cioModel = CIOModel(
        name: name,
        companyName: selectedCompany,
        mobile: mobile,
      );

      update(['otpSection', 'sendOtpButton', 'mobileField', 'successMessage']);

      Get.snackbar(
        'Success',
        'OTP verified successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
    } else {
      Get.snackbar(
        'Error',
        'Invalid OTP',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // Reset OTP state
  void resetOtp() {
    isOtpSent = false;
    isOtpVerified = false;
    otp = '';
    update(['otpSection', 'sendOtpButton', 'mobileField', 'successMessage']);
  }


  void cleanDashboardController(){
    name = '';
    selectedCompany = '';
    mobile = '';
    otp = '';
    isOtpSent = false;
    isOtpVerified = false;
    cioModel=CIOModel();
  }
}