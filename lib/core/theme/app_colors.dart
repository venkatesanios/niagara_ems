import 'package:flutter/material.dart';

class AppColors {
  // Jira Brand Colors
  static const Color jiraBlue = Color(0xFF0052CC);
  static const Color jiraBlueLight = Color(0xFF2684FF);
  static const Color primary = jiraBlue;
  static const Color primaryLight = jiraBlueLight;
  
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);

  // Light Mode Colors (Classic Jira)
  static const Color lightBackground = Color(0xFFFAFBFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSidebar = Color(0xFFF4F5F7);
  static const Color lightBorder = Color(0xFFDFE1E6);
  static const Color lightTextPrimary = Color(0xFF172B4D);
  static const Color lightTextSecondary = Color(0xFF5E6C84);
  static const Color lightInputBackground = Color(0xFFFAFBFC);

  // Dark Mode Colors (Jira Dark Mode)
  static const Color darkBackground = Color(0xFF1D2125);
  static const Color darkSurface = Color(0xFF22272B);
  static const Color darkSidebar = Color(0xFF161A1D);
  static const Color darkBorder = Color(0xFF30363D);
  static const Color darkTextPrimary = Color(0xFFC7D1DB);
  static const Color darkTextSecondary = Color(0xFF9FADBC);
  static const Color darkInputBackground = Color(0xFF161A1D);

  // Status/Priority Colors
  static const Color success = Color(0xFF36B37E);
  static const Color warning = Color(0xFFFFAB00);
  static const Color error = Color(0xFFFF5630);
  static const Color info = Color(0xFF0052CC);

  // Kanban Columns Light
  static const Color backlogLight = Color(0xFFF4F5F7);
  static const Color todoLight = Color(0xFFF4F5F7);
  static const Color inProgressLight = Color(0xFFDEEBFF); // Soft Blue
  static const Color reviewLight = Color(0xFFEAE6FF); // Soft Purple
  static const Color testingLight = Color(0xFFFFF0B3); // Soft Yellow
  static const Color doneLight = Color(0xFFE3FCEF); // Soft Green

  // Kanban Columns Dark
  static const Color backlogDark = Color(0xFF161A1D);
  static const Color todoDark = Color(0xFF161A1D);
  static const Color inProgressDark = Color(0xFF1D2E44);
  static const Color reviewDark = Color(0xFF2C223E);
  static const Color testingDark = Color(0xFF3E361D);
  static const Color doneDark = Color(0xFF1E3A2F);
}
