import 'package:cio_instructions/constants/colors.dart';
import 'package:flutter/material.dart';


class KCustomButton extends StatelessWidget {
  const KCustomButton({
    super.key,
    required this.buttonText,
    this.onTap,
    this.gradient,
    this.isOutline = false,
    this.textStyle,
    this.verticalPadding,
    this.horizontalPadding,
    this.radius,
    this.iconChild,
    this.isSuffixIcon=false,
    this.buttonColor = kPrimaryColor,
  });


  final String buttonText;
  final double? verticalPadding;
  final double? horizontalPadding;
  final double? radius;
  final TextStyle? textStyle;
  final Widget? iconChild;
  final LinearGradient? gradient;
  final void Function()? onTap;
  final bool isOutline;
  final bool isSuffixIcon;
  final Color buttonColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isOutline
              ? Colors.white
              : gradient == null
              ? buttonColor
              : null,
          borderRadius: BorderRadius.circular(radius ?? 8),
          border: isOutline ? Border.all(color:kPrimaryColor) : null,
          gradient: isOutline ? null : gradient ?? kPrimaryGradient,
          boxShadow: isOutline
              ? null
              : [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8.0,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding ?? 5,
              vertical: verticalPadding ?? 12),
          child: Center(
            child: iconChild == null
                ? Text(
              buttonText,
              style: textStyle ??
                  TextStyle(
                      color: isOutline?kPrimaryColor:Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold),
            )
                :isSuffixIcon? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                iconChild!,
                const SizedBox(width: 15),
                Text(
                  buttonText,
                  style: textStyle ??
                      const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold),
                ),
              ],
            ): Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  buttonText,
                  style: textStyle ??
                      const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 15),
                iconChild!,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
