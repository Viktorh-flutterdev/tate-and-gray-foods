import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grey_food_app/blocs/auth/auth_bloc.dart';
import 'package:grey_food_app/blocs/auth/auth_event.dart';
import 'package:grey_food_app/blocs/auth/auth_service.dart';
import 'package:grey_food_app/models/user_model.dart';
import 'package:grey_food_app/screen/transaction_history_screen.dart';
import 'package:grey_food_app/screen/user_account_screen.dart';
import 'package:grey_food_app/utilities/theme.dart';
import 'package:grey_food_app/widget/biometric_toggle_tile.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 20,
              bottom: 20,
            ),
            color: AppColors.primaryPurple,
            child: Center(
              child: Text('My Account', style: AppTextStyles.screenHeading),
            ),
          ),

          Expanded(
            child: SafeArea(
              top: false,
              child: StreamBuilder<AppUser?>(
                stream: AuthService().getUserStream(),
                builder: (context, snapshot) {
                  final user = snapshot.data;
                  final name = user?.name ?? '';
                  final email = user?.email ?? '';
                  final balance = user?.balance ?? 0;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.lightLavender.withValues(alpha: 0.68),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.account_circle,
                                    size: 50,
                                    color: AppColors.primaryPurple,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(name, style: AppTextStyles.profileName),
                                        Text(email, style: AppTextStyles.menuListItem),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('\$${balance.toStringAsFixed(0)}', style: AppTextStyles.accountBalance),
                                      Text('Available Balance', style: AppTextStyles.balanceLabel),
                                    ],
                                  ),
                                GestureDetector(
                                  onTap: () => Navigator.push(context,
                                        MaterialPageRoute(builder: (context) => const TransactionHistoryScreen()),
                                      ),
                                    child: Row(
                                      children: [
                                        Text('Transactions', style: AppTextStyles.transactionsLink),
                                        Icon(Icons.keyboard_arrow_down, color: AppColors.primaryPurple),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                       _buildMenuTile(
                        icon: Icons.person_outline,
                        label: 'User Profile',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const UserProfileScreen()),
                        ),
                      ),
                        const Divider(),
                        _buildMenuTile(icon: Icons.help_outline, label: 'Help', onTap: () {}),
                        const Divider(),
                        const BiometricToggleTile(),
                          const Divider(),
                        _buildMenuTile(
                          icon: Icons.logout,
                          label: 'Log Out',
                          onTap: () => _confirmLogout(context),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuTile({required IconData icon, required String label, required VoidCallback? onTap}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.primaryPurple),
      title: Text(label, style: AppTextStyles.menuListItem),
      trailing: Icon(Icons.chevron_right, color: AppColors.primaryPurple),
      onTap: onTap,
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Log out?', style: AppTextStyles.authHeading.copyWith(fontSize: 20)),
        content: Text(
          'You\'ll need to log in again to access your account.',
          style: AppTextStyles.authLinkText,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Cancel', style: AppTextStyles.authLinkText),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<AuthBloc>().add(LoggedOut());
            },
            child: Text(
              'Log Out',
              style: AppTextStyles.authLinkText.copyWith(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}