import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color green      = Color(0xFF2E7D32);
  static const Color green2     = Color(0xFF388E3C);
  static const Color green3     = Color(0xFF43A047);
  static const Color green4     = Color(0xFF81C784);
  static const Color green5     = Color(0xFFC8E6C9);
  static const Color green6     = Color(0xFFE8F5E9);
  static const Color green7     = Color(0xFFF1F8F1);

  static const Color darkGreen1 = Color(0xFF1B5E20);
  static const Color darkGreen2 = Color(0xFF2E7D32);
  static const Color darkGreen3 = Color(0xFF388E3C);

  static const Color teal  = Color(0xFF00695C);
  static const Color amber = Color(0xFFF57F17);
  static const Color red   = Color(0xFFC62828);
  static const Color blue  = Color(0xFF1565C0);

 
  static const Color white  = Color(0xFFFFFFFF);
  static const Color bg     = Color(0xFFF4F6F4);
  static const Color bgBody = Color(0xFFD8E8D8);

  static const Color t1 = Color(0xFF1A2E1C);
  static const Color t2 = Color(0xFF2E4A32);
  static const Color t3 = Color(0xFF5A7A5E);
  static const Color t4 = Color(0xFF9AB09E);

 
  static const Color border = Color(0xFFDDE8DE);

 
  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [darkGreen1, green, green2],
  );

  static const LinearGradient buttonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [green, green2],
  );
}