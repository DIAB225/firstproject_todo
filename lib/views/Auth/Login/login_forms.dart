import 'package:flutter/material.dart';
import 'package:list_todo/services/auth_services.dart';
import 'package:list_todo/views/composants/constant.dart';
import 'package:list_todo/views/composants/default-button.dart';

class FormLogin extends StatefulWidget {
  const FormLogin({
    super.key,
  });

  @override
  State<FormLogin> createState() => _FormLoginState();
}

class _FormLoginState extends State<FormLogin> {
  final _formkey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

  final authServices = AuthServices();

  void login () async {
    final email = emailController.text;
    final password = passwordController.text;

    try {
      await authServices.login(email,password);
    }
    catch (e) {
      if (mounted){
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("error: $e")));
      }
    }
  }

  @override void dispose (){
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formkey,
      child: Column(
        children: [
          emailTextForm(),
          SizedBox(height: 20,),
          passwordTextForm(),
          SizedBox(height: 20,),
          DefaultButton(
            text: 'Login', 
            buttonColor: blue, 
            press: (){
              if (_formkey.currentState!.validate()) {
                login();
                
              }
            })
        ],
      ));
  }

  TextFormField passwordTextForm() {
    return TextFormField(
      controller: passwordController,
      obscureText: false,
      decoration: InputDecoration(
        labelText: 'Password',
        hintText: "Enter your password",
        suffixIcon: Icon(Icons.lock_rounded)
       ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'please enter your password';
        } 
        if (value.length < 8) {
          return 'The password must be at least 8 characters long.';
        }
        return null;
      },
        );
  }

  TextFormField emailTextForm() {
    return TextFormField(
      controller: emailController,
      keyboardType: TextInputType.emailAddress,
      decoration: InputDecoration(
        labelText: 'Email',
        hintText: "Enter your email",
        suffixIcon: Icon(Icons.email_rounded)
          ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your email';
        }
        if (!emailRegex.hasMatch(value)) {
          return 'Email invalide';
        }
        return null;
          },
        );
  }
}