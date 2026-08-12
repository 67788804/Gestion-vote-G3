import 'package:flutter/material.dart';

/// Couleurs du drapeau du Burundi : Vert, Rouge, Blanc (et Noir pour le contraste)
class AppColors {
  // Couleurs nationales du Burundi
  static const Color rouge = Color(0xFFCE1126); // Rouge burundais
  static const Color vert = Color(0xFF1EB53A); // Vert burundais
  static const Color blanc = Color(0xFFFFFFFF);
  static const Color noir = Color(0xFF1A1A1A);
  static const Color rougeFonce = Color(0xFF9B0C1A);
  static const Color vertFonce = Color(0xFF14802A);
  static const Color vertClair = Color(0xFFE8F8EC);
  static const Color rougeClair = Color(0xFFFDE8EA);
  static const Color gris = Color(0xFFF5F5F5);
  static const Color grisFonce = Color(0xFF6B7280);
  static const Color grisTexte = Color(0xFF374151);
  static const Color or = Color(0xFFFFD700); // Pour les accents (étoiles du drapeau)
  static const Color fond = Color(0xFFFAFBFC);
  static const Color carte = Color(0xFFFFFFFF);
  static const Color ombre = Color(0x1A000000);

  // Gradients
  static const LinearGradient gradientNational = LinearGradient(
    colors: [rouge, vert],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient gradientRouge = LinearGradient(
    colors: [rouge, rougeFonce],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient gradientVert = LinearGradient(
    colors: [vert, vertFonce],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient gradientHeader = LinearGradient(
    colors: [Color(0xFFCE1126), Color(0xFF1EB53A)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}

class AppTheme {
  static ThemeData get lightTheme {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: AppColors.rouge,
      scaffoldBackgroundColor: AppColors.fond,
      colorScheme: ColorScheme.light(
        primary: AppColors.rouge,
        secondary: AppColors.vert,
        tertiary: AppColors.or,
        surface: AppColors.carte,
        error: AppColors.rougeFonce,
        onPrimary: AppColors.blanc,
        onSecondary: AppColors.blanc,
        onSurface: AppColors.noir,
        onError: AppColors.blanc,
      ),
    );

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        displayLarge: const TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: AppColors.noir,
        ),
        displayMedium: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: AppColors.noir,
        ),
        headlineLarge: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: AppColors.noir,
        ),
        headlineMedium: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.noir,
        ),
        titleLarge: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.noir,
        ),
        titleMedium: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: AppColors.noir,
        ),
        bodyLarge: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.normal,
          color: AppColors.grisTexte,
        ),
        bodyMedium: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.normal,
          color: AppColors.grisTexte,
        ),
        labelLarge: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.blanc,
        ),
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: AppColors.rouge,
        foregroundColor: AppColors.blanc,
        titleTextStyle: TextStyle(fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.blanc,
        ),
        iconTheme: const IconThemeData(color: AppColors.blanc),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.rouge,
          foregroundColor: AppColors.blanc,
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: TextStyle(fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.vert,
          side: const BorderSide(color: AppColors.vert, width: 2),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: TextStyle(fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.blanc,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.vert, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.rouge),
        ),
        labelStyle: TextStyle(color: AppColors.grisFonce),
        hintStyle: TextStyle(color: AppColors.grisFonce),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shadowColor: AppColors.ombre,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        color: AppColors.carte,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.blanc,
        selectedItemColor: AppColors.rouge,
        unselectedItemColor: AppColors.grisFonce,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.vert,
        foregroundColor: AppColors.blanc,
        elevation: 4,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.vertClair,
        selectedColor: AppColors.vert,
        labelStyle: TextStyle(fontSize: 12),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: Colors.grey.shade200,
        thickness: 1,
      ),
    );
  }
}
