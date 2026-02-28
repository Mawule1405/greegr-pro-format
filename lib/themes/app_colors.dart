import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';

class AppColors {
  static const Color primaryGreen = Color(0xFF007D5F);
  static const Color secondaryGreen = Color(0xFF00A37A);
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Colors.white;
  static const Color textDark = Color(0xFF1A1A1A);

  static PdfColor  parseHexColor(String hexString) {
  try {
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return PdfColor.fromInt(int.parse(buffer.toString(), radix: 16));
  } catch (_) {
    return PdfColors.black; 
  }
}
}