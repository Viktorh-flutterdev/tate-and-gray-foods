import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:grey_food_app/blocs/auth/auth_service.dart';
import 'package:grey_food_app/models/transaction_model.dart';
import 'package:grey_food_app/utilities/theme.dart';

class TransactionHistoryScreen extends StatelessWidget {
  const TransactionHistoryScreen({super.key});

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
                Text('Transaction History', style: AppTextStyles.screenHeading),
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
              child: StreamBuilder<List<AppTransaction>>(
                stream: AuthService().getTransactionsStream(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final transactions = snapshot.data!;
                  if (transactions.isEmpty) {
                    return Center(
                      child: Text('No transactions yet', style: AppTextStyles.filterTabText),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: transactions.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, index) {
                      final tx = transactions[index];
                      final isCredit = tx.type == TransactionType.credit;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          isCredit ? Icons.arrow_downward : Icons.arrow_upward,
                          color: isCredit ? Colors.green : Colors.red,
                        ),
                        title: Text(tx.description, style: AppTextStyles.menuListItem),
                        subtitle: Text(
                          DateFormat('MMM d, yyyy · h:mm a').format(tx.createdAt),
                          style: AppTextStyles.filterTabText.copyWith(fontSize: 12),
                        ),
                        trailing: Text(
                          '${isCredit ? '+' : '-'}\$${tx.amount.toStringAsFixed(0)}',
                          style: AppTextStyles.priceTag.copyWith(
                            color: isCredit ? Colors.green : Colors.red,
                            fontSize: 15,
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
}