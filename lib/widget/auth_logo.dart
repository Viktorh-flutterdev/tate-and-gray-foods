import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grey_food_app/utilities/theme.dart';

class AuthLogo extends StatelessWidget {
  const AuthLogo({super.key});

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
                fontSize: 40,
                foreground: Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 5
                  ..color = AppColors.primaryPurple,
              ),
            ),
            Text('Tate&Gray', style: AppTextStyles.logo),
          ],
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 0),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.authDarkText, width: 1.5),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text('Foods', style: AppTextStyles.authFoodsTag),
        ),
      ],
    );
  }
}