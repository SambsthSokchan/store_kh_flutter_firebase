import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../router/app_routes.dart';
import 'firestore_models.dart';

/// Handles Email/Password + +855 Phone OTP authentication, credential linking,
/// password reset, and role lookup from `users/{uid}`.
class AuthService {
  AuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _authOverride = auth,
        _firestoreOverride = firestore;

  final FirebaseAuth? _authOverride;
  final FirebaseFirestore? _firestoreOverride;

  bool get isFirebaseReady => Firebase.apps.isNotEmpty;

  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;
  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  User? get currentUser => isFirebaseReady ? _auth.currentUser : null;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Normalizes a Cambodian phone number to E.164 (`+855...`).
  String normalizeKhPhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.startsWith('+855')) return digits;
    if (digits.startsWith('855')) return '+$digits';
    if (digits.startsWith('0')) return '+855${digits.substring(1)}';
    return '+855$digits';
  }

  /// Signs in with Email & Password.
  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Registers a new account with Email & Password.
  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
  }) {
    return _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Sends a 6-digit SMS OTP for +855 Phone login, registration, or reset.
  Future<String> sendPhoneOtp(String phoneNumber) async {
    final completer = Completer<String>();
    final formatted = normalizeKhPhone(phoneNumber);

    await _auth.verifyPhoneNumber(
      phoneNumber: formatted,
      verificationCompleted: (credential) async {
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: (error) {
        if (!completer.isCompleted) completer.completeError(error);
      },
      codeSent: (verificationId, _) {
        if (!completer.isCompleted) completer.complete(verificationId);
      },
      codeAutoRetrievalTimeout: (verificationId) {
        if (!completer.isCompleted) completer.complete(verificationId);
      },
    );

    return completer.future;
  }

  /// Verifies the 6-digit SMS code and signs the user in.
  Future<UserCredential> verifyOtp({
    required String verificationId,
    required String smsCode,
  }) {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode.trim(),
    );
    return _auth.signInWithCredential(credential);
  }

  /// Links an optional Email & Password credential to the signed-in phone user.
  Future<UserCredential?> linkEmailCredential({
    required String email,
    required String password,
  }) async {
    final user = _auth.currentUser;
    if (user == null || email.trim().isEmpty || password.isEmpty) return null;
    final credential = EmailAuthProvider.credential(
      email: email.trim(),
      password: password,
    );
    return user.linkWithCredential(credential);
  }

  /// Sends a password reset email for Email/Password accounts.
  Future<void> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  /// Creates `stores/{storeId}` and `users/{uid}` (`role: 'owner'`) after Step 3.
  Future<void> createOwnerAndStore({
    required String uid,
    required String ownerName,
    required String ownerPhone,
    String? ownerEmail,
    required String storeName,
    required String businessType,
    required String storePhone,
    required String address,
    String? storeCode,
  }) async {
    final storeRef = _firestore.collection('stores').doc();
    final batch = _firestore.batch();
    final code = (storeCode != null && storeCode.trim().isNotEmpty)
        ? storeCode.trim().toUpperCase()
        : 'SK-${storeRef.id.substring(0, 4).toUpperCase()}';

    batch.set(storeRef, {
      'name': storeName.trim(),
      'businessType': businessType,
      'phone': normalizeKhPhone(storePhone),
      'address': address.trim(),
      'storeCode': code,
      'exchangeRate': 4100,
      'planStatus': 'trial',
      'ownerUid': uid,
      'createdAt': FieldValue.serverTimestamp(),
    });

    batch.set(_firestore.collection('users').doc(uid), {
      'name': ownerName.trim(),
      'phone': normalizeKhPhone(ownerPhone),
      if (ownerEmail != null && ownerEmail.trim().isNotEmpty)
        'email': ownerEmail.trim(),
      'role': UserRole.owner.value,
      'storeId': storeRef.id,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  /// Creates `users/{uid}` for self-registered staff (`sales_staff` or `stock_keeper`).
  /// Resolves custom `storeCode` (e.g. `SBSC01`) to the matching `storeId`.
  Future<void> createStaffProfile({
    required String uid,
    required String name,
    required String phone,
    String? email,
    required UserRole role,
    required String storeId,
  }) async {
    var resolvedStoreId = storeId.trim();
    final byCode = await _firestore
        .collection('stores')
        .where('storeCode', isEqualTo: resolvedStoreId.toUpperCase())
        .limit(1)
        .get();
    if (byCode.docs.isNotEmpty) {
      resolvedStoreId = byCode.docs.first.id;
    }

    return _firestore.collection('users').doc(uid).set({
      'name': name.trim(),
      if (phone.trim().isNotEmpty) 'phone': normalizeKhPhone(phone),
      if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
      'role': role.value,
      'storeId': resolvedStoreId,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Fetches the user's role (`super_admin`, `owner`, `stock_keeper`, `sales_staff`)
  /// and `storeId` from `users/{uid}`.
  Future<AppUserProfile?> fetchUserProfile(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return AppUserProfile.fromDoc(doc);
  }

  /// Maps `UserRole` to the initial dashboard route.
  String routeForRole(UserRole role) {
    return switch (role) {
      UserRole.superAdmin => AppRoutes.superAdminOverview,
      UserRole.owner => AppRoutes.ownerDashboard,
      UserRole.stockKeeper => AppRoutes.stockKeeperDashboard,
      UserRole.salesStaff => AppRoutes.salesStaffDashboard,
    };
  }

  Future<void> signOut() => _auth.signOut();
}
