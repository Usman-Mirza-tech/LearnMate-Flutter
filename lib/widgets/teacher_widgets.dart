import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:insurancehero/main.dart';

/// Password field widget with show/hide functionality
class PasswordField extends StatefulWidget {
  final String hintText;
  final ValueChanged<String>? onChanged;
  final String? Function(String?)? validator;

  const PasswordField({
    super.key,
    required this.hintText,
    this.onChanged,
    this.validator,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscureText = true;

  void _toggleVisibility() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.centerRight,
      children: [
        TextFormField(
          validator: widget.validator ?? (v) {
            if (v == null || v.isEmpty || v.length < 6) {
              return 'Password must be at least 6 characters long';
            }
            return null;
          },
          onChanged: widget.onChanged,
          obscureText: _obscureText,
          enableSuggestions: false,
          autocorrect: false,
          keyboardType: TextInputType.name,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.only(left: 8),
            hintText: widget.hintText,
            hintStyle: const TextStyle(
              fontFamily: 'Calibri',
              fontSize: 16,
              color: Color(0xff808080),
            ),
            border: InputBorder.none,
          ),
        ),
        IconButton(
          onPressed: _toggleVisibility,
          icon: Icon(
            _obscureText ? Icons.visibility_off : Icons.visibility,
            color: Colors.black,
          ),
        ),
      ],
    );
  }
}

/// Loading widget for buttons
Widget loadingWidget() {
  return Container(
    height: 50,
    width: double.infinity,
    decoration: BoxDecoration(
      color: const Color(0xff89e100),
      borderRadius: BorderRadius.circular(20),
      boxShadow: const [
        BoxShadow(
          color: Color(0xff7ccc00),
          offset: Offset(0, 3),
          blurRadius: 0,
        ),
      ],
    ),
    child: const Material(
      color: Colors.transparent,
      child: Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      ),
    ),
  );
}

/// Custom text field widget for forms
Widget customTextField({
  String? Function(String?)? validator,
  TextInputType? keyBoardType,
  required String hintText,
  required ValueChanged<String> onChanged,
  int? maxLines = 1,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
    child: TextFormField(
      validator: validator,
      keyboardType: keyBoardType,
      onChanged: onChanged,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(
          fontFamily: 'Calibri',
          fontSize: 16,
          color: Color(0xff808080),
        ),
        border: InputBorder.none,
      ),
    ),
  );
}

/// Full width button widget
Widget fullWidthButton({
  required BuildContext context,
  required String title,
  required Color buttonColor,
  required Color shadowColor,
  required VoidCallback onTap,
}) {
  return Container(
    height: 50,
    width: MediaQuery.of(context).size.width,
    decoration: BoxDecoration(
      color: buttonColor,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: shadowColor,
          offset: const Offset(0, 3),
          blurRadius: 0,
        ),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Center(
          child: Text(
            title,
            style: const TextStyle(
              fontFamily: 'Calibri',
              fontSize: 16,
              color: Color(0xffffffff),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    ),
  );
}
