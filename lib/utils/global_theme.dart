// import 'package:flutter/material.dart';
// import 'package:tech_diva/utils/global_color.dart';
//
// class AppTheme {
//   AppTheme._();
//
//   static ThemeData get darkTheme {
//     return ThemeData(
//       useMaterial3: true,
//       brightness: Brightness.dark,
//       scaffoldBackgroundColor: AppColors.background,
//       colorScheme: const ColorScheme.dark(
//         primary: AppColors.primary,
//         surface: AppColors.surface,
//         error: AppColors.error,
//       ),
//       appBarTheme: const AppBarTheme(
//         backgroundColor: AppColors.background,
//         surfaceTintColor: Colors.transparent,
//         elevation: 0,
//         iconTheme: IconThemeData(color: AppColors.textSecondary),
//       ),
//       cardTheme: CardThemeData(
//         color: AppColors.card,
//         elevation: 0,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(16),
//           side: const BorderSide(color: AppColors.border, width: 0.8),
//         ),
//       ),
//       floatingActionButtonTheme: const FloatingActionButtonThemeData(
//         backgroundColor: AppColors.primary,
//         foregroundColor: Colors.white,
//         elevation: 6,
//       ),
//       elevatedButtonTheme: ElevatedButtonThemeData(
//         style: ElevatedButton.styleFrom(
//           backgroundColor: AppColors.primary,
//           foregroundColor: Colors.white,
//           elevation: 0,
//           textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//           padding: const EdgeInsets.symmetric(vertical: 14),
//         ),
//       ),
//       outlinedButtonTheme: OutlinedButtonThemeData(
//         style: OutlinedButton.styleFrom(
//           foregroundColor: AppColors.textSecondary,
//           side: const BorderSide(color: AppColors.border),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//           padding: const EdgeInsets.symmetric(vertical: 14),
//         ),
//       ),
//       snackBarTheme: SnackBarThemeData(
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       ),
//       dialogTheme: DialogThemeData(
//         backgroundColor: AppColors.surface,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
//       ),
//       inputDecorationTheme: InputDecorationTheme(
//         filled: true,
//         fillColor: AppColors.card,
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: AppColors.border),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: AppColors.border),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
//         ),
//         hintStyle: TextStyle(
//           color: AppColors.textSecondary.withOpacity(0.5),
//           fontSize: 14,
//         ),
//         contentPadding:
//         const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//       ),
//     );
//   }
// }