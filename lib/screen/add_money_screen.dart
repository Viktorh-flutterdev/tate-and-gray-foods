import 'package:flutter/material.dart';
import 'package:grey_food_app/blocs/auth/auth_service.dart';
import 'package:grey_food_app/services/notification_service.dart';
import 'package:grey_food_app/utilities/theme.dart';
import 'package:grey_food_app/widget/app_error_dialog.dart';
import 'package:grey_food_app/widget/custom_text_field.dart';

class AddMoneyScreen extends StatefulWidget {
  const AddMoneyScreen({super.key});

  @override
  State<AddMoneyScreen> createState() => _AddMoneyScreenState();
}

class _AddMoneyScreenState extends State<AddMoneyScreen> {
  final _amountController = TextEditingController();
  final _authService = AuthService();
  bool _isProcessing = false;

  static const List<int> _quickAmounts = [500, 1000, 2000, 5000];

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _handleAddMoney() async {
    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid amount')),
      );
      return;
    }

    setState(() => _isProcessing = true);

    try {
      // Simulated network delay, since there's no real payment gateway behind this
      await Future.delayed(const Duration(seconds: 2));
      await _authService.addMoney(amount: amount, description: 'Wallet top-up');
      await NotificationService().addNotification(
  title: 'Wallet funded',
  body: '\$${amount.toStringAsFixed(0)} was added to your wallet.',
);

      if (!mounted) return;
      await showAppErrorDialog(
        context,
        title: 'Money Added',
        message: '\$${amount.toStringAsFixed(0)} has been added to your wallet.',
      );
      if (!mounted) return;
      Navigator.pop(context);
    } on Exception catch (_) {
      if (!mounted) return;
      showAppErrorDialog(
        context,
        title: 'Something went wrong',
        message: 'Could not add money. Please try again.',
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 20, bottom: 20),
            color: AppColors.primaryPurple,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text('Add Money', style: AppTextStyles.screenHeading),
                Positioned(
                  left: 4,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_back, color: AppColors.white),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Amount', style: AppTextStyles.balanceLabel.copyWith(fontSize: 13)),
                    const SizedBox(height: 8),
                    CustomTextField(
                      hint: '0.00',
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: _quickAmounts.map((value) {
                        return GestureDetector(
                          onTap: () => setState(() => _amountController.text = value.toString()),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.lightLavender,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text('\$$value', style: AppTextStyles.filterTabText),
                          ),
                        );
                      }).toList(),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isProcessing ? null : _handleAddMoney,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryPurple,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                        child: _isProcessing
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(color: AppColors.white, strokeWidth: 2),
                              )
                            : Text('Add Money', style: AppTextStyles.authButton),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}