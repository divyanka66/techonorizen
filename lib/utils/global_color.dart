import 'package:flutter/material.dart';

class AppColors {
  // ── Backgrounds
  static const Color background = Color(0xFF0D0F18);
  static const Color surface    = Color(0xFF151821);
  static const Color card       = Color(0xFF1C1F2E);

  // ── Primary
  static const Color primary    = Color(0xFF6C63FF);
  static const Color primaryDim = Color(0xFF2A2660);

  // ── Accent
  static const Color accent    = Color(0xFF00D4AA);
  static const Color accentDim = Color(0xFF003D30);

  // ── Text
  static const Color textPrimary   = Color(0xFFECEDF5);
  static const Color textSecondary = Color(0xFF7F8299);

  // ── Border
  static const Color border = Color(0xFF252838);

  // ── Error
  static const Color error    = Color(0xFFFF5C72);
  static const Color errorDim = Color(0xFF4A1520);

  // ── Success
  static const Color success = Color(0xFF00D4AA);

  // ── Warning
  static const Color warning = Color(0xFFFFB347);

  // ── Post accent colors (deterministic by post.id)
  static const List<Color> postAccents = [
    Color(0xFF6C63FF),
    Color(0xFF00D4AA),
    Color(0xFFFF6B9D),
    Color(0xFFFFB347),
    Color(0xFF64B5F6),
    Color(0xFFA8E063),
    Color(0xFFFF8C69),
  ];

  static Color accentForId(int id) => postAccents[id % postAccents.length];
}