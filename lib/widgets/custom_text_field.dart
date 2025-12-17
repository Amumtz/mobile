import 'package:flutter/material.dart';

class CustomTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool isPassword;
  final bool? obscureText; // optional initial state
  final VoidCallback? toggleObscure;

  const CustomTextField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.isPassword = false,
    this.obscureText,
    this.toggleObscure,
    super.key,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late bool _obscure;

  @override
  void initState() {
    super.initState();
    // if caller provided initial obscureText use it, otherwise default true for password fields
    _obscure = widget.obscureText ?? (widget.isPassword ? true : false);
  }

  void _handleToggle() {
    // If caller provided a handler, call it; otherwise toggle internal state
    if (widget.toggleObscure != null) {
      widget.toggleObscure!();
    } else {
      setState(() => _obscure = !_obscure);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: widget.isPassword ? _obscure : false,
      decoration: InputDecoration(
        hintText: widget.hint,
        prefixIcon: Icon(widget.icon),
        suffixIcon:
            widget.isPassword
                ? IconButton(
                  icon: Icon(
                    _obscure ? Icons.visibility_off : Icons.visibility,
                  ),
                  onPressed: _handleToggle,
                )
                : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: InputBorder.none,
      ),
    );
  }
}
