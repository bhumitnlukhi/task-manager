import 'package:firebase/framework/controller/auth/login_controller.dart';
import 'package:firebase/ui/auth/login.dart';
import 'package:firebase/ui/home/task_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Splash extends ConsumerStatefulWidget {
  const Splash({super.key});

  @override
  ConsumerState<Splash> createState() => _SplashState();
}

class _SplashState extends ConsumerState<Splash> {

  ///Init
  @override
  void initState() {
    super.initState();

    SchedulerBinding.instance.addPostFrameCallback((timeStamp) async {
      final loginWatch = ref.watch(loginController);
      await loginWatch.checkAuthStatus();
      Future.delayed(const Duration(milliseconds: 500), () async  {
        if(mounted){
          if(loginWatch.isAuthenticated){
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const TaskList()),
            );
          }
          else {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const Login()),
            );
          }
        }
      });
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
    return Scaffold(
      body: Center(
        child: Icon(
          Icons.task,
          size: 120,
          color: Colors.orange,
        ),
      ),
    );
  }
}
