import 'package:flutter/material.dart';
import 'package:grey_food_app/utilities/theme.dart';

Future<void> showAppErrorDialog(
  BuildContext context, {
  required String title,
  required String message,
}) {
  return showDialog(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(title, style: AppTextStyles.authHeading.copyWith(fontSize: 20)),
      content: Text(message, style: AppTextStyles.authLinkText),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'OK',
            style: AppTextStyles.authLinkText.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    ),
  );
}