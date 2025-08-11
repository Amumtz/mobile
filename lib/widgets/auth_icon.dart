import 'package:flutter/material.dart';

class AuthIcon extends StatelessWidget {
  final String assetPath;
  const AuthIcon(this.assetPath, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        border: Border.all(color: Colors.grey.shade300),
        color: Colors.white,
      ),
      child: Image.asset(assetPath, height: 24),
    );
  }
}