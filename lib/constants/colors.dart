
import 'package:flutter/material.dart';


const Color kPrimaryColor = Color(0xff913a81);
const Color kSecondaryColor = Color(0xff0152af);



const Color kTertiaryColor = Color(0xff7FD1CF);
const Color kAccentColor = Color(0xffFFD700);          // Yellow for highlights
const Color kBackgroundColor = Color(0xffF9F9F9);       // Light grey background
const Color kCardColor = Color(0xffFFFFFF);
const Color dimGreyColor = Color(0xff667085);
const Color toastColor = Color(0xc719191b);
const Color backgroundColor = Color(0xffF5F5F5);
// === Text Colors ===
const Color kTextPrimaryColor = Color(0xff1A1A1A);      // Dark grey text
const Color kTextSecondaryColor = Color(0xff8F8F8F);    // Subtle grey text
// === Status Colors ===
const Color kSuccessColor = Color(0xff28A745);          // Green - success
const Color kErrorColor = Color(0xffDC3545);            // Red - error/danger
const Color kInactiveColor = Color(0xffC0C0C0);         // Grey - inactive
const Color kDividerColor = Color(0xffE0E0E0);


const Color kTextColor = Color(0xFF2C3E50);// Light grey divider


const kRadialGradient = RadialGradient(
  colors: [kSecondaryColor, kPrimaryColor],
);
const kSecondaryGradient = LinearGradient(
  colors: [
    kPrimaryColor,
    kSecondaryColor,
  ],
  begin: Alignment.centerLeft,
  end: Alignment.centerRight,
);

// Define your attractive purple colors here
const Color kNeonPurple = Color(0xff913a81); // Bright primary purple
const Color kDeepPurple = Color(0xFF483D8B); // Darker shade for gradients
const Color kLightPurpleBg = Color(0xFFF3F3FB); // Light background for the screen

const kPrimaryGradient =  LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [
    Color(0xFF8A7CFF), // Lighter purple
    kNeonPurple,       // Main neon purple
    kDeepPurple,       // Deep purple
  ],
);
const kDisabledGradient = LinearGradient(
  colors: [
    Color(0xffa8a8a8),
    Color(0xffa8a8a8),
  ],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);