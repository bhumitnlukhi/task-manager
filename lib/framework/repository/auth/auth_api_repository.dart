import 'package:firebase/framework/provider/local_storage/local_storage.dart';
import 'package:firebase/framework/repository/firebase_repository/firebase_auth_services.dart';
import 'package:firebase/framework/repository/auth/model/user_model.dart';

/// Repository for auth functions
class AuthRepository {
  final FirebaseAuthService _firebaseAuthService = FirebaseAuthService();

  /// Register new user
  Future<UserModel> register({
    required String email,
    required String password,
  }) async {
    try {
      final user = await _firebaseAuthService.registerWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (user != null) {
        final token = await _firebaseAuthService.currentUser?.getIdToken();
        if (token != null) {
          await LocalStorageService.saveUserToken(token);
        }
        return user;
      } else {
        throw Exception('Registration failed');
      }
    } catch (e) {
      throw Exception('Registration failed: $e');
    }
  }

  /// Sign in existing user
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final user = await _firebaseAuthService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (user != null) {
        final token = await _firebaseAuthService.currentUser?.getIdToken();
        if (token != null) {
          await LocalStorageService.saveUserToken(token);
        }
        return user;
      } else {
        throw Exception('Sign in failed');
      }
    } catch (e) {
      throw Exception('Sign in failed: $e');
    }
  }

  /// Sign out user
  Future<void> signOut() async {
    try {
      await _firebaseAuthService.signOut();
      await LocalStorageService.clearUserData();
    } catch (e) {
      throw Exception('Sign out failed: $e');
    }
  }

  /// Check if user is authenticated
  Future getCurrentUser() async {
    try {
      // Check if user has valid token
      final token = await LocalStorageService.getUserToken();
      if (token != null && _firebaseAuthService.currentUser != null) {
        return  token;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

}