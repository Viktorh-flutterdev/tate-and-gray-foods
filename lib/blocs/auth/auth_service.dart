import 'dart:math';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:grey_food_app/models/transaction_model.dart';
import 'package:grey_food_app/models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:package_info_plus/package_info_plus.dart';

enum AuthCheckResult { authenticated, unverified, unauthenticated, newDevice } 

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<AppUser?> getUserStream() {
  final uid = _auth.currentUser?.uid;
  if (uid == null) return Stream.value(null);

  return _firestore.collection('users').doc(uid).snapshots().map((doc) {
    if (!doc.exists) return null;
    return AppUser.fromMap(doc.id, doc.data()!);
  });
}

  User? get currentUser => _auth.currentUser;

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required String phoneNumber,
  }) async {
    // Step 1: create the real Firebase Auth account
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = credential.user!.uid;

    // Step 2: write their profile to Firestore
    // Wrapped separately so we can tell WHICH step failed if something breaks
    await _createUserProfile(uid: uid, email: email, phoneNumber: phoneNumber, name: name);

    // Step 3: kick off verification — both paths
    await credential.user!.sendEmailVerification(); // real link
    await _generateAndStoreOtp(uid: uid, email: email); // simulated code
  }

  Future<void> _createUserProfile({
    required String uid,
    required String name,
    required String email,
    required String phoneNumber,
  }) async {
    final user = AppUser(
      uid: uid,
      name: name,
      email: email,
      phoneNumber: phoneNumber,
      balance: 0,
      isVerified: false,
      createdAt: DateTime.now(),
    );

  await _firestore.collection('users').doc(uid).set(user.toMap());
}

  Future<void> _generateAndStoreOtp({required String uid, required String email}) async {
    final otp = (100000 + Random().nextInt(900000)).toString(); // 6-digit code
    final expiresAt = DateTime.now().add(const Duration(minutes: 10));

    await _firestore.collection('users').doc(uid).update({
      'otpCode': otp,
      'otpExpiresAt': expiresAt,
    });

    // For now, since sending isn't real, this is how you'll SEE the code
    // during testing:
    print('SIMULATED OTP for $email: $otp');
  }

  // Called from the Verification/Resend button
  Future<void> resendVerification() async {
    final user = _auth.currentUser;
    if (user == null) return;

    await user.sendEmailVerification();
    await _generateAndStoreOtp(uid: user.uid, email: user.email ?? '');
  }

  // Repairs a "ghost" account — Auth exists but Firestore profile is missing
  // (covers the partial-failure scenario we flagged earlier)
  Future<void> ensureProfileExists() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (!doc.exists) {
      await _createUserProfile(
        uid: user.uid,
        email: user.email ?? '',
        phoneNumber: '',
        name: '',
      );
    }
  }

  Future<void> signIn({
  required String email,
  required String password,
}) async {
  final credential = await _auth.signInWithEmailAndPassword(
    email: email,
    password: password,
  );

  // Safety net for the "ghost account" scenario we discussed
  await ensureProfileExists();

  // Keep Firestore's isVerified flag in sync with Firebase's real flag,
  // in case they verified via the real email link (not our OTP)
  await credential.user!.reload();
  if (credential.user!.emailVerified) {
    await _firestore.collection('users').doc(credential.user!.uid).update({
      'isVerified': true,
    });
  }
}

Future<void> signOut() async {
  await _auth.signOut();
}

// Checks: has the app been updated since we last opened it?
// Returns true if a forced sign-out should happen.
Future<bool> _hasAppBeenUpdated() async {
  final prefs = await SharedPreferences.getInstance();
  final packageInfo = await PackageInfo.fromPlatform();
  final currentVersion = packageInfo.version;
  final lastKnownVersion = prefs.getString('lastKnownVersion');

  if (lastKnownVersion != currentVersion) {
    await prefs.setString('lastKnownVersion', currentVersion);
    return lastKnownVersion != null; // false on the very first-ever launch
  }
  return false;
}

