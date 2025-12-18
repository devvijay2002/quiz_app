import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/colors.dart';

/// 4. Input Field
class InputField extends StatefulWidget {
  final String label;
  final String hint;
  final String suffix;
  final Color? fillColor;
  final ValueChanged<String> onChanged;
  final String? initialValue;
  final bool? isBottomPadding;
  final VoidCallback? onTap;

  const InputField({
    super.key,
    required this.label,
    required this.hint,
    this.suffix = "",
    required this.onChanged,
    this.initialValue,
    this.fillColor,
    this.onTap,
    this.isBottomPadding=true,
  });

  @override
  State<InputField> createState() => _InputFieldState();
}

class _InputFieldState extends State<InputField> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue ?? '');
  }

  @override
  void didUpdateWidget(InputField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialValue != oldWidget.initialValue) {
      _controller.text = widget.initialValue ?? '';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(widget.label, style: const TextStyle(fontSize: 16, color: Colors.black87)),
            if (widget.suffix.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(4)),
                child: Text("(${widget.suffix})", style: const TextStyle(fontSize: 15, color: Colors.black87)),
              )
            ]
          ],
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: _controller,
          keyboardType: TextInputType.number,
          onChanged: widget.onChanged,
          maxLength: 5,
          maxLines: 2,
          onTap: widget.onTap,
          readOnly: widget.onTap != null,
          inputFormatters: [
            /// This strictly allows only numbers (0-9) and the dot (.)
            FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
          ],
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: TextStyle(color: Colors.grey[500]),
            filled: true,
            fillColor:widget.fillColor?? Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16,vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: kPrimaryColor),
            ),
          ),
          buildCounter: (BuildContext context, {required int currentLength, required int? maxLength, required bool isFocused}) {
            return null;
          },
        ),
        if(widget.isBottomPadding!) SizedBox(height: 20),
      ],
    );
  }
}