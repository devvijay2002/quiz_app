import 'package:flutter/material.dart';
import '../constants/colors.dart';

class KCustomButton extends StatelessWidget {
  const KCustomButton(
      {super.key,
        required this.buttonText,
        this.onTap,
        this.gradient,
        this.isOutline = false,
        this.textStyle,
        this.verticalPadding,
        this.buttonColor = kPrimaryColor,
        this.horizontalPadding,
        this.radius,
        this.maxLines,
        this.isIconChildSuffix=false,
        this.heightFactor =1/19,
        this.iconChild});
  final String buttonText;
  final double heightFactor;
  final double? verticalPadding;
  final double? horizontalPadding;
  final double? radius;
  final int? maxLines;
  final Color buttonColor;
  final TextStyle? textStyle;
  final Widget? iconChild;
  final LinearGradient? gradient;
  final void Function()? onTap;
  final bool isOutline;
  final bool isIconChildSuffix;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding??10, vertical:verticalPadding?? 11),
        decoration: BoxDecoration(
          color: isOutline
              ? Colors.white
              : gradient == null
              ? buttonColor
              : null,
          borderRadius: BorderRadius.circular(radius ??8),
          border: isOutline ? Border.all(color: kPrimaryColor, width: 0.5) : null,
          gradient:(isOutline||gradient==null)?null : gradient ?? kPrimaryGradient,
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
        child: Center(
          child: iconChild == null
              ? Text(
            buttonText,
            overflow: TextOverflow.ellipsis,
            maxLines: maxLines,
            style: textStyle ??
                TextStyle(
                    color:isOutline?kPrimaryColor: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.normal),
          )
              :isIconChildSuffix?Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              iconChild!,
              const SizedBox(width: 10),
              Text(
                buttonText,
                style: textStyle ??
                    TextStyle(
                        color:isOutline?kPrimaryColor: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.normal),
              ),

            ],
          ): Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                buttonText,
                style: textStyle ??
                    TextStyle(
                        color: isOutline?kPrimaryColor:Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.normal),
              ),
              const SizedBox(width: 10),
              iconChild!
            ],
          ),
        ),
      ),
    );
  }
}