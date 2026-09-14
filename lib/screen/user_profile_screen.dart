import 'package:flutter/material.dart';
import 'package:grey_food_app/utilities/theme.dart';
import 'package:grey_food_app/widget/bottom_nav_bar.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: AppColors.white,
    body: Column(
      children: [
        // Purple header — now OUTSIDE SafeArea, flows behind status bar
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

        // Everything else stays inside SafeArea
        Expanded(
          child: SafeArea(
            top: false, // purple header already handled the top
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile card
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
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Jordan Grey', style: AppTextStyles.profileName),
                                  Text('Jordangrey@gmail.com', style: AppTextStyles.menuListItem),
                                ],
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
                                  Text('\$5000', style: AppTextStyles.accountBalance),
                                  Text('Available Balance', style: AppTextStyles.balanceLabel),
                                ],
                              ),
                              Row(
                                children: [
                                  Text('Transactions', style: AppTextStyles.transactionsLink),
                                  Icon(Icons.keyboard_arrow_down, color: AppColors.primaryPurple),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    _buildMenuTile(icon: Icons.person_outline, label: 'User Profile'),
                    const Divider(),
                    _buildMenuTile(icon: Icons.help_outline, label: 'Help'),
                    const Divider(),
                    _buildMenuTile(icon: Icons.logout, label: 'Log Out'),// ...profile card, menu tiles — unchanged
                ],
              ),
            ),
          ),
        ),
      ],
    ),
    bottomNavigationBar: CustomBottomNavBar(
      currentIndex: 3,
      onTap: (index) {},
    ),
  );
}

  Widget _buildMenuTile({required IconData icon, required String label}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.primaryPurple),
      title: Text(label, style: AppTextStyles.menuListItem),
      trailing: Icon(Icons.chevron_right, color: AppColors.primaryPurple),
      onTap: () {},
    );
  }
}