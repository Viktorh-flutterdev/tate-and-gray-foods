import 'package:flutter/material.dart';
import 'package:grey_food_app/utilities/theme.dart';
import 'package:grey_food_app/widget/bottom_nav_bar.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          // Flush purple header — same pattern as Account screen
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 20,
              bottom: 20,
            ),
            color: AppColors.primaryPurple,
            child: Center(
              child: Text('Order History', style: AppTextStyles.screenHeading),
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
                    // Filter row: "All Order" / "Order Status" dropdown pills
                    Row(
                      children: [
                        Expanded(child: _buildFilterPill('All Order')),
                        const SizedBox(width: 12),
                        Expanded(child: _buildFilterPill('Order Status')),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Empty state box
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.lightLavender,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Align(
                          alignment: Alignment.center,
                          child: Text(
                            'Your Order will appear here',
                            style: AppTextStyles.emptyStateText,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 2,
        onTap: (index) {},
      ),
    );
  }

  Widget _buildFilterPill(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.lightLavender,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.filterTabText),
          Icon(Icons.keyboard_arrow_down, color: AppColors.primaryPurple, size: 20),
        ],
      ),
    );
  }
}