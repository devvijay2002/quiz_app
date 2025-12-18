import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/colors.dart';
import '../constants/images.dart';
class GlobalAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Widget? leading;
  final double height;
  final double? leadingWidth;
  final double? elevation;
  final Color? backgroundColor;
  final Color? statusBarColor;
  final Brightness? statusBarIconBrightness;
  final bool? centerTitle;
  final bool isShowLeadingIcon;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  const GlobalAppBar({
    required this.title,
    this.leading,
    this.height = kToolbarHeight,
    this.elevation = 0.0,
    super.key,
    this.backgroundColor,
    this.statusBarColor,
    this.statusBarIconBrightness,
    this.centerTitle = false,
    this.actions,
    this.isShowLeadingIcon = true,
    this.bottom,
    this.leadingWidth,
  });
  @override
  Size get preferredSize => Size.fromHeight(height);
  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: backgroundColor ?? Colors.white,
      // Keep elevation 0 because we are drawing the shadow manually in flexibleSpace
      elevation: 0,
      leadingWidth: leadingWidth,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      centerTitle: centerTitle,
      bottom: bottom,
      // --- CHANGED SECTION START ---
      flexibleSpace: Container(
        decoration: BoxDecoration(
          color: backgroundColor ?? Colors.white,
          // 1. The Line (Border)
          border: Border(
            bottom: BorderSide(
              color: Colors.grey.shade300,
              width: 1.0,
            ),
          ),
          // 2. The Shadow
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3), // Shadow color
              spreadRadius: 1, // How wide the shadow spreads
              blurRadius: 5,   // How soft the shadow is
              offset: const Offset(0, 3), // (x, y) - 3 moves it down below the line
            ),
          ],
        ),
      ),
      // --- CHANGED SECTION END ---
      leading: (isShowLeadingIcon || leading != null)
          ? leading ??
          IconButton(
            icon: const Icon(Icons.arrow_back, color: kSecondaryColor),
            onPressed: () {
              bool isOnlyOneScreen = !Navigator.canPop(context);
              if (isOnlyOneScreen) {
                log("Only one screen in stack");
                return;
              }
              Navigator.pop(context);
            },
          )
          : null,
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium!.copyWith(
          fontWeight: FontWeight.bold,
          color: kPrimaryColor,
          fontSize: 15,
        ),
      ),
      actions: actions,
    );
  }
}