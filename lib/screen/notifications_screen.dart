import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:grey_food_app/models/notification_model.dart';
import 'package:grey_food_app/services/notification_service.dart';
import 'package:grey_food_app/utilities/theme.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _service = NotificationService();
  late final Stream<List<AppNotification>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = _service.getNotificationsStream();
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
                Text('Notifications', style: AppTextStyles.screenHeading),
                Positioned(
                  left: 4,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_back, color: AppColors.white),
                  ),
                ),
                Positioned(
                  right: 8,
                  child: TextButton(
                    onPressed: _service.markAllAsRead,
                    child: Text(
                      'Mark all read',
                      style: AppTextStyles.screenHeading.copyWith(fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: StreamBuilder<List<AppNotification>>(
                stream: _stream,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Text('Something went wrong. Please try again.', style: AppTextStyles.filterTabText),
                    );
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final notifications = snapshot.data!;
                  if (notifications.isEmpty) {
                    return Center(
                      child: Text('No notifications yet', style: AppTextStyles.filterTabText),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: notifications.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, index) {
                      final n = notifications[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        onTap: n.isRead ? null : () => _service.markAsRead(n.id),
                        leading: CircleAvatar(
                          backgroundColor: AppColors.lightLavender,
                          child: Icon(Icons.notifications, color: AppColors.primaryPurple, size: 20),
                        ),
                        title: Text(
                          n.title,
                          style: AppTextStyles.menuListItem.copyWith(
                            fontWeight: n.isRead ? FontWeight.normal : FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(n.body, style: AppTextStyles.filterTabText.copyWith(fontSize: 13)),
                            const SizedBox(height: 4),
                            Text(
                              DateFormat('MMM d · h:mm a').format(n.createdAt),
                              style: AppTextStyles.filterTabText.copyWith(fontSize: 11),
                            ),
                          ],
                        ),
                        trailing: n.isRead
                            ? null
                            : Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryPurple,
                                  shape: BoxShape.circle,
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