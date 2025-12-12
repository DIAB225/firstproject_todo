import 'package:flutter/material.dart';
import 'package:list_todo/views/Auth/Login/body_login.dart';

class LoginScreens extends StatelessWidget {
  const LoginScreens({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Login@'),
      ),
      body: BodyLogin(),
    );
  }
}