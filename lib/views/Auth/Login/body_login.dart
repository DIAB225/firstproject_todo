import 'package:flutter/material.dart';
import 'package:list_todo/views/Auth/Login/login_forms.dart';
import 'package:list_todo/views/Auth/Login/no_account.dart';

class BodyLogin extends StatelessWidget {
  const BodyLogin({super.key});
  
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Image.asset('assets/images/login.png'),
              Text("Sign in to continue."),
              SizedBox(height: 20,),
              FormLogin(),
              SizedBox(height: 20,),
              NoAccountText(),
            ],
          ),
        ),
      ),
    );
  }
}



