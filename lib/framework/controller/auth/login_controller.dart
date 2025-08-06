import 'package:firebase/framework/repository/auth/auth_api_repository.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final loginController = ChangeNotifierProvider((ref) => LoginController());

class LoginController extends ChangeNotifier {

  ///Dispose Controller
  void disposeController({bool isNotify = false}) {
    if (isNotify) {
      emailController.clear();
      passwordController.clear();
      formKey.currentState?.reset();
      notifyListeners();
    }
  }

  ///form key
  final formKey = GlobalKey<FormState>();

  ///text controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  ///for hide password
  bool obscurePassword = true;

  void enableObscure() {
    obscurePassword = !obscurePassword;
    notifyListeners();
  }

  ///loading and check authentication
  bool isLoading = false;
  bool isAuthenticated = false;
  String errorMessage = '';

  void updateLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  final AuthRepository _authRepository = AuthRepository();

  /// Check authentication status on app start
  Future<void> checkAuthStatus() async {
    updateLoading(true);
    try {
      final user = await _authRepository.getCurrentUser();
      if (user != null) {
        isAuthenticated = true;
      } else {
        isAuthenticated = false;
      }
    } catch (e) {
      isAuthenticated = false;
      errorMessage = 'Failed to check authentication status';
    } finally {
      updateLoading(false);
    }
    notifyListeners();
  }



  /// Sign in method for existing user
  Future<bool> signIn() async {
    updateLoading(true);
    errorMessage = '';
    try {
      await _authRepository.signIn(
        email: emailController.text,
        password: passwordController.text,
      );
      isAuthenticated = true;
      updateLoading(false);
      return true;
    } catch (e) {
      errorMessage = (e.toString().replaceAll('Exception: ', ''));
      updateLoading(false);
      return false;
    }
  }

  /// Sign out current  user
  Future<bool> signOut() async {
    updateLoading(true);
    errorMessage = '';

    try {
      await _authRepository.signOut();
      isAuthenticated = false;
      updateLoading(false);
      return true;
    } catch (e) {
      errorMessage = (e.toString().replaceAll('Exception: ', ''));
      updateLoading(false);
      return false;
    }
  }

}