Future<bool> hasAccountOnDevice() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool('hasAccountOnDevice') ?? false;
}

Future<void> markAccountOnDevice() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('hasAccountOnDevice', true);
}

// The main check AuthBloc will call on app start
Future<AuthCheckResult> checkAuthStatus() async {
  if (await _hasAppBeenUpdated()) {
    await signOut();
    return AuthCheckResult.unauthenticated;
  }

  final user = _auth.currentUser;
  if (user == null) {
    final hasAccount = await hasAccountOnDevice();
    return hasAccount
        ? AuthCheckResult.unauthenticated
        : AuthCheckResult.newDevice;
  }

  try {
    await ensureProfileExists();
    await user.reload();
  } on Exception catch (_) {
    // Offline or Firebase unreachable: carry on with what's saved on the device.
  }

  if (_auth.currentUser?.emailVerified ?? false) {
    return AuthCheckResult.authenticated;
  }

  final verified = await _readVerifiedFlag(user.uid);
  return verified ? AuthCheckResult.authenticated : AuthCheckResult.unverified;
}

Future<bool> _readVerifiedFlag(String uid) async {
  final ref = _firestore.collection('users').doc(uid);
  try {
    final doc = await ref.get();
    return doc.data()?['isVerified'] ?? false;
  } on Exception catch (_) {
    // Offline: Firestore keeps a copy on the device, so try that.
    try {
      final cached = await ref.get(const GetOptions(source: Source.cache));
      return cached.data()?['isVerified'] ?? false;
    } on Exception catch (_) {
      return false;
    }
  }
}

Future<void> sendPasswordReset(String email) async {
  await _auth.sendPasswordResetEmail(email: email);
}

Future<bool> verifyOtp(String enteredCode) async {
  final user = _auth.currentUser;
  if (user == null) return false;

  final doc = await _firestore.collection('users').doc(user.uid).get();
  final data = doc.data();
  if (data == null) return false;

  final storedOtp = data['otpCode'];
  final expiresAt = (data['otpExpiresAt'] as Timestamp?)?.toDate();

  if (storedOtp == null || expiresAt == null) return false;
  if (DateTime.now().isAfter(expiresAt)) return false; // expired
  if (enteredCode != storedOtp) return false;

  await _firestore.collection('users').doc(user.uid).update({'isVerified': true});
  return true;
}

Future<bool> checkEmailVerified() async {
  final user = _auth.currentUser;
  if (user == null) return false;

  await user.reload();
  final refreshedUser = _auth.currentUser;

  if (refreshedUser != null && refreshedUser.emailVerified) {
    await _firestore.collection('users').doc(refreshedUser.uid).update({'isVerified': true});
    return true;
  }
  return false;
}

Future<void> updateName(String name) async {
  final user = _auth.currentUser;
  if (user == null) return;
  await _firestore.collection('users').doc(user.uid).update({'name': name});
}

Future<void> addMoney({required double amount, required String description}) async {
  final user = _auth.currentUser;
  if (user == null) throw Exception('Not logged in');

  final userRef = _firestore.collection('users').doc(user.uid);
  final transactionRef = _firestore.collection('transactions').doc();

  await _firestore.runTransaction((txn) async {
    final snapshot = await txn.get(userRef);
    final currentBalance = (snapshot.data()?['balance'] ?? 0).toDouble();

    txn.update(userRef, {'balance': currentBalance + amount});
    txn.set(transactionRef, {
      'userId': user.uid,
      'type': 'credit',
      'amount': amount,
      'description': description,
      'createdAt': DateTime.now(),
    });
  });
}

Stream<List<AppTransaction>> getTransactionsStream() {
  final uid = _auth.currentUser?.uid;
  if (uid == null) return Stream.value([]);

  return _firestore
      .collection('transactions')
      .where('userId', isEqualTo: uid)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) =>
          snapshot.docs.map((doc) => AppTransaction.fromMap(doc.id, doc.data())).toList());
}


}