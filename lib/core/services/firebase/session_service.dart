import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'auth_service.dart';
import 'firestore_models.dart';

/// Resolves the signed-in user's `AppUserProfile` (`storeId`, `role`, `uid`).
class SessionService {
  SessionService({AuthService? authService})
      : _authService = authService ?? AuthService();

  final AuthService _authService;

  static AppUserProfile? _cachedProfile;

  bool get isFirebaseReady => Firebase.apps.isNotEmpty;

  String? get currentUid =>
      isFirebaseReady ? FirebaseAuth.instance.currentUser?.uid : null;

  Future<AppUserProfile?> getCurrentProfile({bool refresh = false}) async {
    if (!isFirebaseReady) return null;
    final uid = currentUid;
    if (uid == null) {
      _cachedProfile = null;
      return null;
    }
    if (!refresh && _cachedProfile?.uid == uid) {
      return _cachedProfile;
    }
    _cachedProfile = await _authService.fetchUserProfile(uid);
    return _cachedProfile;
  }

  Future<String?> getStoreId() async {
    final profile = await getCurrentProfile();
    return profile?.storeId;
  }

  static void clearCache() => _cachedProfile = null;
}
