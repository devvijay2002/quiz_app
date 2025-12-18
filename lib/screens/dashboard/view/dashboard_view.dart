import 'package:cio_instructions/components/global_app_bar.dart';
import 'package:cio_instructions/components/kcustom_button.dart';
import 'package:cio_instructions/components/kcustom_drop_down.dart';
import 'package:cio_instructions/constants/colors.dart';
import 'package:cio_instructions/routes/routes.dart';
import 'package:cio_instructions/screens/dashboard/controller/controller/dashboard_controller.dart';
import 'package:cio_instructions/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  final DashboardController controller = Get.put(DashboardController());


  Future<bool?> _showExitDialog() async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Confirm"),
        content: const Text("Are you sure you want to exit app ?"),
        actions: [
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () {
                    Navigator.pop(context, false);
                  },
                  child: Text("No", style: TextStyle(fontSize: 14)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: KCustomButton(
                  verticalPadding: 8,
                  buttonText: 'Exit',
                  onTap: () {
                    SystemNavigator.pop();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) return;

          final shouldPop = await _showExitDialog()??false;
          if (shouldPop && context.mounted) {
            SystemNavigator.pop();
          }
        },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: GlobalAppBar(title: "CIO Instructions",isShowLeadingIcon: false,),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name Field
                _buildNameField(),
                const SizedBox(height: 20),

                // Company Dropdown
                _buildCompanyDropdown(),
                const SizedBox(height: 20),

                // Mobile Field with Send OTP Button
                _buildMobileFieldWithOtp(),
                const SizedBox(height: 20),

                // OTP Field (shown only after OTP is sent)
                GetBuilder<DashboardController>(
                  id: 'otpSection',
                  builder: (ctrl) {
                    if (ctrl.isOtpSent && !ctrl.isOtpVerified) {
                      return _buildOtpField();
                    }
                    return const SizedBox.shrink();
                  },
                ),

                // Success Message (shown after OTP verification)
                GetBuilder<DashboardController>(
                  id: 'successMessage',
                  builder: (ctrl) {
                    if (ctrl.isOtpVerified) {
                      return _buildSuccessMessage();
                    }
                    return const SizedBox.shrink();
                  },
                ),
                SizedBox(height: 30,),
                KCustomButton(
                  buttonText: "Next",
                  verticalPadding: 12,
                  horizontalPadding: 20,
                  radius: 12,
                  onTap:() {
                  if(controller.name.isEmpty){
                    Utils.showSnack(context, "Please enter name");
                    return;
                  }
                  if(controller.selectedCompany.isEmpty ){
                    Utils.showSnack(context, "Please select company");
                    return;
                  }
                  Navigator.pushNamed(context, Routes.assessmentScreen);
                  },
                  // Add disabled styling if needed
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Name Field Widget
  Widget _buildNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Name*',
          style: TextStyle(
            fontSize: 14,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 10),
        TextFormField(
          onChanged: controller.updateName,
          decoration: InputDecoration(
            hintText: 'Enter your name',
            hintStyle: TextStyle(color: Colors.grey[500],fontSize: 14),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: kPrimaryColor, width: 1),
            ),
          ),
        ),
      ],
    );
  }

  // Company Dropdown Widget
  Widget _buildCompanyDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Company Name*',
          style: TextStyle(
            fontSize: 14,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 10),
        GetBuilder<DashboardController>(
          builder: (ctrl) => KCustomDropDown(
            isFilled: true,
            filledColor: Colors.white,
            hintText:'Select your company',
            initialSelection: ctrl.selectedCompany.isEmpty
                ? null
                : ctrl.selectedCompany,
            dropdownMenuEntries: ctrl.companies.map((String company) {
              return DropdownMenuEntry<String>(value: company, label: company);
            }).toList(),
            onSelect: (companyName) {
              controller.updateCompany(companyName.toString());
            },
          ),
          /*DropdownButtonFormField<String>(
            initialValue: ctrl.selectedCompany.isEmpty
                ? null
                : ctrl.selectedCompany,
            hint: const Text('Select your company'),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: kPrimaryColor, width: 2),
              ),
            ),
            items: ctrl.companies.map((String company) {
              return DropdownMenuItem<String>(
                value: company,
                child: Text(company),
              );
            }).toList(),
            onChanged: controller.updateCompany,
          ),*/
        ),
      ],
    );
  }

  // Mobile Field with Send OTP Button
  /*Widget _buildMobileFieldWithOtp() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mobile Number',
          style: TextStyle(
            fontSize: 16,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: GetBuilder<DashboardController>(
                id: 'mobileField',
                builder: (ctrl) => TextFormField(
                  onChanged: controller.updateMobile,
                  keyboardType: TextInputType.phone,
                  enabled: !ctrl.isOtpVerified,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  decoration: InputDecoration(
                    hintText: 'Enter mobile number',
                    hintStyle: TextStyle(color: Colors.grey[500]),
                    filled: true,
                    fillColor: ctrl.isOtpVerified
                        ? Colors.grey[200]
                        : Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: kPrimaryColor,
                        width: 2,
                      ),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            GetBuilder<DashboardController>(
              id: 'sendOtpButton',
              builder: (ctrl) => !ctrl.isOtpVerified
                  ? SizedBox(
                      height: 50,
                      child: KCustomButton(
                        buttonText: ctrl.isOtpSent ? "Resend" : "Send OTP",
                        verticalPadding: 0,
                        horizontalPadding: 20,
                        radius: 12,
                        onTap: controller.sendOtp,
                      ),
                    )
                  : Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: kSuccessColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.check_circle,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
            ),
          ],
        ),
      ],
    );
  }*/
