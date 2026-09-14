import 'package:flutter/material.dart';
import 'package:grey_food_app/utilities/theme.dart';
import 'package:grey_food_app/widget/bottom_nav_bar.dart';
import '../models/restaurant_model.dart';

class NearbyScreen extends StatefulWidget {
  const NearbyScreen({super.key});

  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  int _selectedFilterIndex = 0;
  final List<String> _filters = ['Nearest', 'Top rated', 'Fastest delivery', 'Offers'];

  final List<Restaurant> _restaurants = [
    Restaurant(
      name: 'Tate&Gray Foods',
      cuisine: 'Continental, Burgers, Ice cream',
      rating: 4.8,
      distanceKm: 0.6,
      deliveryTime: '15-25 min',
      isOpen: true,
      icon: Icons.restaurant,
      iconBackgroundColor: AppColors.lightLavender,
    ),
    Restaurant(
      name: "Mama Nkechi's Kitchen",
      cuisine: 'Local dishes, Soups',
      rating: 4.6,
      distanceKm: 1.2,
      deliveryTime: '25-35 min',
      isOpen: true,
      icon: Icons.soup_kitchen,
      iconBackgroundColor: AppColors.lightLavender,
    ),
    Restaurant(
      name: 'Slice House',
      cuisine: 'Pizza, Fast food',
      rating: 4.3,
      distanceKm: 2.4,
      deliveryTime: '30-40 min',
      isOpen: false,
      icon: Icons.local_pizza,
      iconBackgroundColor: AppColors.lightLavender,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          // Fixed: delivery address bar — flush to the very top
          Container(
            width: double.infinity,
            color: AppColors.primaryPurple,
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.of(context).padding.top + 16,
              20,
              16,
            ),
            child: InkWell(
              onTap: () {
                // later: open location picker
              },
              child: Row(
                children: [
                  Icon(Icons.location_on, color: AppColors.white, size: 22),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Delivering to', style: AppTextStyles.balanceLabel.copyWith(color: AppColors.lightLavender)),
                      Text('Lekki Phase 1, Lagos', style: AppTextStyles.cardLabel),
                    ],
                  ),
                  const Spacer(),
                  Icon(Icons.keyboard_arrow_down, color: AppColors.white),
                ],
              ),
            ),
          ),

          // Everything below — safe-padded, but top skipped since header handled it
          Expanded(
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  // Search bar
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.lightLavender.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Search restaurants or dishes',
                          hintStyle: AppTextStyles.filterTabText,
                          prefixIcon: Icon(Icons.search, color: AppColors.primaryPurple),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ),

                  // Filter chips row
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _filters.length,
                      itemBuilder: (context, index) {
                        final isSelected = index == _selectedFilterIndex;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedFilterIndex = index),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.primaryPurple : AppColors.lightLavender.withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _filters[index],
                                style: AppTextStyles.filterTabText.copyWith(
                                  color: isSelected ? AppColors.white : AppColors.primaryPurple,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Scrollable restaurant list
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _restaurants.length,
                      itemBuilder: (context, index) {
                        return _buildRestaurantCard(_restaurants[index]);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomNavBar(currentIndex: 1, onTap: (index) {}),
    );
  }

  Widget _buildRestaurantCard(Restaurant restaurant) {
    return Opacity(
      opacity: restaurant.isOpen ? 1.0 : 0.6,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.inputBorder.withValues(alpha: 0.3)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: restaurant.iconBackgroundColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(restaurant.icon, size: 28, color: AppColors.primaryPurple),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          restaurant.name,
                          style: AppTextStyles.menuListItem.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (!restaurant.isOpen)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.deepPurple.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text('Closed', style: AppTextStyles.filterTabText.copyWith(fontSize: 10)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(restaurant.cuisine, style: AppTextStyles.filterTabText.copyWith(fontSize: 12)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.star, size: 13, color: Colors.amber),
                      const SizedBox(width: 2),
                      Text('${restaurant.rating}', style: AppTextStyles.filterTabText.copyWith(fontSize: 12)),
                      const SizedBox(width: 10),
                      Icon(Icons.location_on, size: 13, color: AppColors.primaryPurple),
                      const SizedBox(width: 2),
                      Text('${restaurant.distanceKm} km', style: AppTextStyles.filterTabText.copyWith(fontSize: 12)),
                      if (restaurant.isOpen) ...[
                        const SizedBox(width: 10),
                        Icon(Icons.access_time, size: 13, color: AppColors.primaryPurple),
                        const SizedBox(width: 2),
                        Text(restaurant.deliveryTime, style: AppTextStyles.filterTabText.copyWith(fontSize: 12)),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}