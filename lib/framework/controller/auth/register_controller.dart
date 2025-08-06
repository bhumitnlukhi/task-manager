import 'package:firebase/framework/repository/auth/auth_api_repository.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final registerController = ChangeNotifierProvider((ref) => RegisterController());

class RegisterController extends ChangeNotifier {

  ///Dispose Controller
  void disposeController({bool isNotify = false}) {
    if (isNotify) {
      emailController.clear();
      passwordController.clear();
      confirmPasswordController.clear();
      notifyListeners();
    }
  }

  ///form key for registeration form
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  ///hide passwords
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;

  void enablePasswordObscure() {
    obscurePassword = !obscurePassword;
    notifyListeners();
  }
  void enableConfirmObscure() {
    obscureConfirmPassword = !obscureConfirmPassword;
    notifyListeners();
  }

  ///loading variables
  bool isLoading = false;
  bool isAuthenticated = false;
  String errorMessage = '';

  ///update loader
  void updateLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  final AuthRepository _authRepository = AuthRepository();

  /// Register new user
  Future<bool> register() async {
    updateLoading(true);
    errorMessage = '';

    try {
      await _authRepository.register(
        email: emailController.text,
        password: passwordController.text,
      );

      isAuthenticated = true;
      updateLoading(false);
      return true;
    } catch (e) {
      errorMessage = e.toString().replaceAll('Exception: ', '');
      updateLoading(false);
      return false;
    }
  }

}