import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:grey_food_app/blocs/auth/auth_service.dart';
import 'package:grey_food_app/models/user_model.dart';
import 'package:grey_food_app/screen/add_money_screen.dart';
import 'package:grey_food_app/screen/qr_scanner_screen.dart';
import 'package:grey_food_app/screen/transaction_history_screen.dart';
import 'package:grey_food_app/utilities/theme.dart';
import 'package:grey_food_app/widget/app_logo.dart';

class _MenuItem {
  final String label;
  final String price;
  final String imageUrl;
  const _MenuItem({required this.label, required this.price, required this.imageUrl});
}

// Placeholder images for now — swap each imageUrl for a real dish photo
// (unsplash.com → search → right-click photo → Copy Image Address).
const List<_MenuItem> _menuItems = [
  _MenuItem(label: 'Continental', price: '\$500', imageUrl: 'https://picsum.photos/id/292/400/400'),
  _MenuItem(label: 'Burger', price: '\$500', imageUrl: 'https://picsum.photos/id/1080/400/400'),
  _MenuItem(label: 'Special', price: '\$500', imageUrl: 'https://picsum.photos/id/163/400/400'),
  _MenuItem(label: 'Ice Cream', price: '\$500', imageUrl: 'https://picsum.photos/id/431/400/400'),
];

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          // Fixed purple header — flush to the top, same pattern as Account/Order History
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 12, 20, 16),
            color: AppColors.primaryPurple,
            child: StreamBuilder<AppUser?>(
              stream: AuthService().getUserStream(),
              builder: (context, snapshot) {
                final user = snapshot.data;
                final firstName = (user?.name.isNotEmpty ?? false) ? user!.name.split(' ').first : '';

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        AppLogo(
                          fontSize: 26,
                          foodsBorderColor: AppColors.white,
                          foodsTextStyle: AppTextStyles.foodsTag.copyWith(fontSize: 14, color: AppColors.white),
                        ),
                        const Spacer(),
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                           onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const QrScannerScreen()),
                              ),
                          icon: Icon(Icons.qr_code_scanner, color: AppColors.white, size: 22),
                        ),
                        const SizedBox(width: 16),
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () {},
                          icon: Icon(Icons.notifications_none, color: AppColors.white, size: 22),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Welcome, $firstName',
                      style: AppTextStyles.welcomeText.copyWith(fontSize: 16, color: AppColors.white),
                    ),
                  ],
                );
              },
            ),
          ),

                Expanded(
        child: SafeArea(
          top: false,
          child: StreamBuilder<AppUser?>(
            stream: AuthService().getUserStream(),
            builder: (context, snapshot) {
              final balance = snapshot.data?.balance ?? 0;

              return LayoutBuilder(
                builder: (context, constraints) {
                  final height = constraints.maxHeight < 560 ? 560.0 : constraints.maxHeight;

                  return SingleChildScrollView(
                    child: SizedBox(
                      height: height,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildBalanceCard(context, balance),
                            const SizedBox(height: 16),
                            Center(child: Text('MENU', style: AppTextStyles.menuHeading.copyWith(fontSize: 24))),
                            const SizedBox(height: 10),
                            Expanded(
                              child: Column(
                                children: [
                                  Expanded(child: _menuRow(_menuItems[0], _menuItems[1])),
                                  const SizedBox(height: 12),
                                  Expanded(child: _menuRow(_menuItems[2], _menuItems[3])),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildPromoBanner(context),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
              ],
            ),
          );
        }

        Widget _buildBalanceCard(BuildContext context, double balance) {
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
                          Text('\$${balance.toStringAsFixed(0)}', style: AppTextStyles.balanceAmount),
                          const SizedBox(width: 8),
                          Icon(Icons.visibility_outlined, color: AppColors.white, size: 20),
                        ],
                      ),
                    ],
                  ),
                ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const TransactionHistoryScreen()),
                  ),
                  child: Text(
                    'Transaction History',
                    style: AppTextStyles.cardLabel.copyWith(fontSize: 13),
                    textAlign: TextAlign.right,
                  ),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AddMoneyScreen()),
                  ),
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

  Widget _buildMenuItem(_MenuItem item) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          Expanded(
            child: CachedNetworkImage(
              imageUrl: item.imageUrl,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                color: AppColors.lightLavender,
                child: const Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                color: AppColors.lightLavender,
                child: Icon(Icons.image_not_supported_outlined, color: AppColors.primaryPurple),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            color: AppColors.primaryPurple,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(item.label, style: AppTextStyles.menuItemLabel.copyWith(fontSize: 13)),
                Text(item.price, style: AppTextStyles.priceTag.copyWith(fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

    Widget _menuRow(_MenuItem left, _MenuItem right) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(child: _buildMenuItem(left)),
      const SizedBox(width: 12),
      Expanded(child: _buildMenuItem(right)),
    ],
  );
}

  Widget _buildPromoBanner(BuildContext context) {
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
            onPressed: () => _showPromoSheet(context),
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

  void _showPromoSheet(BuildContext context) {
    showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.lightLavender,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Special Deals For You', style: AppTextStyles.authHeading.copyWith(fontSize: 22)),
          const SizedBox(height: 12),
          RichText(
            text: TextSpan(
              style: AppTextStyles.authLinkText.copyWith(fontSize: 16),
              children: const [
                TextSpan(text: 'Get our '),
                TextSpan(text: 'Grilled chicken', style: TextStyle(fontWeight: FontWeight.bold)),
                TextSpan(text: ' for as low as \$50.'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ordering opens soon. We\'ll let you know when this deal is ready to claim.',
            style: AppTextStyles.filterTabText,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(sheetContext),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryPurple,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: Text('Got it', style: AppTextStyles.authButton.copyWith(fontSize: 18)),
            ),
          ),
        ],
      ),
    ),
  );
  }
}