// Replace _buildMobileFieldWithOtp() method
  Widget _buildMobileFieldWithOtp() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mobile Number (Optional)',
          style: TextStyle(
            fontSize: 14,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: GetBuilder<DashboardController>(
                id: 'mobileField',
                builder: (ctrl) => TextFormField(
                  onChanged: controller.updateMobile,
                  keyboardType: TextInputType.phone,
                  enabled: !ctrl.isOtpVerified,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  decoration: InputDecoration(
                    hintText: 'Enter mobile number',
                    hintStyle: TextStyle(color: Colors.grey[500],fontSize: 14),
                    filled: true,
                    fillColor: ctrl.isOtpVerified
                        ? Colors.grey[200]
                        : Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: kPrimaryColor,
                        width: 1,
                      ),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 10),
            GetBuilder<DashboardController>(
              id: 'sendOtpButton',
              builder: (ctrl) => !ctrl.isOtpVerified
                  ? KCustomButton(
                    buttonText: ctrl.isOtpSent ? "Resend" : "Send OTP",
                    verticalPadding: 12,
                    horizontalPadding: 20,
                    buttonColor: ctrl.isMobileValid ? kPrimaryColor: Colors.grey,
                    radius: 12,
                    onTap: ctrl.isMobileValid ? controller.sendOtp : null,
                    // Add disabled styling if needed
                  )
                  : Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: kSuccessColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: Colors.white,
                  size: 26,
                ),
              ),
            ),


          ],
        ),

      ],
    );
  }


  // OTP Field Widget
  Widget _buildOtpField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Enter OTP',
          style: TextStyle(
            fontSize: 16,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: TextFormField(
                onChanged: controller.updateOtp,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                decoration: InputDecoration(
                  hintText: 'Enter 6 digit OTP',
                  hintStyle: TextStyle(color: Colors.grey[500]),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: kPrimaryColor,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              height: 50,
              child: KCustomButton(
                buttonText: "Verify",
                verticalPadding: 0,
                horizontalPadding: 30,
                radius: 12,
                onTap: controller.verifyOtp,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  // Success Message Widget
  Widget _buildSuccessMessage() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kSuccessColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kSuccessColor, width: 2),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: kSuccessColor, size: 30),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Verification Successful!',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: kSuccessColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Details saved for ${controller.name}',
                  style: const TextStyle(fontSize: 14, color: Colors.black87),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
