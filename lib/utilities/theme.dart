import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Core brand
  static const Color white = Color(0xFFFFFFFF);
  static const Color primaryPurple = Color(0xFF8671FD);
  static const Color deepPurple = Color(0xFF6155F5);
  static const Color lightLavender = Color(0xFFCEC8EF);
  static const Color black = Color(0xFF000000);

  // Splash / auth screens
  static const Color splashBackground = Color(0xFF110B26);
  static const Color authAccent = Color(0xFF564A9A); // merged: headings, labels, links, splash "Foods"
  static const Color authDarkText = Color(0xFF151124); // "Foods" on login/signup

  // Input fields
  static const Color inputBorder = Color(0xFF8980B9);
}

class AppTextStyles {
  // ── Home screen ──
  static TextStyle logo = GoogleFonts.irishGrover(fontSize: 40, color: AppColors.white);
  static TextStyle menuHeading = GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w500, color: AppColors.primaryPurple);
  static TextStyle foodsTag = GoogleFonts.khand(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.primaryPurple);
  static TextStyle welcomeText = GoogleFonts.juliusSansOne(fontSize: 24, color: AppColors.primaryPurple);
  static TextStyle balanceAmount = GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.white);
  static TextStyle addMoneyButton = GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.primaryPurple);
  static TextStyle cardLabel = GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.white);
  static TextStyle priceTag = GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.white);
  static TextStyle promoTitle = GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.primaryPurple);
  static TextStyle menuItemLabel = GoogleFonts.inter(fontSize: 15, color: AppColors.white);
  static TextStyle goButton = GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.white);
  static TextStyle promoBody = GoogleFonts.inter(fontSize: 12, color: AppColors.primaryPurple);

  // ── Splash screen ──
  static TextStyle splashFoodsTag = GoogleFonts.khand(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.authAccent);

  // ── Login / Signup ──
  static TextStyle authFoodsTag = GoogleFonts.khand(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.authDarkText);
  static TextStyle authHeading = GoogleFonts.juliusSansOne(fontSize: 40, color: AppColors.authAccent); // "LOGIN" / "REGISTER"
  static TextStyle inputLabel = GoogleFonts.khand(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.authAccent);
  static TextStyle authButton = GoogleFonts.khand(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.white);
  static TextStyle authLinkText = GoogleFonts.inter(fontSize: 15, color: AppColors.authAccent);

  // ── Order History / Account screens ──
  static TextStyle screenHeading = GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w500, color: AppColors.white);
  static TextStyle emptyStateText = GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w500, color: AppColors.primaryPurple);
  static TextStyle filterTabText = GoogleFonts.inter(fontSize: 15, color: AppColors.primaryPurple);
  static TextStyle profileName = GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.primaryPurple);
  static TextStyle accountBalance = GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryPurple);
  static TextStyle transactionsLink = GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.primaryPurple);
  static TextStyle menuListItem = GoogleFonts.inter(fontSize: 15, color: AppColors.primaryPurple);
  static TextStyle balanceLabel = GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w500, color: AppColors.primaryPurple);
}