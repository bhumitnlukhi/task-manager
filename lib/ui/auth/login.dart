import 'package:firebase/framework/controller/auth/login_controller.dart';
import 'package:firebase/ui/auth/register.dart';
import 'package:firebase/ui/home/task_list.dart';
import 'package:firebase/ui/utils/custom_button.dart';
import 'package:firebase/ui/utils/custom_text_field.dart';
import 'package:firebase/ui/utils/form_validation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Login extends ConsumerStatefulWidget {
  const Login({super.key});

  @override
  ConsumerState<Login> createState() => _LoginState();
}

class _LoginState extends ConsumerState<Login> {

  ///Init
  @override
  void initState() {
    super.initState();

    SchedulerBinding.instance.addPostFrameCallback((timeStamp) {
      final loginWatch = ref.watch(loginController);
      loginWatch.disposeController(isNotify: true);
    });
  }

  ///Dispose
  @override
  void dispose() {
    super.dispose();
  }

  ///Build
  @override
  Widget build(BuildContext context) {
    final loginWatch = ref.watch(loginController);
    return Scaffold(
      body: Form(
        key: loginWatch.formKey,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 100),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.task_alt,
                  size: 80,
                  color: Colors.blue,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Task Manager',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Please sign in to continue.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),

                /// Email field
                CustomTextField(
                  label: 'Email',
                  hint: 'Enter your email',
                  controller: loginWatch.emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.validateEmail,
                  prefixIcon: const Icon(Icons.email_outlined),
                ),
                const SizedBox(height: 16),

                /// Password field
                CustomTextField(
                  label: 'Password',
                  hint: 'Enter your password',
                  controller: loginWatch.passwordController,
                  obscureText: loginWatch.obscurePassword,
                  validator: Validators.validatePassword,
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      loginWatch.obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      loginWatch.enableObscure();
                    },
                  ),
                ),
                const SizedBox(height: 24),

                /// Error message if authentication failed
                if (loginWatch.errorMessage.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Text(
                      loginWatch.errorMessage,
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: 14,
                      ),
                    ),
                  ),

                /// Login button
                CustomButton(
                  text: 'Sign In',
                   onPressed: () async {
                    if(loginWatch.formKey.currentState?.validate() ?? false){
                      ///sign in function call
                      final success = await loginWatch.signIn();
                      if (success && mounted) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const TaskList()),
                        );
                      }
                    }
                   },
                   isLoading: loginWatch.isLoading,
                ),
                const SizedBox(height: 16),

                /// Register form redirection
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Don't have an account? ",
                      style: TextStyle(color: Colors.grey),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const Register()),
                        );
                      },
                      child: const Text(
                        'Sign Up',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }
}
