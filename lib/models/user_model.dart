import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String name;
  final String email;
  final String phoneNumber;
  final double balance;
  final bool isVerified;
  final DateTime createdAt;

  const AppUser({
    required this.uid,
    required this.email,
    required this.phoneNumber,
    required this.balance,
    required this.isVerified,
    required this.createdAt, 
    required this.name,
  });

  // Converts this object INTO a format Firestore can store
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phoneNumber': phoneNumber,
      'balance': balance,
      'isVerified': isVerified,
      'createdAt': createdAt,
    };
  }

  // Converts data COMING BACK from Firestore into this object
  factory AppUser.fromMap(String uid, Map<String, dynamic> map) {
    return AppUser(
      uid: uid,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      balance: (map['balance'] ?? 0).toDouble(),
      isVerified: map['isVerified'] ?? false,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }
}