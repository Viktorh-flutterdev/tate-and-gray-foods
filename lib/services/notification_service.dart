import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:grey_food_app/models/notification_model.dart';

class NotificationService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  StreamSubscription<RemoteMessage>? _foregroundSub;
  StreamSubscription<RemoteMessage>? _openedSub;

  CollectionReference<Map<String, dynamic>>? get _collection {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    return _firestore.collection('users').doc(uid).collection('notifications');
  }

  Future<void> startListening({
    required void Function(RemoteMessage message) onForegroundMessage,
  }) async {
    try {
      await _messaging.requestPermission();
      if (kDebugMode) {
        final token = await _messaging.getToken();
        debugPrint('FCM TOKEN: $token');
      }
    } catch (_) {
      // e.g. iOS without APNs set up: push won't work, but the app should.
    }

    _foregroundSub = FirebaseMessaging.onMessage.listen((message) {
      _saveMessage(message);
      onForegroundMessage(message);
    });

    _openedSub = FirebaseMessaging.onMessageOpenedApp.listen(_saveMessage);

    final initial = await _messaging.getInitialMessage();
    if (initial != null) await _saveMessage(initial);
  }

  void stopListening() {
    _foregroundSub?.cancel();
    _openedSub?.cancel();
  }

  Future<void> _saveMessage(RemoteMessage message) async {
    final collection = _collection;
    final notification = message.notification;
    if (collection == null || notification == null) return;

    try {
      final doc = message.messageId != null
          ? collection.doc(message.messageId)
          : collection.doc();

      // Don't overwrite (and un-read) a message we've already saved.
      if ((await doc.get()).exists) return;

      await doc.set({
        'title': notification.title ?? '',
        'body': notification.body ?? '',
        'createdAt': DateTime.now(),
        'isRead': false,
      });
    } on Exception catch (_) {}
  }

  // For the app's own events, like a wallet top-up.
  Future<void> addNotification({required String title, required String body}) async {
    final collection = _collection;
    if (collection == null) return;

    try {
      await collection.add({
        'title': title,
        'body': body,
        'createdAt': DateTime.now(),
        'isRead': false,
      });
    } on Exception catch (_) {}
  }

  Stream<List<AppNotification>> getNotificationsStream() {
    final collection = _collection;
    if (collection == null) return Stream.value([]);

    return collection
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AppNotification.fromMap(doc.id, doc.data()))
            .toList());
  }

  Stream<int> getUnreadCountStream() {
    final collection = _collection;
    if (collection == null) return Stream.value(0);

    return collection
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.size);
  }

  Future<void> markAsRead(String id) async {
    await _collection?.doc(id).update({'isRead': true});
  }

  Future<void> markAllAsRead() async {
    final collection = _collection;
    if (collection == null) return;

    final unread = await collection.where('isRead', isEqualTo: false).get();
    final batch = _firestore.batch();
    for (final doc in unread.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }
}