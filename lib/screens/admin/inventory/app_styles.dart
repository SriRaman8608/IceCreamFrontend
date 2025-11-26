import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFFEC407A); // pinkAccent
  static const Color card = Color(0xFFFFEBEE);
  static const Color textLight = Colors.black54;
  static const Color danger = Colors.redAccent;
  static const Color success = Colors.green;
}



final ButtonStyle primaryButtonStyle = ElevatedButton.styleFrom(
backgroundColor: AppColors.primary,
foregroundColor: Colors.white,
padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
);


final InputDecoration defaultInputDecoration = InputDecoration(
border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
focusedBorder: OutlineInputBorder(
borderRadius: BorderRadius.circular(14),
borderSide: BorderSide(color: AppColors.primary, width: 2),
),
);