import 'package:flutter/material.dart';
import 'package:list_todo/views/Auth/Sign_up/body_sign_up.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Sign up'),
      ),
      body: BodySignUp(),
    );
  }
}