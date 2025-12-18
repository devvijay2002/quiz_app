import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constants/colors.dart';


class KCustomDropDown extends StatelessWidget {
  const KCustomDropDown({
    super.key,
    required this.dropdownMenuEntries,
    this.controller,
    this.initialSelection,
    this.width,
    this.hintText,
    this.decoration,
    this.contentPadding,
    this.label,
    this.leadingIcon,
    this.trailingIcon,
    this.onSelect,
    this.filledColor,
    this.isFilled,
    this.isBorderSide = true,
  });

  final List<DropdownMenuEntry<Object?>> dropdownMenuEntries;
  final TextEditingController? controller;
  final Object? initialSelection;
  final double? width;
  final String? hintText;
  final InputDecorationTheme? decoration;
  final EdgeInsetsGeometry? contentPadding;
  final Widget? label;
  final Widget? leadingIcon;
  final Widget? trailingIcon;
  final bool? isFilled;
  final bool isBorderSide;
  final Color? filledColor;
  final Function(Object?)? onSelect;

  @override
  Widget build(BuildContext context) {
    return DropdownMenu<Object?>(
      dropdownMenuEntries: dropdownMenuEntries,
      initialSelection: initialSelection,
      controller: controller,
      width: width??Get.width-40,
      hintText: hintText,
      textStyle: const TextStyle(fontSize: 14),
      menuStyle: MenuStyle(

        maximumSize: WidgetStateProperty.all(const Size.fromHeight(250)),
        backgroundColor: WidgetStateProperty.all(Colors.white),
        surfaceTintColor: WidgetStateProperty.all(Colors.white),
        shape: WidgetStateProperty.all(
          const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(8)),
            side: BorderSide(color: dimGreyColor, width: 1),
          ),
        ),
      ),

      leadingIcon: leadingIcon != null
          ? Padding(
        padding: const EdgeInsets.only(right: 5),
        child: Container(
          alignment: Alignment.center,
          width: 20,
          child: leadingIcon,
        ),
      )
          : null,
      label: label,
      trailingIcon: trailingIcon,
      onSelected: onSelect,
      inputDecorationTheme: decoration ??
          InputDecorationTheme(
            hintStyle: const TextStyle(fontSize: 14),
            constraints: const BoxConstraints(maxHeight: 50),
            isDense: true,

            filled: isFilled ?? false,
            fillColor: filledColor,
            contentPadding: contentPadding ?? const EdgeInsets.symmetric(horizontal: 10),
            border: OutlineInputBorder(
              borderRadius: const BorderRadius.all(Radius.circular(8)),
              borderSide: isBorderSide
                  ? BorderSide(color: Colors.grey[300]!)
                  : BorderSide.none,
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: const BorderRadius.all(Radius.circular(8)),
              borderSide: isBorderSide
                  ? BorderSide(color: Colors.grey[300]!)
                  : BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: const BorderRadius.all(Radius.circular(8)),
              borderSide: isBorderSide
                  ?BorderSide(color: Colors.grey[300]!)
                  : BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: const BorderRadius.all(Radius.circular(8)),
              borderSide: isBorderSide
                  ? BorderSide(color: Colors.grey[300]!)
                  : BorderSide.none,
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: const BorderRadius.all(Radius.circular(8)),
              borderSide: isBorderSide
                  ? BorderSide(color: Colors.grey[300]!)
                  : BorderSide.none,
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: const BorderRadius.all(Radius.circular(8)),
              borderSide: isBorderSide
                  ?BorderSide(color: Colors.grey[300]!)
                  : BorderSide.none,
            ),
          ),
    );
  }
}