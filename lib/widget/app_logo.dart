import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grey_food_app/utilities/theme.dart';

class AppLogo extends StatelessWidget {
  final double fontSize;
  final Color foodsBorderColor;
  final TextStyle foodsTextStyle;

  const AppLogo({
    super.key,
    this.fontSize = 40,
    required this.foodsBorderColor,
    required this.foodsTextStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          children: [
            Text(
              'Tate&Gray',
              style: GoogleFonts.irishGrover(
                fontSize: fontSize,
                foreground: Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = fontSize * 0.075
                  ..color = AppColors.primaryPurple,
              ),
            ),
            Text(
              'Tate&Gray',
              style: GoogleFonts.irishGrover(fontSize: fontSize, color: AppColors.white),
            ),
          ],
        ),
        SizedBox(width: fontSize * 0.2),
        Container(
          padding: EdgeInsets.symmetric(horizontal: fontSize * 0.1, vertical: fontSize * 0.025),
          decoration: BoxDecoration(
            border: Border.all(color: foodsBorderColor, width: 1.5),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text('Foods', style: foodsTextStyle),
        ),
      ],
    );
  }
}