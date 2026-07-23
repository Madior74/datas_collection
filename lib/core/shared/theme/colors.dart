import 'package:flutter/material.dart';

// Couleurs principales
var myredColor = const Color.fromARGB(255, 199, 19, 19);

// Couleurs modernes
var primaryColor = const Color(0xFF6366F1); // Indigo moderne
var secondaryColor = const Color(0xFF10B981); // Emerald
var accentColor = const Color(0xFFF59E0B); // Amber
var errorColor = const Color(0xFFEF4444); // Red
var successColor = const Color(0xFF10B981); // Green
var warningColor = const Color(0xFFF59E0B); // Orange

// Couleurs de fond
var backgroundColor = const Color.fromARGB(255, 235, 238, 241);
var surfaceColor = const Color.fromARGB(255, 248, 250, 252);
var cardColor = Colors.white;

// Couleurs de texte
var textPrimaryColor = const Color(0xFF1F2937);
var textSecondaryColor = const Color(0xFF6B7280);
var textLightColor = const Color(0xFF9CA3AF);
var sectionCardClor = const Color(0xFF2563EB);

// Gradients
var primaryGradient = LinearGradient(
  colors: [primaryColor, const Color(0xFF4F46E5)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

var secondaryGradient = LinearGradient(
  colors: [secondaryColor, const Color(0xFF059669)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

var accentGradient = LinearGradient(
  colors: [accentColor, const Color(0xFFD97706)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

// Ombres
var shadowColor = Colors.black.withOpacity(0.1.clamp(0.0, 1.0));
var shadowOffset = const Offset(0, 4);
var shadowBlurRadius = 20.0;

// Bordures
var borderColor = const Color(0xFFE5E7EB);
var borderRadius = 12.0;
