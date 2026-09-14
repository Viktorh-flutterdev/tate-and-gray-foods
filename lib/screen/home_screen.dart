import 'package:flutter/material.dart';
import 'package:grey_food_app/utilities/theme.dart';
import 'package:grey_food_app/widget/app_logo.dart';
import 'package:grey_food_app/widget/bottom_nav_bar.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      AppLogo(
                        fontSize: 26,
                        foodsBorderColor: AppColors.primaryPurple,
                        foodsTextStyle: AppTextStyles.foodsTag.copyWith(fontSize: 14),
                      ),
                      const Spacer(),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () {},
                        icon: Icon(Icons.qr_code_scanner, color: AppColors.black, size: 22),
                      ),
                      const SizedBox(width: 16),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () {},
                        icon: Icon(Icons.notifications_none, color: AppColors.black, size: 22),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('Welcome, Grey', style: AppTextStyles.welcomeText.copyWith(fontSize: 16)),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBalanceCard(),
                    const SizedBox(height: 16),
                    Center(child: Text('MENU', style: AppTextStyles.menuHeading.copyWith(fontSize: 24))),
                    const SizedBox(height: 12),
                    GridView.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.3,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _buildMenuItem(icon: Icons.free_breakfast, label: 'Continental', price: '\$500'),
                        _buildMenuItem(icon: Icons.lunch_dining, label: 'Burger', price: '\$500'),
                        _buildMenuItem(icon: Icons.egg_alt, label: 'Special', price: '\$500'),
                        _buildMenuItem(icon: Icons.icecream, label: 'Ice Cream', price: '\$500'),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildPromoBanner(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(currentIndex: 0, onTap: (index) {}),
    );
  }

  Widget _buildBalanceCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primaryPurple,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Available Balance', style: AppTextStyles.cardLabel.copyWith(fontSize: 13)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text('\$5000', style: AppTextStyles.balanceAmount),
                    const SizedBox(width: 8),
                    Icon(Icons.visibility_outlined, color: AppColors.white, size: 20),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end, // right-aligns this whole column
                children: [
                  Text(
                    'Transaction History',
                    style: AppTextStyles.cardLabel.copyWith(fontSize: 13),
                    textAlign: TextAlign.right,
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    child: Text(
                      '+ Add Money',
                      style: AppTextStyles.addMoneyButton.copyWith(fontSize: 13),
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({required IconData icon, required String label, required String price}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              color: AppColors.lightLavender,
              child: Icon(icon, size: 28, color: AppColors.primaryPurple),
            ),
          ),
          Container(
            width: double.infinity,
            color: AppColors.primaryPurple,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label, style: AppTextStyles.menuItemLabel.copyWith(fontSize: 13)),
                Text(price, style: AppTextStyles.priceTag.copyWith(fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromoBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightLavender,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Special Deals For You', style: AppTextStyles.promoTitle),
                const SizedBox(height: 4),
                RichText(
                  text: TextSpan(
                    style: AppTextStyles.promoBody,
                    children: const [
                      TextSpan(text: 'Get our '),
                      TextSpan(text: 'Grilled chicken', style: TextStyle(fontWeight: FontWeight.bold)),
                      TextSpan(text: ' for as low as \$50'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deepPurple,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: Text('Go', style: AppTextStyles.goButton),
          ),
        ],
      ),
    );
  }
}