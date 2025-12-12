import 'package:flutter/material.dart';
import 'package:list_todo/views/Auth/Sign_up/sign_up-form.dart';

class BodySignUp extends StatefulWidget {
  const BodySignUp({super.key});

  @override
  State<BodySignUp> createState() => _BodySignUpState();
}

class _BodySignUpState extends State<BodySignUp> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25),
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 20,),
                Image.asset('assets/images/sign_up.png'),
                SizedBox(height: 20,),
                SignUpForm(),
                SizedBox(height: 40)
              ],
            ),
          ),
      ),
    );
  }
}

